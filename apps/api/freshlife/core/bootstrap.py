"""Composition root: the only place that selects concrete adapters and reads Settings."""

from freshlife.application.advice import AdviceService
from freshlife.application.identify import EstimatePolicy
from freshlife.application.inspection import InspectionService
from freshlife.application.open_set import OpenSetPolicy
from freshlife.application.pipeline import FreshLifePipeline, OpenSetTools
from freshlife.application.policy import AssessmentPolicy
from freshlife.application.retrieval_advice import RetrievedAdviceService
from freshlife.core.config import Settings
from freshlife.domain.ports import (
    CourseLabRunner,
    ImageInspector,
    ProduceGate,
    SpoilageExplainer,
)
from freshlife.infrastructure.agents.advice_writer import build_advice_writer
from freshlife.infrastructure.agents.planner import RulePlanner, build_planner
from freshlife.infrastructure.agents.vision import build_vision_describer
from freshlife.infrastructure.knowledge.rag import build_retriever
from freshlife.infrastructure.knowledge.storage import JsonStorageKnowledge
from freshlife.infrastructure.ml.classifier import Classifier
from freshlife.infrastructure.vision.course_lab import OpenCVCourseLab
from freshlife.infrastructure.vision.inspector import OpenCVInspectionRenderer
from freshlife.infrastructure.vision.open_set import MahalanobisScorer
from freshlife.infrastructure.vision.processor import OpenCVProcessor
from freshlife.infrastructure.vision.produce_gate import ClipProduceGate, build_produce_gate
from freshlife.infrastructure.vision.spoilage import OcclusionSpoilageExplainer


def assessment_policy(settings: Settings) -> AssessmentPolicy:
    return AssessmentPolicy(
        model_mode=settings.feature_mode,
        confidence_threshold=settings.confidence_threshold,
        margin_threshold=settings.margin_threshold,
        max_attempts=settings.agent_max_attempts,
        sharpen_methods=tuple(settings.sharpen_methods),
        retry_scope=settings.agent_retry_scope,
        fresh_max_discoloured_percent=settings.fresh_max_discoloured_percent,
        verify_flip=settings.verify_flip,
    )


def build_course_lab(settings: Settings) -> CourseLabRunner:
    return OpenCVCourseLab(settings)


def build_gate(settings: Settings) -> ProduceGate | None:
    return build_produce_gate(settings)


def build_explainer(settings: Settings, classifier: Classifier) -> SpoilageExplainer | None:
    """Spoilage map over the pipeline's own classifier, so the model loads once."""
    if not settings.spoilage_map_enabled:
        return None
    return OcclusionSpoilageExplainer(settings, classifier)


def build_advisor(settings: Settings) -> AdviceService:
    return AdviceService(
        JsonStorageKnowledge(settings.knowledge_path), build_advice_writer(settings)
    )


def build_open_set(settings: Settings, produce_gate: ProduceGate | None) -> OpenSetTools | None:
    """The CLIP gate also scores trained-vs-other produce and names unknown items; the
    DINO check uses the classifier's backbone, so it needs dino or hybrid features."""
    if not settings.open_set_enabled:
        return None
    clip = produce_gate if isinstance(produce_gate, ClipProduceGate) else None
    ood = MahalanobisScorer(settings) if settings.feature_mode != "classical" else None
    return OpenSetTools(
        policy=OpenSetPolicy(
            rule=settings.open_set_rule,
            clip_threshold=settings.open_set_clip_threshold,
            ood_threshold=settings.open_set_ood_threshold,
        ),
        estimate_policy=EstimatePolicy(
            top_k=settings.estimate_top_k,
            vision_min_confidence=settings.estimate_vision_min_confidence,
            clip_min_probability=settings.estimate_clip_min_probability,
        ),
        advisor=RetrievedAdviceService(
            build_retriever(settings),
            JsonStorageKnowledge(settings.knowledge_path),
            build_advice_writer(settings),
        ),
        supported=clip,
        ood=ood,
        namer=clip,
        describer=build_vision_describer(settings),
    )


def build_pipeline(
    settings: Settings, produce_gate: ProduceGate | None = None
) -> FreshLifePipeline:
    classifier = Classifier(settings)
    return FreshLifePipeline(
        assessment_policy(settings),
        classifier,
        build_planner(settings),
        build_advisor(settings),
        OpenCVProcessor(settings),
        produce_gate,
        build_explainer(settings, classifier),
        build_open_set(settings, produce_gate),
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
