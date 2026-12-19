import io
import warnings

import cv2
import numpy as np
from PIL import Image, ImageOps, UnidentifiedImageError
from skimage.feature import hog, local_binary_pattern
from skimage.measure import blur_effect

from freshlife.core.config import Settings
from freshlife.domain.models import AnalysisPlan, ImageQuality
from freshlife.infrastructure.vision.restoration import correct_exposure, sharpen
from freshlife.infrastructure.vision.spoilage import largest_component

# A mask covering more of the frame than this is treated as "produce fills the frame".
FULL_FRAME_FRACTION = 0.95
# Brightness the focus measurement is normalised to.
MID_GREY = 128.0
# Smallest crop side the blur measure is meaningful on.
BLUR_MIN_CROP = 16


def decode_image(content: bytes, settings: Settings) -> np.ndarray:
    if not content or len(content) > settings.max_upload_bytes:
        raise ValueError("Choose a nonempty image under the upload limit.")
    try:
        with warnings.catch_warnings():
            warnings.simplefilter("error", Image.DecompressionBombWarning)
            with Image.open(io.BytesIO(content)) as image:
                if image.format not in {"JPEG", "PNG", "WEBP"}:
                    raise ValueError("Supported formats are JPEG, PNG, and WebP.")
                if image.width * image.height > settings.max_pixels:
                    raise ValueError("Image dimensions exceed the pixel limit.")
                if min(image.size) < 64:
                    raise ValueError("Image must be at least 64 pixels on each side.")
                rgb = np.asarray(ImageOps.exif_transpose(image).convert("RGB"))
    except (
        UnidentifiedImageError,
        OSError,
        Image.DecompressionBombError,
        Image.DecompressionBombWarning,
    ) as error:
        raise ValueError("Image could not be decoded safely.") from error
    return cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)


def produce_mask(image: np.ndarray, settings: Settings) -> np.ndarray | None:
    """Produce pixels, separated from a plain background by LAB distance from the border.

    Uses the spoilage map's background thresholds without its centre test, so a small
    item off-centre on a white background is still found. None means no usable object
    (cluttered background, or produce filling the frame): measure the whole frame."""
    lab = cv2.cvtColor(image, cv2.COLOR_BGR2LAB).astype(np.float32)
    border = np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])
    background = np.median(border, axis=0)
    colour = np.linalg.norm(lab[..., 1:] - background[1:], axis=2)
    darker = background[0] - lab[..., 0]
    candidate = (colour > settings.spoilage_map_background_distance) | (
        darker > settings.spoilage_map_shadow_lightness
    )
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3))
    candidate = cv2.morphologyEx(candidate.astype(np.uint8), cv2.MORPH_CLOSE, kernel)
    mask = largest_component(cv2.morphologyEx(candidate, cv2.MORPH_OPEN, kernel))
    fraction = float(mask.mean())
    if fraction < settings.spoilage_map_min_region_fraction or fraction > FULL_FRAME_FRACTION:
        return None
    return mask


def produce_square(image: np.ndarray, settings: Settings) -> tuple[np.ndarray, bool]:
    """A square around the produce with FRESHLIFE_MODEL_CROP_MARGIN on every side, padded
    with the background colour where it runs past the photo; the whole photo padded to a
    square when no produce is found. Nothing is squashed and nothing of the item is cut.
    Returns the square and whether produce was found."""
    height, width = image.shape[:2]
    size = settings.quality_size
    mask = produce_mask(cv2.resize(image, (size, size), interpolation=cv2.INTER_AREA), settings)
    if mask is None:
        top, left, bottom, right = 0, 0, height, width
    else:
        rows, columns = np.where(mask)
        top, bottom = rows.min() * height / size, (rows.max() + 1) * height / size
        left, right = columns.min() * width / size, (columns.max() + 1) * width / size
    side = max(bottom - top, right - left)
    if mask is not None:
        side *= 1 + 2 * settings.model_crop_margin
    centre_y, centre_x = (top + bottom) / 2, (left + right) / 2
    y0, x0 = round(centre_y - side / 2), round(centre_x - side / 2)
    y1, x1 = y0 + round(side), x0 + round(side)
    border = np.concatenate([image[0], image[-1], image[:, 0], image[:, -1]])
    background = [int(value) for value in np.median(border, axis=0)]
    padded = cv2.copyMakeBorder(
        image,
        max(0, -y0),
        max(0, y1 - height),
        max(0, -x0),
        max(0, x1 - width),
        cv2.BORDER_CONSTANT,
        value=background,
    )
    oy, ox = max(0, -y0), max(0, -x0)
    return padded[y0 + oy : y1 + oy, x0 + ox : x1 + ox], mask is not None


def model_view(image: np.ndarray, settings: Settings) -> np.ndarray:
    """The image the classifier and the open-set check are given (FRESHLIFE_MODEL_INPUT_CROP)."""
    if settings.model_input_crop == "centre":
        return image
    return produce_square(image, settings)[0]


def blur_measure(gray: np.ndarray) -> float:
    """Crete-Roffet blur effect of a 2-D crop: 0 sharp, 1 fully blurred."""
    if min(gray.shape) < BLUR_MIN_CROP or float(gray.std()) == 0:
        return 1.0
    value = float(blur_effect(gray))
    return value if np.isfinite(value) else 1.0


def assess_quality(image: np.ndarray, settings: Settings) -> ImageQuality:
    # Normalize measurement resolution so a high-resolution upload has the same thresholds.
    size = settings.quality_size
    sample = cv2.resize(image, (size, size), interpolation=cv2.INTER_AREA)
    gray = cv2.cvtColor(sample, cv2.COLOR_BGR2GRAY)
    mask = produce_mask(sample, settings)
    region = np.ones(gray.shape, dtype=bool) if mask is None else mask
    # A little dilation keeps the produce outline, which is real detail.
    outline = cv2.dilate(region.astype(np.uint8), np.ones((7, 7), np.uint8)).astype(bool)
    rows, columns = np.where(region)
    crop = gray[rows.min() : rows.max() + 1, columns.min() : columns.max() + 1]
    brightness = float(gray[region].mean())
    # Detail is measured as if the produce were mid-grey, so exposure does not change it.
    normalized = gray.astype(np.float64) * (MID_GREY / max(brightness, 1.0))
    detail = float(cv2.Laplacian(normalized, cv2.CV_64F)[outline].var())
    blur = blur_measure(crop)
    scene = float(gray.mean())
    residual = gray.astype(float) - cv2.medianBlur(gray, 3).astype(float)
    noise = float(np.median(np.abs(residual)) * 1.4826)
    issues, corrections = [], []
    if detail < settings.min_detail_threshold:
        issues.append("Image has too little detail to analyse. Retake in focus.")
    elif blur > settings.blur_effect_unrecoverable:
        issues.append("Image is too blurred to recover. Retake in focus.")
    if brightness < settings.extreme_min_brightness:
        issues.append("Image is too dark to correct. Use even natural light.")
    elif brightness > settings.extreme_max_brightness:
        issues.append("Image is too bright to correct. Avoid direct light or flash.")
    blurred = not issues and blur > settings.blur_effect_threshold
    under = not issues and brightness < settings.min_brightness and scene < settings.min_brightness
    over = not issues and brightness > settings.max_brightness
    if blurred:
        corrections.append("Mild to moderate blur: the agent will try sharpening.")
    if under:
        corrections.append("Underexposed: the agent will try brightening.")
    if over:
        corrections.append("Overexposed: the agent will try darkening.")
    return ImageQuality(
        blur_score=detail,
        brightness=brightness,
        noise=noise,
        acceptable=not issues,
        issues=issues,
        blur_effect=blur,
        scene_brightness=scene,
        blurred=blurred,
        underexposed=under,
        overexposed=over,
        corrections=corrections,
        measured_on="whole_image" if mask is None else "foreground",
    )


def preprocess(image: np.ndarray, plan: AnalysisPlan, settings: Settings) -> np.ndarray:
    result = cv2.medianBlur(image, 3) if plan.denoise else image.copy()
    if plan.exposure != "none":
        result = correct_exposure(result, plan.exposure, settings.exposure_gamma)
    if plan.sharpen != "none":
        result = sharpen(result, plan.sharpen, settings)
    if plan.enhance_contrast:
        lab = cv2.cvtColor(result, cv2.COLOR_BGR2LAB)
        lab[:, :, 0] = cv2.createCLAHE(clipLimit=2, tileGridSize=(8, 8)).apply(lab[:, :, 0])
        result = cv2.cvtColor(lab, cv2.COLOR_LAB2BGR)
    return result


def classical_features(image: np.ndarray, size: int) -> np.ndarray:
    resized = cv2.resize(image, (size, size))
    hsv = cv2.cvtColor(resized, cv2.COLOR_BGR2HSV)
    hist = cv2.calcHist([hsv], [0, 1, 2], None, [12, 4, 4], [0, 180, 0, 256, 0, 256])
    hist = cv2.normalize(hist, None).flatten()
    gray = cv2.cvtColor(resized, cv2.COLOR_BGR2GRAY)
    lbp = local_binary_pattern(gray, 8, 1, method="uniform")
    texture, _ = np.histogram(lbp, bins=10, range=(0, 10), density=True)
    gradients = hog(gray, orientations=9, pixels_per_cell=(16, 16), cells_per_block=(2, 2))
    return np.concatenate([hist, texture, gradients]).astype(np.float32)


def visual_indicators(image: np.ndarray) -> dict[str, float]:
    hsv = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    brown = cv2.inRange(hsv, (5, 45, 20), (25, 255, 150))
    edges = cv2.Canny(cv2.cvtColor(image, cv2.COLOR_BGR2GRAY), 80, 160)
    return {
        "brown_pixel_fraction": float(np.mean(brown > 0)),
        "edge_density": float(np.mean(edges > 0)),
    }
