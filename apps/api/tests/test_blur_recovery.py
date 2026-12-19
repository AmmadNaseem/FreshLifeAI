"""Blurred and badly exposed photos: measured on the produce, recovered by the agent."""

from dataclasses import replace
from itertools import cycle
from pathlib import Path

import cv2
import numpy as np
import pytest

from freshlife.core.bootstrap import build_pipeline
from freshlife.core.config import ConfigurationError, load_settings
from freshlife.domain.models import AnalysisPlan, Prediction
from freshlife.infrastructure.agents.planner import RulePlanner
from freshlife.infrastructure.vision.processing import assess_quality, preprocess
from freshlife.infrastructure.vision.restoration import correct_exposure, sharpen

# A sharp banana on a white background, cropped from the report that was wrongly
# sent back for a retake (whole-frame focus 17.2 < 35, brightness 224 > 220).
BANANA = Path(__file__).parent / "assets" / "banana_on_white.png"


def banana(sigma: float = 0) -> np.ndarray:
    image = cv2.imread(str(BANANA))
    return cv2.GaussianBlur(image, (0, 0), sigma) if sigma else image


def encoded(image: np.ndarray) -> bytes:
    return cv2.imencode(".png", image)[1].tobytes()


def prediction(confidence=0.9, margin=0.6):
    return Prediction(
        produce="Banana", freshness="Fresh", confidence=confidence, margin=margin, alternatives={}
    )


@pytest.fixture
def settings(tmp_path):
    return load_settings(
        model_path=tmp_path / "missing.joblib",
        planner_provider="rules",
        advice_writer="template",
        agent_max_attempts=3,
    )


def test_sharp_banana_on_white_is_not_a_retake(settings):
    image = banana()
    gray = cv2.cvtColor(cv2.resize(image, (512, 512)), cv2.COLOR_BGR2GRAY)
    # The old whole-frame measurements failed this photo.
    assert cv2.Laplacian(gray, cv2.CV_64F).var() < 35
    quality = assess_quality(image, settings)
    assert quality.measured_on == "foreground"
    assert quality.acceptable and not quality.blurred and not quality.overexposed
    assert quality.brightness < settings.max_brightness < quality.scene_brightness + 60


def test_sharp_banana_on_white_runs_through_the_agent(settings, monkeypatch):
    pipeline = build_pipeline(settings)
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: prediction())
    report = pipeline.run(encoded(banana()))
    assert report.status == "verified"
    assert report.agent_trace[0].plan.sharpen == "none"


@pytest.mark.parametrize("sigma", [1.5, 3])
def test_moderate_blur_is_sharpened_not_rejected(settings, sigma):
    quality = assess_quality(banana(sigma), settings)
    assert quality.acceptable and quality.blurred
    assert quality.corrections
    plan = RulePlanner(settings).invoke(quality)
    assert plan.sharpen == settings.sharpen_methods[0]


def test_extreme_blur_asks_for_a_retake(settings):
    quality = assess_quality(banana(12), settings)
    assert not quality.acceptable
    assert any("too blurred" in issue or "too little detail" in issue for issue in quality.issues)


def test_retry_moves_through_the_configured_sharpening_methods(settings):
    planner = RulePlanner(settings)
    quality = assess_quality(banana(3), settings)
    tried: list[AnalysisPlan] = []
    for _ in settings.sharpen_methods:
        tried.append(planner.invoke(quality, tried=tried))
    assert [plan.sharpen for plan in tried] == list(settings.sharpen_methods)


def test_agent_recovers_a_blurred_photo_on_a_later_attempt(settings, monkeypatch):
    pipeline = build_pipeline(settings)
    # Unsharp mask leaves the result uncertain; Wiener deconvolution verifies.
    results = iter([prediction(0.4, 0.05), prediction(), prediction()])
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: next(results))
    report = pipeline.run(encoded(banana(3)))
    assert report.status == "verified"
    assert [step.plan.sharpen for step in report.agent_trace] == ["unsharp_mask", "wiener"]
    assert report.agent_trace[1].selected
    assert all(step.quality_after is not None for step in report.agent_trace)
    assert report.storage is not None


def test_blurred_photo_that_stays_uncertain_becomes_a_retake(settings, monkeypatch):
    pipeline = build_pipeline(settings)
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: prediction(0.4, 0.05))
    report = pipeline.run(encoded(banana(3)))
    assert report.status == "retake"
    assert len(report.agent_trace) == 3
    assert {step.plan.sharpen for step in report.agent_trace} == set(settings.sharpen_methods)
    assert any("did not give a reliable result" in note for note in report.notes)
    assert report.storage is None


def test_sharp_photo_that_stays_uncertain_is_still_uncertain(settings, monkeypatch):
    pipeline = build_pipeline(settings)
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: prediction(0.4, 0.05))
    assert pipeline.run(encoded(banana())).status == "uncertain"


def test_llm_choice_outside_the_configured_methods_is_replaced(tmp_path, monkeypatch):
    config = load_settings(
        model_path=tmp_path / "missing.joblib",
        planner_provider="rules",
        advice_writer="template",
        sharpen_methods=["unsharp_mask"],
    )
    pipeline = build_pipeline(config)

    class StrayPlanner:
        def invoke(self, quality, /, tried=()):
            return AnalysisPlan(sharpen="richardson_lucy", reason="stray", provider="test")

    pipeline.planner = StrayPlanner()
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: prediction(0.4, 0.05))
    report = pipeline.run(encoded(banana(3)))
    assert all(step.plan.sharpen != "richardson_lucy" for step in report.agent_trace)


def test_dark_produce_on_a_bright_background_is_not_underexposed(settings):
    image = np.full((256, 256, 3), 235, dtype=np.uint8)
    noise = np.random.default_rng(1).integers(0, 30, (120, 120, 3), dtype=np.uint8)
    image[68:188, 68:188] = (20 + noise).astype(np.uint8)  # dark textured "eggplant"
    quality = assess_quality(image, settings)
    assert quality.acceptable and not quality.underexposed


def test_dark_photo_is_brightened(settings):
    image = (banana().astype(np.float32) * 0.15).astype(np.uint8)
    quality = assess_quality(image, settings)
    assert quality.underexposed and quality.acceptable
    assert RulePlanner(settings).invoke(quality).exposure == "brighten"
    brighter = preprocess(image, AnalysisPlan(exposure="brighten", reason="x"), settings)
    assert brighter.mean() > image.mean()


def test_black_photo_cannot_be_corrected(settings):
    quality = assess_quality(np.full((128, 128, 3), 3, dtype=np.uint8), settings)
    assert not quality.acceptable


@pytest.mark.parametrize("method", ["unsharp_mask", "wiener", "richardson_lucy"])
def test_sharpening_restores_detail(settings, method):
    blurred = banana(2)
    restored = sharpen(blurred, method, settings)
    assert restored.dtype == np.uint8 and restored.ndim == 3

    def detail(image):
        return cv2.Laplacian(cv2.cvtColor(image, cv2.COLOR_BGR2GRAY), cv2.CV_64F).var()

    assert detail(restored) > detail(cv2.resize(blurred, restored.shape[1::-1]))


def test_exposure_correction_is_monotonic():
    ramp = np.tile(np.arange(256, dtype=np.uint8), (4, 1))[..., None].repeat(3, axis=2)
    assert (np.diff(correct_exposure(ramp, "brighten", 1.6)[0, :, 0].astype(int)) >= 0).all()
    assert correct_exposure(ramp, "darken", 1.6).mean() < ramp.mean()


def test_quality_bounds_must_be_ordered():
    with pytest.raises(ConfigurationError, match="BLUR_EFFECT_UNRECOVERABLE"):
        load_settings(_env_file=None, blur_effect_unrecoverable=0.3)
    with pytest.raises(ConfigurationError, match="EXTREME_MIN_BRIGHTNESS"):
        load_settings(_env_file=None, extreme_min_brightness=60)


def test_uncertain_loop_tries_untried_methods_only(settings, monkeypatch):
    pipeline = build_pipeline(settings)
    pipeline.policy = replace(pipeline.policy, max_attempts=6)
    results = cycle([prediction(0.4, 0.05)])
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: next(results))
    report = pipeline.run(encoded(banana(3)))
    plans = [step.plan for step in report.agent_trace]
    keys = {(p.denoise, p.enhance_contrast, p.sharpen, p.exposure) for p in plans}
    assert len(plans) == 6 and len(keys) == 6


def test_blur_benchmark_summary_counts_rotten_called_fresh():
    from freshlife.ml.blur_benchmark import blur, summarize

    rows = [
        {"truth": "Banana|Rotten", "predicted": "Banana|Fresh", "status": "verified"},
        {"truth": "Banana|Rotten", "predicted": "Banana|Rotten", "status": "verified"},
        {"truth": "Banana|Fresh", "predicted": "Banana|Fresh", "status": "retake"},
        {"truth": "Banana|Fresh", "predicted": None, "status": "retake"},
    ]
    for row in rows:
        row.update(attempts=1, seconds=0.1)
    summary = summarize(rows)
    assert summary["accepted_rate"] == 0.5
    assert summary["retake_rate"] == 0.5
    assert summary["accuracy_all"] == 0.5
    assert summary["accuracy_accepted"] == 0.5
    assert summary["rotten_called_fresh_accepted"] == 0.5
    image = banana()
    assert blur(image, 0) is image
    assert blur(image, 2).std() < image.std()
