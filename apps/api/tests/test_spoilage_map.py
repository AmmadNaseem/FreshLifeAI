import base64

import cv2
import joblib
import numpy as np
import pytest
from sklearn.linear_model import LogisticRegression

from freshlife.application.explain import explain_spoilage
from freshlife.core.bootstrap import build_explainer
from freshlife.core.config import load_settings
from freshlife.domain.models import Prediction
from freshlife.infrastructure.ml.classifier import Classifier
from freshlife.infrastructure.vision.features import extract_feature_batch, extract_features
from freshlife.infrastructure.vision.spoilage import OcclusionSpoilageExplainer

ROTTEN = Prediction(
    produce="Apple", freshness="Rotten", confidence=0.9, margin=0.6, alternatives={}
)


def produce_photo(spot: bool = True, size: int = 240) -> np.ndarray:
    """A light background, an orange disc, and one dark-brown spot at the upper right."""
    image = np.full((size, size, 3), 235, dtype=np.uint8)
    cv2.circle(image, (size // 2, size // 2), size // 3, (40, 140, 230), -1)
    if spot:
        cv2.circle(
            image, (size // 2 + size // 8, size // 2 - size // 8), size // 14, (20, 40, 70), -1
        )
    return image


class DarkSpotScorer:
    """Stand-in classifier: spoilage score rises with the share of very dark pixels."""

    ready = True

    def spoilage_scores(self, images: list[np.ndarray]) -> np.ndarray:
        return np.array([min(1.0, 10 * float((image.max(axis=2) < 90).mean())) for image in images])


def decoded_overlay(data_url: str) -> np.ndarray:
    prefix = "data:image/jpeg;base64,"
    assert data_url.startswith(prefix)
    raw = np.frombuffer(base64.b64decode(data_url[len(prefix) :]), dtype=np.uint8)
    return cv2.imdecode(raw, cv2.IMREAD_COLOR)


def test_heat_and_outline_sit_on_the_dark_spot():
    settings = load_settings()
    image = produce_photo()
    result = OcclusionSpoilageExplainer(settings, DarkSpotScorer()).explain(image, image, ROTTEN)
    assert result is not None
    assert result.baseline_score > 0
    assert result.peak_evidence > 0
    overlay = decoded_overlay(result.overlay)
    assert overlay.shape[:2] == (result.height, result.width)
    assert max(result.width, result.height) == settings.spoilage_map_size
    assert result.regions, "the dark spot should be outlined"
    region = result.regions[0]
    centre_x, centre_y = region.x + region.width / 2, region.y + region.height / 2
    assert centre_x > 0.5 and centre_y < 0.5  # upper right, where the spot was drawn
    assert region.model_evidence > 0
    # Spot area / disc area = (1/14)^2 / (1/3)^2, about 4.6 %.
    assert 2 < result.affected_area_percent < 8


def test_saturated_scores_still_show_evidence():
    """Calibrated probabilities near 1 must not flatten the map (log-odds scoring)."""

    class Saturated(DarkSpotScorer):
        def spoilage_scores(self, images):
            raw = super().spoilage_scores(images)
            # Above 0.9999 with or without the spot; only the log-odds differ.
            return 1 / (1 + np.exp(-(10 + 5 * raw)))

    settings = load_settings()
    image = produce_photo()
    result = OcclusionSpoilageExplainer(settings, Saturated()).explain(image, image, ROTTEN)
    assert result is not None
    assert result.baseline_score > 0.999
    assert result.peak_evidence > 0.1


def test_green_tip_and_two_tone_skin_are_not_discoloured():
    settings = load_settings()
    image = produce_photo(spot=False)
    # A bright green patch: different hue, similar lightness and saturation.
    cv2.circle(image, (120, 160), 25, (60, 200, 120), -1)
    fresh = ROTTEN.model_copy(update={"freshness": "Fresh"})
    result = OcclusionSpoilageExplainer(settings, DarkSpotScorer()).explain(image, image, fresh)
    assert result is not None
    assert result.affected_area_percent < 1


def test_clean_produce_has_no_evidence_or_regions():
    settings = load_settings()
    image = produce_photo(spot=False)
    fresh = ROTTEN.model_copy(update={"freshness": "Fresh"})
    result = OcclusionSpoilageExplainer(settings, DarkSpotScorer()).explain(image, image, fresh)
    assert result is not None
    assert result.peak_evidence == 0
    assert result.regions == []
    assert result.affected_area_percent < 1
    assert any("Fresh" in note for note in result.notes)


def test_produce_filling_the_frame_falls_back_to_whole_frame():
    settings = load_settings()
    image = np.full((200, 200, 3), (40, 140, 230), dtype=np.uint8)
    cv2.circle(image, (100, 100), 20, (20, 40, 70), -1)
    result = OcclusionSpoilageExplainer(settings, DarkSpotScorer()).explain(image, image, ROTTEN)
    assert result is not None
    assert any("background" in note for note in result.notes)
    # Without a produce outline no area is claimed, but the model evidence still shows.
    assert result.affected_area_percent is None
    assert result.regions == []
    assert result.peak_evidence > 0


class NotReady:
    ready = False

    def spoilage_scores(self, images):
        raise AssertionError("must not score without a model")


class Exploding:
    def explain(self, original, processed, prediction):
        raise RuntimeError("boom")


def test_explain_step_skips_or_survives():
    image = produce_photo()
    settings = load_settings()
    assert explain_spoilage(None, image, image, ROTTEN) is None
    explainer = OcclusionSpoilageExplainer(settings, DarkSpotScorer())
    assert explain_spoilage(explainer, image, image, None) is None
    assert explain_spoilage(explainer, image, None, ROTTEN) is None
    assert (
        explain_spoilage(OcclusionSpoilageExplainer(settings, NotReady()), image, image, ROTTEN)
        is None
    )
    assert explain_spoilage(Exploding(), image, image, ROTTEN) is None
    assert explain_spoilage(explainer, image, image, ROTTEN) is not None


def test_builder_follows_the_enabled_setting(tmp_path):
    classifier = Classifier(load_settings(model_path=tmp_path / "missing.joblib"))
    assert build_explainer(load_settings(spoilage_map_enabled=False), classifier) is None
    assert build_explainer(load_settings(spoilage_map_enabled=True), classifier) is not None


@pytest.fixture
def trained_classifier(tmp_path):
    settings = load_settings(model_path=tmp_path / "model.joblib", feature_mode="classical")
    images, labels = [], []
    for seed in range(12):
        rng = np.random.default_rng(seed)
        fresh = produce_photo(spot=False)
        rotten = produce_photo()
        for image, label in ((fresh, "Apple|Fresh"), (rotten, "Apple|Rotten")):
            noise = rng.integers(-6, 7, image.shape)
            images.append(np.clip(image.astype(int) + noise, 0, 255).astype(np.uint8))
            labels.append(label)
    model = LogisticRegression(max_iter=2000).fit(extract_feature_batch(images, settings), labels)
    joblib.dump(
        {"model": model, "feature_mode": "classical", "image_size": settings.image_size},
        settings.model_path,
    )
    return Classifier(settings), settings


def test_classifier_scores_spoilage_in_one_batch(trained_classifier):
    classifier, settings = trained_classifier
    scores = classifier.spoilage_scores([produce_photo(spot=False), produce_photo()])
    assert scores.shape == (2,)
    assert scores[1] > scores[0]
    single = extract_features(produce_photo(), settings)
    batch = extract_feature_batch([produce_photo()], settings)
    np.testing.assert_allclose(single, batch[0])


def test_spoilage_map_with_a_real_classifier(trained_classifier):
    classifier, settings = trained_classifier
    image = produce_photo()
    result = OcclusionSpoilageExplainer(settings, classifier).explain(image, image, ROTTEN)
    assert result is not None
    assert 0 <= result.baseline_score <= 1
    assert result.overlay.startswith("data:image/jpeg;base64,")


def test_pipeline_returns_the_spoilage_map(trained_classifier):
    import io

    from PIL import Image

    from freshlife.application.explain import SPOILAGE_STAGE
    from freshlife.core.bootstrap import build_pipeline

    _, settings = trained_classifier
    settings = settings.model_copy(update={"planner_provider": "rules"})
    buffer = io.BytesIO()
    # Texture noise so the photo passes the sharpness check.
    noise = np.random.default_rng(3).integers(-25, 26, (240, 240, 3))
    photo = np.clip(produce_photo().astype(int) + noise, 0, 255).astype(np.uint8)
    Image.fromarray(cv2.cvtColor(photo, cv2.COLOR_BGR2RGB)).save(buffer, "PNG")
    report = build_pipeline(settings).run(buffer.getvalue())
    assert report.prediction is not None
    assert report.spoilage_map is not None
    assert SPOILAGE_STAGE in report.stages
    disabled = settings.model_copy(update={"spoilage_map_enabled": False})
    assert build_pipeline(disabled).run(buffer.getvalue()).spoilage_map is None


def test_colour_map_for_unknown_items_has_outlines_but_no_heat():
    explainer = OcclusionSpoilageExplainer(load_settings(), DarkSpotScorer())
    result = explainer.explain_colour(produce_photo())
    assert result is not None
    assert result.method == "lab_defect_segmentation"
    assert result.peak_evidence == 0 and result.regions
    assert all(region.model_evidence == 0 for region in result.regions)
    assert base64.b64decode(result.overlay.split(",", 1)[1])
