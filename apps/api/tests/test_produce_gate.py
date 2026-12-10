import numpy as np
import pytest
from fastapi.testclient import TestClient
from test_pipeline import image_bytes

from freshlife.api.app import create_app
from freshlife.application.produce import NOT_PRODUCE_MESSAGE, NotProduceError
from freshlife.core.bootstrap import build_pipeline
from freshlife.core.config import Settings
from freshlife.domain.models import ProduceCheck
from freshlife.infrastructure.vision.inspector import OpenCVInspector
from freshlife.infrastructure.vision.produce_gate import OTHER, PRODUCE, build_produce_gate, decide


class FakeGate:
    def __init__(self, is_produce: bool):
        self.is_produce = is_produce
        self.calls = 0

    def check(self, image):
        self.calls += 1
        return ProduceCheck(is_produce=self.is_produce, score=0.0, label="cat")


def settings(tmp_path, **values):
    return Settings(model_path=tmp_path / "missing.joblib", planner_provider="rules", **values)


def test_rejected_image_stops_pipeline_before_classification(tmp_path, monkeypatch):
    pipeline = build_pipeline(settings(tmp_path), FakeGate(False))
    called = []
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: called.append(image))
    monkeypatch.setattr(pipeline.planner, "invoke", lambda quality: called.append(quality))
    with pytest.raises(NotProduceError, match="fruit or vegetable"):
        pipeline.run(image_bytes())
    assert called == []


def test_accepted_image_continues(tmp_path):
    gate = FakeGate(True)
    result = build_pipeline(settings(tmp_path), gate).run(image_bytes())
    assert gate.calls == 1
    assert result.stages[0] == "Fruit or vegetable check"
    assert result.status == "model_unavailable"


def test_inspection_rejects_non_produce(tmp_path):
    with pytest.raises(NotProduceError):
        OpenCVInspector(settings(tmp_path), FakeGate(False)).inspect(image_bytes())


@pytest.mark.parametrize("endpoint", ["assessments", "inspections"])
def test_routes_return_friendly_message(tmp_path, monkeypatch, endpoint):
    monkeypatch.setattr("freshlife.api.app.build_gate", lambda config: FakeGate(False))
    with TestClient(create_app(settings(tmp_path))) as client:
        response = client.post(
            f"/api/v1/{endpoint}", files={"file": ("cat.png", image_bytes(), "image/png")}
        )
    assert response.status_code == 422
    assert response.json() == {"detail": NOT_PRODUCE_MESSAGE}
    assert response.headers["x-freshlife-error"] == "not_produce"


def test_comparison_rejects_either_image(tmp_path, monkeypatch):
    monkeypatch.setattr("freshlife.api.app.build_gate", lambda config: FakeGate(False))
    with TestClient(create_app(settings(tmp_path))) as client:
        response = client.post(
            "/api/v1/comparisons",
            files={
                "first": ("a.png", image_bytes(), "image/png"),
                "second": ("b.png", image_bytes(), "image/png"),
            },
        )
    assert response.status_code == 422
    assert response.json()["detail"] == NOT_PRODUCE_MESSAGE


def test_decision_sums_produce_probability():
    probabilities = np.zeros(len(PRODUCE) + len(OTHER))
    probabilities[PRODUCE.index("banana")] = 0.3
    probabilities[PRODUCE.index("fruit")] = 0.3
    probabilities[len(PRODUCE) + OTHER.index("dog")] = 0.4
    accepted = decide(probabilities, 0.5)
    assert accepted.is_produce and accepted.label == "dog"
    assert not decide(probabilities, 0.7).is_produce


def test_gate_can_be_disabled(tmp_path):
    assert build_produce_gate(settings(tmp_path, produce_gate="off")) is None
    assert build_produce_gate(settings(tmp_path, produce_gate="clip")) is not None


def test_unavailable_model_fails_open(tmp_path, monkeypatch):
    gate = build_produce_gate(
        settings(tmp_path, produce_gate="clip", produce_gate_model="missing/model")
    )
    monkeypatch.setitem(__import__("sys").modules, "torch", None)
    assert gate.check(np.zeros((64, 64, 3), dtype=np.uint8)).is_produce
