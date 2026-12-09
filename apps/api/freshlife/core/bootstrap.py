"""Composition root: the only place that selects concrete inference adapters."""

from freshlife.application.pipeline import FreshLifePipeline
from freshlife.core.config import Settings
from freshlife.domain.ports import ImageInspector
from freshlife.infrastructure.agents.planner import build_planner
from freshlife.infrastructure.knowledge.storage import storage_for
from freshlife.infrastructure.ml.classifier import Classifier
from freshlife.infrastructure.vision.inspector import OpenCVInspector
from freshlife.infrastructure.vision.processor import OpenCVProcessor


def build_pipeline(settings: Settings) -> FreshLifePipeline:
    return FreshLifePipeline(
        settings,
        Classifier(settings),
        build_planner(settings),
        storage_for,
        OpenCVProcessor(settings),
    )


def build_inspector(settings: Settings) -> ImageInspector:
    return OpenCVInspector(settings)
