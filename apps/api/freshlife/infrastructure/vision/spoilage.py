"""Spoilage map adapter: where the classifier sees spoilage, and which areas look discoloured.

An SVM has no gradients or attention maps, so Grad-CAM does not apply. Two honest,
model-agnostic measurements are combined instead:

1. Occlusion sensitivity (the heatmap). A window slides over a grid on the photo; the
   produce under it is painted with the median colour of its healthy-looking pixels and
   the classifier is asked again. The drop in the log-odds of "Semi-fresh or Rotten" is
   the evidence for the cells under the window. Log-odds are used because calibrated
   probabilities saturate near 0 and 1. Colour intensity is the absolute drop divided by
   a configured scale, so a confident Fresh result stays mostly uncoloured instead of
   being stretched to fill the scale.
2. Colour defect segmentation (the outlines and the area). Inside a foreground mask,
   pixels much darker or much greyer than the produce's median are marked as
   discoloured. Their share of the produce is the affected-area estimate; it is a
   colour measurement, not a diagnosis, and is withheld when the produce cannot be
   separated from the background.
"""

import base64

import cv2
import numpy as np

from freshlife.core.config import Settings
from freshlife.domain.models import Prediction, SpoilageMap, SpoilageRegion
from freshlife.domain.ports import SpoilageScorer

METHOD = "occlusion_sensitivity+lab_defect_segmentation"
COLOUR_METHOD = "lab_defect_segmentation"
TARGET = "Semi-fresh or Rotten"
# Outline tint (BGR): a cool cyan that contrasts with the warm heatmap colours.
OUTLINE_BGR = (212, 227, 127)

# User-facing text is plain language; the method is documented above and in .env.example.
LEGEND = (
    "Glowing areas are where the app sees signs of spoilage. Outlined, tinted spots look "
    "darker, greyer or more wrinkled than healthy skin."
)
COLOUR_LEGEND = (
    "Outlined, tinted spots look darker, greyer or more wrinkled than the rest of the item."
)


def resize_longest(image: np.ndarray, size: int) -> np.ndarray:
    height, width = image.shape[:2]
    scale = size / max(height, width)
    target = (max(1, round(width * scale)), max(1, round(height * scale)))
    interpolation = cv2.INTER_AREA if scale < 1 else cv2.INTER_LINEAR
    return cv2.resize(image, target, interpolation=interpolation)


def largest_component(mask: np.ndarray) -> np.ndarray:
    count, labels, stats, _ = cv2.connectedComponentsWithStats(mask.astype(np.uint8), 8)
    if count <= 1:
        return np.zeros(mask.shape, dtype=bool)
    biggest = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))
    component = (labels == biggest).astype(np.uint8)
    # Fill holes (dark spots inside the produce belong to it).
    contours, _ = cv2.findContours(component, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    filled = np.zeros_like(component)
    cv2.drawContours(filled, contours, -1, 1, thickness=cv2.FILLED)
    return filled.astype(bool)


def foreground_mask(lab: np.ndarray, settings: Settings):
    """Separate the produce from a plain background by its LAB difference from the border.

    Shadows on the background are darker but keep roughly its colour. A strict mask
    (colour difference above the background distance, or darker than any shadow) finds
    the produce without its shadow; within the strict mask's convex hull, a loose mask
    at half those thresholds adds back greyer or darker rotten patches on the outline.
    Returns the mask and whether it fell back to the whole frame (produce fills the
    frame, or no distinct object was found)."""
    height, width = lab.shape[:2]
    pixels = lab.astype(np.float32)
    border = np.concatenate([pixels[0], pixels[-1], pixels[:, 0], pixels[:, -1]])
    background = np.median(border, axis=0)
    centre = pixels[height // 4 : 3 * height // 4, width // 4 : 3 * width // 4]
    centre_colour = np.median(centre.reshape(-1, 3), axis=0)
    whole = np.ones((height, width), dtype=bool)
    distance = settings.spoilage_map_background_distance
    shadow = settings.spoilage_map_shadow_lightness
    if np.linalg.norm(centre_colour - background) < distance:
        return whole, True
    colour = np.linalg.norm(pixels[..., 1:] - background[1:], axis=2)
    darker = background[0] - pixels[..., 0]
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3))

    def clean(mask: np.ndarray) -> np.ndarray:
        mask = cv2.morphologyEx(mask.astype(np.uint8), cv2.MORPH_CLOSE, kernel)
        return cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel).astype(bool)

    strict = largest_component(clean((colour > distance) | (darker > shadow)))
    if strict.mean() < settings.spoilage_map_min_region_fraction:
        return whole, True
    contours, _ = cv2.findContours(
        strict.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE
    )
    hull = np.zeros((height, width), dtype=np.uint8)
    cv2.fillPoly(hull, [cv2.convexHull(np.concatenate(contours))], 1)
    loose = clean((colour > distance / 2) | (darker > shadow / 2)) & hull.astype(bool)
    return largest_component(strict | loose), False


def texture_energy(lightness: np.ndarray) -> np.ndarray:
    """Local gradient energy of the lightness channel: high on wrinkled, shrivelled,
    cracked or pitted skin, low on smooth skin. The averaging window scales with the
    overlay size, so the threshold means the same at any FRESHLIFE_SPOILAGE_MAP_SIZE."""
    smooth = cv2.GaussianBlur(lightness, (0, 0), 1)
    gradient = np.hypot(cv2.Sobel(smooth, cv2.CV_32F, 1, 0), cv2.Sobel(smooth, cv2.CV_32F, 0, 1))
    window = max(3, round(max(lightness.shape) / 36) | 1)
    return cv2.blur(gradient, (window, window))


def defect_mask(lab: np.ndarray, produce: np.ndarray, settings: Settings) -> np.ndarray:
    """Spoilage-like pixels: much darker than the produce (rot, bruises, black spots),
    much less saturated (grey or white mould), or strongly textured (wrinkled, shrivelled
    or cracked skin). Plain hue differences, such as green tips or red-and-yellow skin,
    are not counted."""
    lightness = lab[..., 0].astype(np.float32)
    chroma = np.hypot(lab[..., 1].astype(np.float32) - 128, lab[..., 2].astype(np.float32) - 128)
    median_l = float(np.median(lightness[produce]))
    median_c = float(np.median(chroma[produce]))
    darker = lightness < median_l - settings.spoilage_map_lightness_drop
    greyer = chroma < median_c - settings.spoilage_map_color_distance
    wrinkled = texture_energy(lightness) > settings.spoilage_map_texture_threshold
    # Skip a thin rim: the produce's own edge is darker where it curves away from the light.
    rim = max(1, round(max(lab.shape[:2]) / 100))
    inner = cv2.erode(produce.astype(np.uint8), np.ones((2 * rim + 1, 2 * rim + 1), np.uint8))
    mask = ((darker | greyer | wrinkled) & inner.astype(bool)).astype(np.uint8)
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3))
    return cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel).astype(bool)


def logit(scores: np.ndarray) -> np.ndarray:
    # Calibrated SVM probabilities saturate near 0 and 1; log-odds keep small changes
    # visible there. The clip only guards against infinities.
    clipped = np.clip(scores, 1e-6, 1 - 1e-6)
    return np.log(clipped / (1 - clipped))


def occlusion_heat(
    work: np.ndarray,
    produce: np.ndarray,
    healthy: np.ndarray,
    scorer: SpoilageScorer,
    settings: Settings,
) -> tuple[np.ndarray, float]:
    """Per-cell drop in the log-odds of Semi-fresh or Rotten when the area is painted over.

    A square window of FRESHLIFE_SPOILAGE_MAP_WINDOW cells slides one cell at a time; each
    cell's heat is the mean drop of the windows that covered it. The window is painted
    with the median colour of the produce's healthy-looking pixels."""
    grid, window = (
        settings.spoilage_map_grid,
        min(settings.spoilage_map_window, settings.spoilage_map_grid),
    )
    height, width = work.shape[:2]
    source = healthy if healthy.any() else produce
    fill = np.median(work[source], axis=0).astype(work.dtype)
    ys = np.linspace(0, height, grid + 1).astype(int)
    xs = np.linspace(0, width, grid + 1).astype(int)
    windows, variants = [], []
    for row in range(grid - window + 1):
        for col in range(grid - window + 1):
            y0, y1 = ys[row], ys[row + window]
            x0, x1 = xs[col], xs[col + window]
            covered = produce[y0:y1, x0:x1]
            if not covered.any():
                continue
            variant = work.copy()
            variant[y0:y1, x0:x1][covered] = fill
            windows.append((row, col))
            variants.append(variant)
    scores = scorer.spoilage_scores([work, *variants])
    odds = logit(np.asarray(scores, dtype=np.float64))
    total = np.zeros((grid, grid), dtype=np.float32)
    count = np.zeros((grid, grid), dtype=np.float32)
    for (row, col), value in zip(windows, odds[1:], strict=True):
        total[row : row + window, col : col + window] += max(0.0, float(odds[0] - value))
        count[row : row + window, col : col + window] += 1
    heat = np.divide(total, count, out=np.zeros_like(total), where=count > 0)
    return heat, float(scores[0])


def upsample_heat(heat: np.ndarray, shape: tuple[int, int], produce: np.ndarray) -> np.ndarray:
    height, width = shape
    full = cv2.resize(heat, (width, height), interpolation=cv2.INTER_CUBIC)
    # Smooth over half a grid cell so cell borders do not read as structure.
    sigma = max(height, width) / heat.shape[0] / 2
    full = cv2.GaussianBlur(np.clip(full, 0, None), (0, 0), sigma)
    return full * produce


def render_overlay(
    original: np.ndarray,
    heat: np.ndarray,
    defects: np.ndarray,
    settings: Settings,
) -> str:
    strength = np.clip(heat / settings.spoilage_map_heat_scale, 0, 1)
    colours = cv2.applyColorMap((strength * 255).astype(np.uint8), cv2.COLORMAP_INFERNO)
    weight = (strength * settings.spoilage_map_alpha)[..., None]
    blended = (original * (1 - weight) + colours * weight).astype(np.uint8)
    # Tint the outlined spots so they stay visible on a small phone screen.
    fill = settings.spoilage_map_outline_fill
    blended[defects] = (blended[defects] * (1 - fill) + np.array(OUTLINE_BGR) * fill).astype(
        np.uint8
    )
    contours, _ = cv2.findContours(
        defects.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE
    )
    thickness = max(1, round(max(original.shape[:2]) / 200))
    cv2.drawContours(blended, contours, -1, (255, 255, 255), thickness, cv2.LINE_AA)
    success, encoded = cv2.imencode(
        ".jpg", blended, [cv2.IMWRITE_JPEG_QUALITY, settings.spoilage_map_jpeg_quality]
    )
    if not success:
        raise RuntimeError("Spoilage overlay encoding failed.")
    return "data:image/jpeg;base64," + base64.b64encode(encoded).decode("ascii")


def defect_regions(
    defects: np.ndarray, produce: np.ndarray, heat: np.ndarray, settings: Settings
) -> list[SpoilageRegion]:
    height, width = defects.shape
    produce_area = max(int(produce.sum()), 1)
    count, labels, stats, _ = cv2.connectedComponentsWithStats(defects.astype(np.uint8), 8)
    regions = []
    for label in range(1, count):
        x, y, w, h, area = (int(v) for v in stats[label])
        if area / produce_area < settings.spoilage_map_min_region_fraction:
            continue
        evidence = float(heat[labels == label].mean()) / settings.spoilage_map_heat_scale
        regions.append(
            SpoilageRegion(
                x=x / width,
                y=y / height,
                width=w / width,
                height=h / height,
                area_percent=100 * area / produce_area,
                model_evidence=min(1.0, evidence),
            )
        )
    regions.sort(key=lambda region: region.area_percent, reverse=True)
    return regions[: settings.spoilage_map_max_regions]


def kept_defects(defects: np.ndarray, produce: np.ndarray, settings: Settings) -> np.ndarray:
    """Defect pixels in regions large enough to outline."""
    kept = np.zeros_like(defects)
    count, labels, stats, _ = cv2.connectedComponentsWithStats(defects.astype(np.uint8), 8)
    produce_area = max(int(produce.sum()), 1)
    for label in range(1, count):
        if stats[label, cv2.CC_STAT_AREA] / produce_area >= (
            settings.spoilage_map_min_region_fraction
        ):
            kept |= labels == label
    return kept


class OcclusionSpoilageExplainer:
    """Builds the spoilage overlay from a classifier scorer and colour analysis."""

    def __init__(self, settings: Settings, scorer: SpoilageScorer):
        self.settings = settings
        self.scorer = scorer

    def explain(
        self, original: np.ndarray, processed: np.ndarray, prediction: Prediction
    ) -> SpoilageMap | None:
        if not self.scorer.ready:
            return None
        settings = self.settings
        view = resize_longest(original, settings.spoilage_map_size)
        work = cv2.resize(processed, (view.shape[1], view.shape[0]), interpolation=cv2.INTER_AREA)
        lab = cv2.cvtColor(view, cv2.COLOR_BGR2LAB)
        produce, whole_frame = foreground_mask(lab, settings)
        defects = defect_mask(lab, produce, settings)
        grid_heat, baseline = occlusion_heat(
            work, produce, produce & ~defects, self.scorer, settings
        )
        heat = upsample_heat(grid_heat, view.shape[:2], produce)
        regions = defect_regions(defects, produce, heat, settings)
        kept = kept_defects(defects, produce, settings)
        notes = [
            "This is a visual guide, not a food-safety test.",
            "Stems, stickers and natural marks can be outlined too. An item that is dark "
            "all over may show only a small outlined area.",
        ]
        if whole_frame:
            # Without a produce outline, background clutter would count as discoloured.
            regions, kept = [], np.zeros_like(kept)
            notes.append(
                "The item could not be told apart from the background, so no damaged area "
                "is given. A plain background that contrasts with the item works best."
            )
        if prediction.freshness == "Fresh":
            notes.append("This item looks Fresh, so little or no glow is normal.")
        return SpoilageMap(
            method=METHOD,
            target=TARGET,
            overlay=render_overlay(view, heat, kept, settings),
            width=view.shape[1],
            height=view.shape[0],
            baseline_score=baseline,
            peak_evidence=min(1.0, float(grid_heat.max()) / settings.spoilage_map_heat_scale),
            affected_area_percent=None
            if whole_frame
            else 100 * float(kept.sum()) / max(int(produce.sum()), 1),
            regions=regions,
            legend=LEGEND,
            notes=notes,
        )

    def explain_colour(self, original: np.ndarray) -> SpoilageMap | None:
        """Outlines only: the classifier was not trained on this item, so there is no
        model evidence (no heatmap), just colour and texture analysis."""
        settings = self.settings
        view = resize_longest(original, settings.spoilage_map_size)
        lab = cv2.cvtColor(view, cv2.COLOR_BGR2LAB)
        produce, whole_frame = foreground_mask(lab, settings)
        defects = defect_mask(lab, produce, settings)
        empty = np.zeros(view.shape[:2], dtype=np.float32)
        kept = kept_defects(defects, produce, settings)
        regions = defect_regions(defects, produce, empty, settings)
        notes = [
            "This item is outside the trained model, so only colour and texture are "
            "outlined; there is no model heatmap.",
            "This is a visual guide, not a food-safety test. Natural colour patterns, "
            "stems and stickers can be outlined too.",
        ]
        if whole_frame:
            regions, kept = [], np.zeros_like(kept)
            notes.append(
                "The item could not be told apart from the background, so no damaged area "
                "is given. A plain background that contrasts with the item works best."
            )
        return SpoilageMap(
            method=COLOUR_METHOD,
            target=TARGET,
            overlay=render_overlay(view, empty, kept, settings),
            width=view.shape[1],
            height=view.shape[0],
            baseline_score=0.0,
            peak_evidence=0.0,
            affected_area_percent=None
            if whole_frame
            else 100 * float(kept.sum()) / max(int(produce.sum()), 1),
            regions=regions,
            legend=COLOUR_LEGEND,
            notes=notes,
        )
