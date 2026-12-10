"""Small interfaces owned by the use case, implemented by adapters."""

from collections.abc import Callable
from typing import Protocol

import numpy as np

from freshlife.domain.models import (
    AnalysisPlan,
    ImageQuality,
    Inspection,
    Prediction,
    ProduceCheck,
    StorageGuidance,
)


class Predictor(Protocol):
    @property
    def ready(self) -> bool: ...

    def predict(self, image: np.ndarray) -> Prediction | None: ...


class ProduceGate(Protocol):
    def check(self, image: np.ndarray) -> ProduceCheck: ...


class Planner(Protocol):
    def invoke(self, quality: ImageQuality) -> AnalysisPlan: ...


StorageProvider = Callable[[str], StorageGuidance]


class ImageProcessor(Protocol):
    def decode(self, content: bytes) -> np.ndarray: ...
    def quality(self, image: np.ndarray) -> ImageQuality: ...
    def prepare(self, image: np.ndarray, plan: AnalysisPlan) -> np.ndarray: ...
    def indicators(self, image: np.ndarray) -> dict[str, float]: ...
    def mirror(self, image: np.ndarray) -> np.ndarray: ...


class ImageInspector(Protocol):
    def inspect(self, content: bytes) -> Inspection: ...
