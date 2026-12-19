import io
from dataclasses import replace
from itertools import cycle

import numpy as np
import pytest
from fastapi.testclient import TestClient
from PIL import Image

from freshlife.application.pipeline import compare
from freshlife.core.bootstrap import build_pipeline
from freshlife.core.config import load_settings
from freshlife.domain.models import Prediction
from freshlife.infrastructure.vision.processing import decode_image
from freshlife.main import app
from freshlife.ml.training import original_group, parse_label


def image_bytes(flat=False):
    pixels = (
        np.full((160, 160, 3), 128, dtype=np.uint8)
        if flat
        else np.random.default_rng(7).integers(40, 210, (160, 160, 3), dtype=np.uint8)
    )
    output = io.BytesIO()
    Image.fromarray(pixels).save(output, format="PNG")
    return output.getvalue()


@pytest.fixture
def pipeline(tmp_path):
    return build_pipeline(
        load_settings(model_path=tmp_path / "missing.joblib", planner_provider="rules")
    )


def test_invalid_upload_rejected():
    with pytest.raises(ValueError):
        decode_image(b"not an image", load_settings())


def test_pixel_limit():
    with pytest.raises(ValueError):
        decode_image(image_bytes(), load_settings(max_pixels=100))


def test_blur_requests_retake(pipeline):
    result = pipeline.run(image_bytes(flat=True))
    assert result.status == "retake"
    assert result.prediction is None


def test_missing_model_is_explicit(pipeline):
    result = pipeline.run(image_bytes())
    assert result.status == "model_unavailable"
    assert result.prediction is None


@pytest.mark.parametrize(
    "confidence,margin,status",
    [(0.9, 0.5, "verified"), (0.4, 0.1, "uncertain"), (0.9, 0.01, "uncertain")],
)
def test_confidence_gate(pipeline, monkeypatch, confidence, margin, status):
    prediction = Prediction(
        produce="Banana", freshness="Fresh", confidence=confidence, margin=margin, alternatives={}
    )
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: prediction)
    result = pipeline.run(image_bytes())
    assert result.status == status
    assert bool(result.storage) == (status == "verified")


def test_comparison_abstains(pipeline):
    result = pipeline.run(image_bytes(flat=True))
    assert compare(result, result).preferred == "incomparable"


def test_inconsistent_prediction_abstains(pipeline, monkeypatch):
    # Every attempt the agent makes sees the same disagreement.
    predictions = cycle(
        [
            Prediction(
                produce="Banana", freshness="Fresh", confidence=0.95, margin=0.7, alternatives={}
            ),
            Prediction(
                produce="Tomato", freshness="Fresh", confidence=0.95, margin=0.7, alternatives={}
            ),
        ]
    )
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: next(predictions))
    result = pipeline.run(image_bytes())
    assert result.status == "uncertain"
    assert result.storage is None
    assert result.explanation is not None
    failed = [check.id for check in result.explanation.checks if not check.passed]
    assert failed == ["mirror_agreement"]
    assert "Tomato" in result.explanation.summary
    assert result.explanation.mirrored_prediction.produce == "Tomato"


@pytest.mark.parametrize(
    "confidence,margin,failed_id,detail",
    [
        (0.58, 0.2, "mirrored_confidence", "58.0%"),
        (0.68, 0.08, "mirrored_margin", "8.0 percentage points"),
    ],
)
def test_mirror_uncertainty_explains_exact_failed_threshold(
    pipeline, monkeypatch, confidence, margin, failed_id, detail
):
    original = Prediction(
        produce="Banana", freshness="Semi-fresh", confidence=0.744, margin=0.507, alternatives={}
    )
    mirrored = original.model_copy(update={"confidence": confidence, "margin": margin})
    predictions = cycle([original, mirrored])
    monkeypatch.setattr(pipeline.classifier, "predict", lambda _: next(predictions))
    result = pipeline.run(image_bytes())
    assert result.status == "uncertain"
    assert result.storage is None
    checks = result.explanation.checks
    assert all(c.passed for c in checks if c.id.startswith("original_"))
    assert [c.id for c in checks if not c.passed] == [failed_id]
    assert detail in result.explanation.summary
    assert "blurry" not in result.explanation.summary.lower()


def test_skipped_mirror_is_not_reported_as_passed(pipeline, monkeypatch):
    pipeline.policy = replace(pipeline.policy, verify_flip=False)
    prediction = Prediction(
        produce="Banana", freshness="Fresh", confidence=0.9, margin=0.7, alternatives={}
    )
    monkeypatch.setattr(pipeline.classifier, "predict", lambda _: prediction)
    result = pipeline.run(image_bytes())
    assert result.status == "verified"
    assert result.explanation.mirrored_prediction is None
    assert not any(c.id.startswith("mirror") for c in result.explanation.checks)


def test_unavailable_mirror_is_explained(pipeline, monkeypatch):
    prediction = Prediction(
        produce="Banana", freshness="Fresh", confidence=0.9, margin=0.7, alternatives={}
    )
    predictions = cycle([prediction, None])
    monkeypatch.setattr(pipeline.classifier, "predict", lambda _: next(predictions))
    result = pipeline.run(image_bytes())
    assert result.status == "uncertain"
    assert "unavailable" in result.explanation.summary
    assert any(c.id == "mirror_available" and not c.passed for c in result.explanation.checks)


def test_label_and_augmentation_group():
    from pathlib import Path

    assert parse_label("Semi_Fresh eggplant(4-8)") == "Eggplant|Semi-fresh"
    assert original_group(Path("aug_23_Banana (9).jpeg")) == "banana (9).jpeg"


def test_api_validation():
    with TestClient(app) as client:
        response = client.post(
            "/api/v1/assessments", files={"file": ("test.jpg", b"invalid", "image/jpeg")}
        )
        assert response.status_code == 422
        assert client.get("/api/v1/health").status_code == 200


def test_comparison_uses_freshness_not_confidence(pipeline):
    base = pipeline.run(image_bytes(flat=True))
    first = base.model_copy(
        update={
            "status": "verified",
            "prediction": Prediction(
                produce="Tomato", freshness="Fresh", confidence=0.7, margin=0.3, alternatives={}
            ),
        }
    )
    second = base.model_copy(
        update={
            "status": "verified",
            "prediction": Prediction(
                produce="Tomato", freshness="Rotten", confidence=0.99, margin=0.8, alternatives={}
            ),
        }
    )
    assert compare(first, second).preferred == "first"
    assert compare(first, first).preferred == "tie"


def test_comparison_rejects_different_produce(pipeline):
    base = pipeline.run(image_bytes(flat=True))
    first = base.model_copy(
        update={
            "status": "verified",
            "prediction": Prediction(
                produce="Tomato", freshness="Fresh", confidence=0.9, margin=0.5, alternatives={}
            ),
        }
    )
    second = base.model_copy(
        update={
            "status": "verified",
            "prediction": Prediction(
                produce="Banana", freshness="Fresh", confidence=0.9, margin=0.5, alternatives={}
            ),
        }
    )
    assert compare(first, second).preferred == "incomparable"
