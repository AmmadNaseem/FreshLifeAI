import json
import logging
from datetime import UTC, datetime
from uuid import uuid4

from langchain_core.runnables import RunnableLambda

from freshlife.core.config import Settings
from freshlife.domain.models import Assessment, Comparison
from freshlife.domain.ports import ImageProcessor, Planner, Predictor, StorageProvider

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
        settings: Settings,
        classifier: Predictor,
        planner: Planner,
        storage: StorageProvider,
        processor: ImageProcessor,
    ):
        self.settings = settings
        self.classifier = classifier
        self.planner = planner
        self.storage = storage
        self.processor = processor
        self.chain = (
            RunnableLambda(self.inspect)
            | RunnableLambda(self.analyze)
            | RunnableLambda(self.verify)
        )

    def inspect(self, content: bytes) -> dict:
        image = self.processor.decode(content)
        quality = self.processor.quality(image)
        report = Assessment(
            id=str(uuid4()),
            created_at=datetime.now(UTC),
            status="retake",
            quality=quality,
            stages=["Image quality check"],
            model_mode=self.settings.feature_mode,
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
        if prediction:
            reliable = (
                prediction.confidence >= self.settings.confidence_threshold
                and prediction.margin >= self.settings.margin_threshold
            )
            if reliable and self.settings.verify_flip:
                second = self.classifier.predict(self.processor.mirror(state["processed"]))
                reliable = bool(
                    second
                    and second.produce == prediction.produce
                    and second.freshness == prediction.freshness
                    and second.confidence >= self.settings.confidence_threshold
                    and second.margin >= self.settings.margin_threshold
                )
                report.stages.append("Mirrored-image consistency check")
            report.status = "verified" if reliable else "uncertain"
            report.stages.append("Confidence verification")
            if reliable:
                report.storage = self.storage(prediction.produce)
            else:
                report.notes.append(
                    "Prediction is uncertain. Retake with one supported item clearly visible."
                )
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
