"""Small interfaces owned by the use case, implemented by adapters."""

from collections.abc import Sequence
from typing import Protocol

import numpy as np

from freshlife.domain.models import (
    AnalysisPlan,
    CourseLab,
    ImageQuality,
    Inspection,
    InspectionVisuals,
    KnowledgeEntry,
    Prediction,
    ProduceCheck,
    SpoilageMap,
    StorageGuidance,
)


class Predictor(Protocol):
    @property
    def ready(self) -> bool: ...

    def predict(self, image: np.ndarray) -> Prediction | None: ...


class ProduceGate(Protocol):
    def check(self, image: np.ndarray) -> ProduceCheck: ...


class Planner(Protocol):
    def invoke(
        self, quality: ImageQuality, /, tried: Sequence[AnalysisPlan] = ()
    ) -> AnalysisPlan: ...


class StorageKnowledge(Protocol):
    """Versioned, cited storage facts for each produce class."""

    def lookup(self, produce: str) -> KnowledgeEntry | None: ...


class AdviceWriter(Protocol):
    """Rewords knowledge-base facts into readable advice; must not add facts."""

    @property
    def name(self) -> str: ...

    def phrase(self, guidance: StorageGuidance) -> str: ...


class ImageProcessor(Protocol):
    def decode(self, content: bytes) -> np.ndarray: ...
    def quality(self, image: np.ndarray) -> ImageQuality: ...
    def prepare(self, image: np.ndarray, plan: AnalysisPlan) -> np.ndarray: ...
    def indicators(self, image: np.ndarray) -> dict[str, float]: ...
    def mirror(self, image: np.ndarray) -> np.ndarray: ...


class ImageInspector(Protocol):
    def inspect(self, content: bytes) -> Inspection: ...


class InspectionRenderer(Protocol):
    def render(self, image: np.ndarray) -> InspectionVisuals: ...


class CourseLabRunner(Protocol):
    def run(self, content: bytes, second: bytes | None = None) -> CourseLab: ...


class SpoilageScorer(Protocol):
    """Scores images by the classifier's probability that the produce is not Fresh."""

    @property
    def ready(self) -> bool: ...

    def spoilage_scores(self, images: list[np.ndarray]) -> np.ndarray: ...


class SpoilageExplainer(Protocol):
    def explain(
        self, original: np.ndarray, processed: np.ndarray, prediction: Prediction
    ) -> SpoilageMap | None: ...
