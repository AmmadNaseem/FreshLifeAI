"""Composition root: the only place that selects concrete adapters and reads Settings."""

from freshlife.application.inspection import InspectionService
from freshlife.application.pipeline import FreshLifePipeline
from freshlife.application.policy import AssessmentPolicy
from freshlife.core.config import Settings
from freshlife.domain.ports import CourseLabRunner, ImageInspector, ProduceGate
from freshlife.infrastructure.agents.planner import RulePlanner, build_planner
from freshlife.infrastructure.knowledge.storage import storage_for
from freshlife.infrastructure.ml.classifier import Classifier
from freshlife.infrastructure.vision.course_lab import OpenCVCourseLab
from freshlife.infrastructure.vision.inspector import OpenCVInspectionRenderer
from freshlife.infrastructure.vision.processor import OpenCVProcessor
from freshlife.infrastructure.vision.produce_gate import build_produce_gate


def assessment_policy(settings: Settings) -> AssessmentPolicy:
    return AssessmentPolicy(
        model_mode=settings.feature_mode,
        confidence_threshold=settings.confidence_threshold,
        margin_threshold=settings.margin_threshold,
        verify_flip=settings.verify_flip,
    )


def build_course_lab(settings: Settings) -> CourseLabRunner:
    return OpenCVCourseLab(settings)


def build_gate(settings: Settings) -> ProduceGate | None:
    return build_produce_gate(settings)


def build_pipeline(
    settings: Settings, produce_gate: ProduceGate | None = None
) -> FreshLifePipeline:
    return FreshLifePipeline(
        assessment_policy(settings),
        Classifier(settings),
        build_planner(settings),
        storage_for,
        OpenCVProcessor(settings),
        produce_gate,
    )


def build_inspector(settings: Settings, produce_gate: ProduceGate | None = None) -> ImageInspector:
    # Inspections stay local and fast: they preview rule-based preprocessing and never
    # call a cloud planner, matching the behaviour clients already rely on.
    return InspectionService(
        OpenCVProcessor(settings),
        RulePlanner(settings),
        OpenCVInspectionRenderer(),
        settings.feature_mode,
        produce_gate,
    )
