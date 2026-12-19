"""LangGraph agent loop: bounded re-planning when verification is uncertain."""

from itertools import cycle

import pytest
from test_pipeline import image_bytes

from freshlife.core.bootstrap import build_pipeline
from freshlife.core.config import load_settings
from freshlife.domain.models import AnalysisPlan, ImageQuality, Prediction
from freshlife.domain.planning import next_untried, variant, variants
from freshlife.infrastructure.agents.planner import RulePlanner


def prediction(confidence=0.9, margin=0.6, produce="Banana", freshness="Fresh"):
    return Prediction(
        produce=produce,
        freshness=freshness,
        confidence=confidence,
        margin=margin,
        alternatives={},
    )


def pipeline_with(tmp_path, attempts):
    return build_pipeline(
        load_settings(
            model_path=tmp_path / "missing.joblib",
            planner_provider="rules",
            agent_max_attempts=attempts,
            advice_writer="template",
            agent_retry_scope="always",
        )
    )


def test_uncertain_result_is_retried_with_different_preprocessing(tmp_path, monkeypatch):
    pipeline = pipeline_with(tmp_path, 3)
    # Attempt 1 is uncertain; attempt 2 (original and mirrored) is confident.
    results = iter([prediction(0.4, 0.05), prediction(), prediction()])
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: next(results))
    report = pipeline.run(image_bytes())
    assert report.status == "verified"
    assert [step.outcome for step in report.agent_trace] == ["uncertain", "verified"]
    assert [step.selected for step in report.agent_trace] == [False, True]
    first, second = (variant(step.plan) for step in report.agent_trace)
    assert first != second
    assert report.agent_trace[0].failed_checks == ["original_confidence", "original_margin"]
    assert report.plan == report.agent_trace[1].plan
    assert report.storage is not None and report.storage.produce == "Banana"
    assert any(stage.startswith("Re-planning") for stage in report.stages)


@pytest.mark.parametrize("attempts", [1, 2, 4])
def test_attempts_are_bounded_by_configuration(tmp_path, monkeypatch, attempts):
    pipeline = pipeline_with(tmp_path, attempts)
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: prediction(0.4, 0.05))
    report = pipeline.run(image_bytes())
    assert report.status == "uncertain"
    assert len(report.agent_trace) == attempts
    assert len({variant(step.plan) for step in report.agent_trace}) == attempts
    assert report.storage is None


def test_most_confident_uncertain_attempt_is_reported(tmp_path, monkeypatch):
    pipeline = pipeline_with(tmp_path, 3)
    results = cycle([prediction(0.5, 0.05), prediction(0.6, 0.05), prediction(0.55, 0.05)])
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: next(results))
    report = pipeline.run(image_bytes())
    assert report.prediction.confidence == 0.6
    assert [step.selected for step in report.agent_trace] == [False, True, False]


def test_missing_model_is_not_retried(tmp_path):
    report = pipeline_with(tmp_path, 4).run(image_bytes())
    assert report.status == "model_unavailable"
    assert [step.outcome for step in report.agent_trace] == ["model_unavailable"]


def test_retake_skips_the_agent_loop(tmp_path):
    report = pipeline_with(tmp_path, 4).run(image_bytes(flat=True))
    assert report.status == "retake"
    assert report.agent_trace == []


def test_planner_receives_tried_plans_and_repeats_are_replaced(tmp_path, monkeypatch):
    pipeline = pipeline_with(tmp_path, 3)
    seen = []

    class StubbornPlanner:
        def invoke(self, quality, /, tried=()):
            seen.append(list(tried))
            return AnalysisPlan(reason="always the same", provider="test")

    pipeline.planner = StubbornPlanner()
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: prediction(0.4, 0.05))
    report = pipeline.run(image_bytes())
    assert [len(plans) for plans in seen] == [0, 1, 2]
    assert len({variant(step.plan) for step in report.agent_trace}) == 3
    assert "untried" in report.agent_trace[1].plan.reason


def test_rule_planner_moves_to_an_untried_variant():
    planner = RulePlanner(load_settings())
    quality = ImageQuality(blur_score=100, brightness=120, noise=1, acceptable=True)
    first = planner.invoke(quality)
    second = planner.invoke(quality, tried=[first])
    assert variant(second) != variant(first)


def test_next_untried_exhausts_every_variant():
    tried = [
        AnalysisPlan(denoise=d, enhance_contrast=c, sharpen=s, exposure=e, reason="x")
        for d, c, s, e in variants()
    ]
    assert next_untried(tried[0], tried, "x") is None
