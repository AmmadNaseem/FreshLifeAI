import json
import logging
from datetime import UTC, datetime
from uuid import uuid4

from langchain_core.runnables import RunnableLambda

from freshlife.application.policy import AssessmentPolicy
from freshlife.application.produce import ensure_produce
from freshlife.application.verification import (
    decision_explanation,
    mirrored_checks,
    prediction_checks,
    quality_check,
)
from freshlife.domain.models import Assessment, Comparison
from freshlife.domain.ports import (
    ImageProcessor,
    Planner,
    Predictor,
    ProduceGate,
    StorageProvider,
)

logger = logging.getLogger(__name__)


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


class FreshLifePipeline:
    def __init__(
        self,
        policy: AssessmentPolicy,
        classifier: Predictor,
        planner: Planner,
        storage: StorageProvider,
        processor: ImageProcessor,
        produce_gate: ProduceGate | None = None,
    ):
        self.policy = policy
        self.classifier = classifier
        self.planner = planner
        self.storage = storage
        self.processor = processor
        self.produce_gate = produce_gate
        self.chain = (
            RunnableLambda(self.inspect)
            | RunnableLambda(self.analyze)
            | RunnableLambda(self.verify)
        )

    @property
    def model_ready(self) -> bool:
        return self.classifier.ready

    def inspect(self, content: bytes) -> dict:
        image = self.processor.decode(content)
        # Stop here, before planning or classification, if the photo is not produce.
        ensure_produce(self.produce_gate, image)
        quality = self.processor.quality(image)
        report = Assessment(
            id=str(uuid4()),
            created_at=datetime.now(UTC),
            status="retake",
            quality=quality,
            stages=(["Fruit or vegetable check"] if self.produce_gate else [])
            + ["Image quality check"],
            model_mode=self.policy.model_mode,
        )
        log_stage(report, "image_quality")
        return {"image": image, "report": report}

    def analyze(self, state: dict) -> dict:
        report = state["report"]
        if not report.quality.acceptable:
            report.notes.extend(report.quality.issues)
            return state
        report.plan = self.planner.invoke(report.quality)
        log_stage(report, "planning")
        image = self.processor.prepare(state["image"], report.plan)
        state["processed"] = image
        report.stages.extend(["Adaptive planning", "Preprocessing"])
        report.indicators = self.processor.indicators(state["image"])
        report.prediction = self.classifier.predict(image)
        log_stage(report, "classification")
        if report.prediction is None:
            report.status = "model_unavailable"
            report.notes.append("Train and install a classifier artifact, then restart the API.")
        else:
            report.stages.extend(["Feature extraction", "SVM classification"])
        return state

    def verify(self, state: dict) -> Assessment:
        report = state["report"]
        prediction = report.prediction
        checks = [quality_check(report)]
        second = None
        if prediction:
            checks.extend(prediction_checks(prediction, self.policy, "original"))
            reliable = all(check.passed for check in checks)
            if reliable and self.policy.verify_flip:
                second = self.classifier.predict(self.processor.mirror(state["processed"]))
                checks.extend(mirrored_checks(prediction, second, self.policy))
                reliable = all(check.passed for check in checks)
                report.stages.append("Mirrored-image consistency check")
            report.status = "verified" if reliable else "uncertain"
            report.stages.append("Confidence verification")
            if reliable:
                report.storage = self.storage(prediction.produce)
            else:
                report.notes.extend(check.detail for check in checks if not check.passed)
        report.explanation = decision_explanation(report, checks, second)
        report.notes.append(
            "Visible appearance only; this assessment cannot determine food safety."
        )
        report.notes.append(
            "Brown-pixel measurements include the background and are not a defect diagnosis."
        )
        log_stage(report, "verification")
        return report

    def run(self, content: bytes) -> Assessment:
        return self.chain.invoke(content)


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
