"""Composition root: the only place that selects concrete inference adapters."""

from functools import partial

from freshlife.application.pipeline import FreshLifePipeline
from freshlife.core.config import Settings
from freshlife.domain.ports import ImageInspector, ProduceGate
from freshlife.infrastructure.agents.planner import build_planner
from freshlife.infrastructure.knowledge.storage import storage_for
from freshlife.infrastructure.ml.classifier import Classifier
from freshlife.infrastructure.vision.course_lab import run_lab
from freshlife.infrastructure.vision.inspector import OpenCVInspector
from freshlife.infrastructure.vision.processor import OpenCVProcessor
from freshlife.infrastructure.vision.produce_gate import build_produce_gate


def build_course_lab(settings: Settings):
    return partial(run_lab, settings=settings)


def build_gate(settings: Settings) -> ProduceGate | None:
    return build_produce_gate(settings)


def build_pipeline(
    settings: Settings, produce_gate: ProduceGate | None = None
) -> FreshLifePipeline:
    return FreshLifePipeline(
        settings,
        Classifier(settings),
        build_planner(settings),
        storage_for,
        OpenCVProcessor(settings),
        produce_gate,
    )


def build_inspector(settings: Settings, produce_gate: ProduceGate | None = None) -> ImageInspector:
    return OpenCVInspector(settings, produce_gate)
