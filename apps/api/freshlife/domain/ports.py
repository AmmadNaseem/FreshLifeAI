"""Small interfaces owned by the use case, implemented by adapters."""

from collections.abc import Sequence
from typing import Protocol

import numpy as np

from freshlife.domain.models import (
    AnalysisPlan,
    CourseLab,
    EstimateCandidate,
    GeneralKnowledge,
    ImageQuality,
    Inspection,
    InspectionVisuals,
    KnowledgeEntry,
    Prediction,
    ProduceCheck,
    RetrievedPassage,
    SpoilageMap,
    StorageGuidance,
    SupportScore,
    VisionReport,
)


class Predictor(Protocol):
    @property
    def ready(self) -> bool: ...

    def predict(self, image: np.ndarray) -> Prediction | None: ...


class ProduceGate(Protocol):
    def check(self, image: np.ndarray) -> ProduceCheck: ...


class SupportedProduceScorer(Protocol):
    """Zero-shot score: one of the trained produce kinds, or other produce?"""

    def supported_score(self, image: np.ndarray) -> SupportScore | None: ...


class OutOfDistributionScorer(Protocol):
    """Distance of the image's features from the training data (larger is stranger)."""

    def distance(self, image: np.ndarray) -> float | None: ...


class ProduceNamer(Protocol):
    """Ranks produce names and freshness over an open vocabulary."""

    def rank(self, image: np.ndarray) -> list[EstimateCandidate]: ...

    def canonical(self, name: str) -> str | None: ...

    def aliases(self, name: str) -> list[str]: ...

    def trained_class(self, name: str) -> str | None: ...


class VisionDescriber(Protocol):
    """A vision language model that names the item and judges its freshness."""

    @property
    def name(self) -> str: ...

    def describe(self, image: np.ndarray) -> VisionReport | None: ...


class StorageRetriever(Protocol):
    """Retrieves cited storage passages for any produce name (RAG)."""

    @property
    def ready(self) -> bool: ...

    def retrieve(self, name: str) -> list[RetrievedPassage]: ...


class Planner(Protocol):
    def invoke(
        self, quality: ImageQuality, /, tried: Sequence[AnalysisPlan] = ()
    ) -> AnalysisPlan: ...


class StorageKnowledge(Protocol):
    """Versioned, cited storage facts for each produce class."""

    def lookup(self, produce: str) -> KnowledgeEntry | None: ...

    def general(self) -> GeneralKnowledge: ...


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

    def explain_colour(self, original: np.ndarray) -> SpoilageMap | None:
        """Colour and texture outlines only, for items the classifier was not trained on."""
        ...
