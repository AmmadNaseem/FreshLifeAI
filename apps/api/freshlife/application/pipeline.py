"""Assessment use case as an explicit LangGraph state machine.

inspect -> produce_gate -> quality -> plan -> preprocess -> classify -> verify
  -> (uncertain and attempts left: plan again with different preprocessing)
  -> select -> explain (spoilage map) -> advise (verified only) -> finalize

Every adapter is reached through a domain port, read from ``self`` when a node runs.
"""

import json
import logging
from dataclasses import dataclass, field
from datetime import UTC, datetime
from typing import Literal, TypedDict
from uuid import uuid4

import numpy as np
from langgraph.graph import END, START, StateGraph

from freshlife.application.advice import AdviceService
from freshlife.application.explain import SPOILAGE_STAGE, explain_spoilage
from freshlife.application.policy import AssessmentPolicy
from freshlife.application.produce import NotProduceError, is_produce
from freshlife.application.verification import (
    decision_explanation,
    mirrored_checks,
    prediction_checks,
    quality_check,
)
from freshlife.domain.models import (
    AgentStep,
    AnalysisPlan,
    Assessment,
    Comparison,
    DecisionCheck,
    ImageQuality,
    Prediction,
)
from freshlife.domain.planning import next_untried, untried
from freshlife.domain.ports import (
    ImageProcessor,
    Planner,
    Predictor,
    ProduceGate,
    SpoilageExplainer,
)

logger = logging.getLogger(__name__)

# Graph steps outside the retry loop, and inside one plan-to-verify pass.
FIXED_STEPS = 9
STEPS_PER_ATTEMPT = 4
RECOVERY_FAILED = (
    "Sharpening or exposure correction did not give a reliable result in {count} "
    "attempt(s). Retake the photo in focus with even light."
)
REPEATED_PLAN = "The planner repeated a tried setting, so the agent chose the closest untried one."


def log_stage(report: Assessment, stage: str) -> None:
    logger.info(
        json.dumps(
            {
                "assessment_id": report.id,
                "timestamp": datetime.now(UTC).isoformat(),
                "stage": stage,
                "status": report.status,
            }
        )
    )


@dataclass
class Attempt:
    plan: AnalysisPlan
    processed: np.ndarray | None = None
    prediction: Prediction | None = None
    checks: list[DecisionCheck] = field(default_factory=list)
    mirrored: Prediction | None = None
    reliable: bool = False
    quality_after: ImageQuality | None = None


class AgentState(TypedDict, total=False):
    content: bytes
    image: np.ndarray
    rejected: bool
    report: Assessment
    attempts: list[Attempt]
    selected: Attempt | None


class FreshLifePipeline:
    def __init__(
        self,
        policy: AssessmentPolicy,
        classifier: Predictor,
        planner: Planner,
        advisor: AdviceService,
        processor: ImageProcessor,
        produce_gate: ProduceGate | None = None,
        explainer: SpoilageExplainer | None = None,
    ):
        self.policy = policy
        self.classifier = classifier
        self.planner = planner
        self.advisor = advisor
        self.processor = processor
        self.produce_gate = produce_gate
        self.explainer = explainer
        self.graph = self.build_graph()

    @property
    def model_ready(self) -> bool:
        return self.classifier.ready

    def build_graph(self):
        graph = StateGraph(AgentState)
        graph.add_node("inspect", self.inspect)
        graph.add_node("produce_gate", self.gate)
        graph.add_node("quality", self.quality)
        graph.add_node("plan", self.plan)
        graph.add_node("preprocess", self.preprocess)
        graph.add_node("classify", self.classify)
        graph.add_node("verify", self.verify)
        graph.add_node("select", self.select)
        graph.add_node("explain", self.explain)
        graph.add_node("advise", self.advise)
        graph.add_node("finalize", self.finalize)
        graph.add_edge(START, "inspect")
        graph.add_edge("inspect", "produce_gate")
        graph.add_conditional_edges(
            "produce_gate", self.after_gate, {"not_produce": END, "produce": "quality"}
        )
        graph.add_conditional_edges(
            "quality", self.after_quality, {"retake": "finalize", "acceptable": "plan"}
        )
        graph.add_edge("plan", "preprocess")
        graph.add_edge("preprocess", "classify")
        graph.add_conditional_edges(
            "classify", self.after_classify, {"unavailable": "finalize", "predicted": "verify"}
        )
        graph.add_conditional_edges(
            "verify", self.after_verify, {"retry": "plan", "done": "select"}
        )
        graph.add_edge("select", "explain")
        graph.add_conditional_edges(
            "explain", self.after_select, {"verified": "advise", "uncertain": "finalize"}
        )
        graph.add_edge("advise", "finalize")
        graph.add_edge("finalize", END)
        return graph.compile(name="freshlife-assessment")

    # --- nodes -------------------------------------------------------------

    def inspect(self, state: AgentState) -> AgentState:
        return {"image": self.processor.decode(state["content"]), "attempts": []}

    def gate(self, state: AgentState) -> AgentState:
        # Stop here, before planning or classification, if the photo is not produce.
        return {"rejected": not is_produce(self.produce_gate, state["image"])}

    def quality(self, state: AgentState) -> AgentState:
        quality = self.processor.quality(state["image"])
        report = Assessment(
            id=str(uuid4()),
            created_at=datetime.now(UTC),
            status="retake",
            quality=quality,
            stages=(["Fruit or vegetable check"] if self.produce_gate else [])
            + ["Image quality check"],
            model_mode=self.policy.model_mode,
        )
        if quality.acceptable:
            report.indicators = self.processor.indicators(state["image"])
        else:
            report.notes.extend(quality.issues)
        log_stage(report, "image_quality")
        return {"report": report}

    def plan(self, state: AgentState) -> AgentState:
        report, attempts = state["report"], state["attempts"]
        tried = [attempt.plan for attempt in attempts]
        if tried:
            proposal = self.planner.invoke(report.quality, tried=tried)
            report.stages.append(
                f"Re-planning after an uncertain result (attempt {len(tried) + 1})"
            )
        else:
            proposal = self.planner.invoke(report.quality)
            report.stages.append("Adaptive planning")
        # Keeps the plan new and within the configured operations (an LLM may stray).
        plan = next_untried(proposal, tried, REPEATED_PLAN, self.policy.sharpen_methods)
        if plan is None:  # after_verify loops only while a variant is left
            raise RuntimeError("No untried preprocessing variant is left.")
        log_stage(report, "planning")
        return {"attempts": [*attempts, Attempt(plan=plan)]}

    def preprocess(self, state: AgentState) -> AgentState:
        current = state["attempts"][-1]
        current.processed = self.processor.prepare(state["image"], current.plan)
        # Re-measured so the trace shows what sharpening or exposure correction changed.
        current.quality_after = self.processor.quality(current.processed)
        if len(state["attempts"]) == 1:
            state["report"].stages.append("Preprocessing")
        return {}

    def classify(self, state: AgentState) -> AgentState:
        report, current = state["report"], state["attempts"][-1]
        current.prediction = self.classifier.predict(current.processed)
        log_stage(report, "classification")
        if current.prediction is not None and len(state["attempts"]) == 1:
            report.stages.extend(["Feature extraction", "SVM classification"])
        return {}

    def verify(self, state: AgentState) -> AgentState:
        report, current = state["report"], state["attempts"][-1]
        prediction = current.prediction
        if prediction is None:  # after_classify routes here only with a prediction
            raise RuntimeError("Verification needs a prediction.")
        checks = [quality_check(report), *prediction_checks(prediction, self.policy, "original")]
        reliable = all(check.passed for check in checks)
        if reliable and self.policy.verify_flip:
            current.mirrored = self.classifier.predict(self.processor.mirror(current.processed))
            checks.extend(mirrored_checks(prediction, current.mirrored, self.policy))
            reliable = all(check.passed for check in checks)
            if "Mirrored-image consistency check" not in report.stages:
                report.stages.append("Mirrored-image consistency check")
        current.checks, current.reliable = checks, reliable
        if "Confidence verification" not in report.stages:
            report.stages.append("Confidence verification")
        log_stage(report, "verification")
        return {}

    def select(self, state: AgentState) -> AgentState:
        """Reports the first verified attempt, otherwise the most confident uncertain one."""
        report, attempts = state["report"], state["attempts"]
        chosen = next(
            (attempt for attempt in attempts if attempt.reliable),
            max(attempts, key=lambda attempt: attempt.prediction.confidence),
        )
        report.plan = chosen.plan
        report.prediction = chosen.prediction
        report.status = "verified" if chosen.reliable else "uncertain"
        if not chosen.reliable:
            report.notes.extend(check.detail for check in chosen.checks if not check.passed)
            if report.quality.needs_recovery:
                # Correction was tried on every attempt and none gave a reliable result.
                report.status = "retake"
                report.notes.append(RECOVERY_FAILED.format(count=len(attempts)))
        return {"selected": chosen}

    def explain(self, state: AgentState) -> AgentState:
        report, chosen = state["report"], state["selected"]
        processed = chosen.processed if chosen else None
        report.spoilage_map = explain_spoilage(
            self.explainer, state["image"], processed, report.prediction
        )
        if report.spoilage_map is not None:
            report.stages.append(SPOILAGE_STAGE)
        return {}

    def advise(self, state: AgentState) -> AgentState:
        report = state["report"]
        if report.prediction is None:
            raise RuntimeError("Advice needs a verified prediction.")
        report.storage = self.advisor.advise(report.prediction)
        if report.storage is not None:
            report.stages.append("Storage advice from the knowledge base")
        log_stage(report, "advice")
        return {}

    def finalize(self, state: AgentState) -> AgentState:
        report, attempts = state["report"], state.get("attempts", [])
        chosen = state.get("selected")
        if attempts and chosen is None:  # the classifier had no model loaded
            report.plan = attempts[-1].plan
            report.status = "model_unavailable"
            report.notes.append("Train and install a classifier artifact, then restart the API.")
        report.agent_trace = [
            AgentStep(
                attempt=number,
                plan=attempt.plan,
                prediction=attempt.prediction,
                outcome="model_unavailable"
                if attempt.prediction is None
                else "verified"
                if attempt.reliable
                else "uncertain",
                failed_checks=[check.id for check in attempt.checks if not check.passed],
                selected=attempt is chosen,
                quality_after=attempt.quality_after,
            )
            for number, attempt in enumerate(attempts, start=1)
        ]
        checks = chosen.checks if chosen else [quality_check(report)]
        report.explanation = decision_explanation(
            report, checks, chosen.mirrored if chosen else None
        )
        report.notes.append(
            "Visible appearance only; this assessment cannot determine food safety."
        )
        report.notes.append(
            "Brown-pixel measurements include the background and are not a defect diagnosis."
        )
        log_stage(report, "finalize")
        return {}

    # --- routing -----------------------------------------------------------

    @staticmethod
    def after_gate(state: AgentState) -> Literal["not_produce", "produce"]:
        return "not_produce" if state["rejected"] else "produce"

    @staticmethod
    def after_quality(state: AgentState) -> Literal["retake", "acceptable"]:
        return "acceptable" if state["report"].quality.acceptable else "retake"

    @staticmethod
    def after_classify(state: AgentState) -> Literal["unavailable", "predicted"]:
        return "predicted" if state["attempts"][-1].prediction is not None else "unavailable"

    def after_verify(self, state: AgentState) -> Literal["retry", "done"]:
        attempts = state["attempts"]
        if attempts[-1].reliable or len(attempts) >= self.policy.max_attempts:
            return "done"
        tried = [attempt.plan for attempt in attempts]
        return "retry" if untried(tried, self.policy.sharpen_methods) else "done"

    @staticmethod
    def after_select(state: AgentState) -> Literal["verified", "uncertain"]:
        return "verified" if state["report"].status == "verified" else "uncertain"

    # --- entry point -------------------------------------------------------

    def run(self, content: bytes) -> Assessment:
        limit = FIXED_STEPS + STEPS_PER_ATTEMPT * self.policy.max_attempts
        result = self.graph.invoke({"content": content}, {"recursion_limit": limit})
        if result.get("rejected"):
            raise NotProduceError()
        return result["report"]


def compare(first: Assessment, second: Assessment) -> Comparison:
    a, b = first.prediction, second.prediction
    if (
        first.status != "verified"
        or second.status != "verified"
        or not a
        or not b
        or a.produce != b.produce
    ):
        return Comparison(
            first=first,
            second=second,
            preferred="incomparable",
            reason="Use two reliable assessments of the same produce category.",
        )
    ranks = {"Fresh": 2, "Semi-fresh": 1, "Rotten": 0}
    delta = ranks[a.freshness] - ranks[b.freshness]
    preference = "first" if delta > 0 else "second" if delta < 0 else "tie"
    return Comparison(
        first=first,
        second=second,
        preferred=preference,
        reason="Compared predicted freshness categories; confidence is not a quality score.",
    )
