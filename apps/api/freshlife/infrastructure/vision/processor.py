import cv2
import numpy as np

from freshlife.core.config import Settings
from freshlife.domain.models import AnalysisPlan, ImageQuality
from freshlife.infrastructure.vision.processing import (
    assess_quality,
    decode_image,
    preprocess,
    visual_indicators,
)


class OpenCVProcessor:
    def __init__(self, settings: Settings):
        self.settings = settings

    def decode(self, content: bytes) -> np.ndarray:
        return decode_image(content, self.settings)

    def quality(self, image: np.ndarray) -> ImageQuality:
        return assess_quality(image, self.settings)

    def prepare(self, image: np.ndarray, plan: AnalysisPlan) -> np.ndarray:
        return preprocess(image, plan, self.settings)

    def indicators(self, image: np.ndarray) -> dict[str, float]:
        return visual_indicators(image)

    def mirror(self, image: np.ndarray) -> np.ndarray:
        return cv2.flip(image, 1)
