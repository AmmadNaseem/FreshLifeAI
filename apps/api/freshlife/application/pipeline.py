"""Assessment use case as an explicit LangGraph state machine.

inspect -> produce_gate -> quality -> plan -> preprocess
  -> open_set (first pass): is the item one of the trained produce kinds?
     - yes: classify -> verify
       -> (uncertain, photo needs recovery and attempts left: plan again)
       -> select -> explain (spoilage map) -> advise (verified only) -> finalize
     - no:  identify (CLIP vocabulary + vision model, cross-checked) -> explain
       (colour map) -> advise_estimate (retrieved storage advice) -> finalize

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
from freshlife.application.explain import SPOILAGE_STAGE, explain_colour, explain_spoilage
from freshlife.application.identify import EstimatePolicy, estimate
from freshlife.application.open_set import OpenSetPolicy, check_open_set
from freshlife.application.policy import AssessmentPolicy
from freshlife.application.produce import NotProduceError, is_produce
from freshlife.application.retrieval_advice import RetrievedAdviceService
from freshlife.application.verification import (
    colour_check,
    decision_explanation,
    estimate_explanation,
    mirrored_checks,
    open_set_checks,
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
    OutOfDistributionScorer,
    Planner,
    Predictor,
    ProduceGate,
    ProduceNamer,
    SpoilageExplainer,
    SupportedProduceScorer,
    VisionDescriber,
)

logger = logging.getLogger(__name__)

# Graph steps outside the retry loop (with a margin), and inside one plan-to-verify pass.
FIXED_STEPS = 10
STEPS_PER_ATTEMPT = 4
RECOVERY_FAILED = (
    "Sharpening or exposure correction did not give a reliable result in {count} "
    "attempt(s). Retake the photo in focus with even light."
)
REPEATED_PLAN = "The planner repeated a tried setting, so the agent chose the closest untried one."
OPEN_SET_STAGE = "Trained produce check (CLIP and DINO)"
ESTIMATE_NOTE = (
    "This item is not one of the produce kinds the model was trained on. Its name and "
    "freshness are estimated by CLIP and a vision language model and are not verified."
)


@dataclass(frozen=True, slots=True)
class OpenSetTools:
    """Adapters and policies for the open-set check and the estimate branch."""

    policy: OpenSetPolicy
    estimate_policy: EstimatePolicy
    advisor: RetrievedAdviceService
    supported: SupportedProduceScorer | None = None
    ood: OutOfDistributionScorer | None = None
    namer: ProduceNamer | None = None
    describer: VisionDescriber | None = None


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
        open_set: OpenSetTools | None = None,
    ):
        self.policy = policy
        self.classifier = classifier
        self.planner = planner
        self.advisor = advisor
        self.processor = processor
        self.produce_gate = produce_gate
        self.explainer = explainer
        self.open_set = open_set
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
        graph.add_node("open_set", self.check_supported)
        graph.add_node("identify", self.identify)
        graph.add_node("advise_estimate", self.advise_estimate)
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
        graph.add_conditional_edges(
            "preprocess", self.after_preprocess, {"check": "open_set", "classify": "classify"}
        )
        graph.add_conditional_edges(
            "open_set", self.after_open_set, {"supported": "classify", "unknown": "identify"}
        )
        graph.add_edge("identify", "explain")
        graph.add_conditional_edges(
            "classify", self.after_classify, {"unavailable": "finalize", "predicted": "verify"}
        )
        graph.add_conditional_edges(
            "verify", self.after_verify, {"retry": "plan", "done": "select"}
        )
        graph.add_edge("select", "explain")
        graph.add_conditional_edges(
            "explain",
            self.after_explain,
            {"verified": "advise", "estimated": "advise_estimate", "uncertain": "finalize"},
        )
        graph.add_edge("advise", "finalize")
        graph.add_edge("advise_estimate", "finalize")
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
        checks = [
            quality_check(report),
            *open_set_checks(report),
            *prediction_checks(prediction, self.policy, "original"),
        ]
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

    def check_supported(self, state: AgentState) -> AgentState:
        """Runs once, on the first pass's preprocessed image (the classifier's input)."""
        report, tools = state["report"], self.open_set
        if tools is None:  # after_preprocess routes here only with the tools
            raise RuntimeError("The open-set check needs its adapters.")
        first = state["attempts"][0].processed
        if first is None:
            raise RuntimeError("The open-set check needs the preprocessed image.")
        report.open_set = check_open_set(tools.supported, tools.ood, first, tools.policy)
        report.stages.append(OPEN_SET_STAGE)
        log_stage(report, "open_set")
        return {}

    def identify(self, state: AgentState) -> AgentState:
        report, tools = state["report"], self.open_set
        if tools is None:
            raise RuntimeError("Identification needs the open-set adapters.")
        report.plan = state["attempts"][-1].plan
        report.estimate = estimate(
            tools.namer, tools.describer, state["image"], tools.estimate_policy
        )
        report.status = "uncertain" if report.estimate.abstained else "estimated"
        report.stages.append("Open-vocabulary identification (CLIP)")
        if report.estimate.vision_model:
            report.stages.append("Vision model cross-check")
        report.notes.append(ESTIMATE_NOTE)
        if report.estimate.abstained:
            report.notes.append(report.estimate.reason)
        log_stage(report, "identify")
        return {"selected": None}

    def advise_estimate(self, state: AgentState) -> AgentState:
        report, tools = state["report"], self.open_set
        estimate_ = report.estimate
        if tools is None or estimate_ is None or estimate_.name is None:
            raise RuntimeError("Advice for an estimate needs a named estimate.")
        names = [estimate_.name]
        if tools.namer is not None:
            names += tools.namer.aliases(estimate_.name)
        names += [item.name for item in estimate_.candidates if item.source == "vision_llm"]
        report.storage = tools.advisor.advise(list(dict.fromkeys(names)), estimate_.freshness)
        report.stages.append(
            "Storage advice retrieved from the indexed sources (RAG)"
            if report.storage.grounding == "retrieved"
            else "General storage guidance (no matching record retrieved)"
        )
        log_stage(report, "advice")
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
        report, chosen = state["report"], state.get("selected")
        if report.estimate is not None:
            report.spoilage_map = explain_colour(self.explainer, state["image"])
        else:
            processed = chosen.processed if chosen else None
            report.spoilage_map = explain_spoilage(
                self.explainer, state["image"], processed, report.prediction
            )
            self.check_colour(report, chosen)
        if report.spoilage_map is not None:
            report.stages.append(SPOILAGE_STAGE)
        return {}

    def check_colour(self, report: Assessment, chosen: Attempt | None) -> None:
        """A Fresh verdict must agree with the colour analysis: a banana that is brown
        all over is not verified as Fresh because the classifier leaned on its shape."""
        prediction, spoilage = report.prediction, report.spoilage_map
        if (
            chosen is None
            or prediction is None
            or prediction.freshness != "Fresh"
            or spoilage is None
            or spoilage.affected_area_percent is None
        ):
            return
        check = colour_check(
            prediction.freshness,
            spoilage.affected_area_percent,
            self.policy.fresh_max_discoloured_percent,
        )
        chosen.checks.append(check)
        if not check.passed and chosen.reliable:
            chosen.reliable = False
            report.status = "uncertain"
            report.notes.append(check.detail)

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
        if attempts and chosen is None and report.estimate is None:  # no model loaded
            report.plan = attempts[-1].plan
            report.status = "model_unavailable"
            report.notes.append("Train and install a classifier artifact, then restart the API.")
        report.agent_trace = [
            AgentStep(
                attempt=number,
                plan=attempt.plan,
                prediction=attempt.prediction,
                outcome="outside_trained_classes"
                if report.estimate is not None
                else "model_unavailable"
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
        if report.estimate is not None:
            report.explanation = estimate_explanation(
                report, [quality_check(report), *open_set_checks(report)]
            )
        else:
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

    def after_preprocess(self, state: AgentState) -> Literal["check", "classify"]:
        first_pass = len(state["attempts"]) == 1 and state["report"].open_set is None
        return "check" if self.open_set is not None and first_pass else "classify"

    @staticmethod
    def after_open_set(state: AgentState) -> Literal["supported", "unknown"]:
        check = state["report"].open_set
        return "unknown" if check is not None and not check.supported else "supported"

    @staticmethod
    def after_classify(state: AgentState) -> Literal["unavailable", "predicted"]:
        return "predicted" if state["attempts"][-1].prediction is not None else "unavailable"

    def after_verify(self, state: AgentState) -> Literal["retry", "done"]:
        attempts = state["attempts"]
        if attempts[-1].reliable or len(attempts) >= self.policy.max_attempts:
            return "done"
        if self.policy.retry_scope == "recovery" and not state["report"].quality.needs_recovery:
            # A sharp, well-exposed photo keeps its first, unaltered result: re-processing
            # it only trades a correct uncertain answer for a confident wrong one.
            return "done"
        tried = [attempt.plan for attempt in attempts]
        return "retry" if untried(tried, self.policy.sharpen_methods) else "done"

    @staticmethod
    def after_explain(state: AgentState) -> Literal["verified", "estimated", "uncertain"]:
        status = state["report"].status
        return status if status in {"verified", "estimated"} else "uncertain"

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
