"""VisionDescriber adapter: a vision language model names the item and judges its
freshness, through a LangChain chain with structured output."""

import base64
import logging

import cv2
import numpy as np
from langchain_core.runnables import Runnable, RunnableLambda

from freshlife.core.config import Settings
from freshlife.domain.models import VisionReport
from freshlife.infrastructure.agents.planner import build_chat_model
from freshlife.infrastructure.agents.prompts import VISION_PROMPT

logger = logging.getLogger(__name__)


def image_url(image: np.ndarray, size: int, quality: int) -> str:
    height, width = image.shape[:2]
    scale = min(1.0, size / max(height, width))
    if scale < 1:
        image = cv2.resize(
            image, (round(width * scale), round(height * scale)), interpolation=cv2.INTER_AREA
        )
    ok, encoded = cv2.imencode(".jpg", image, [cv2.IMWRITE_JPEG_QUALITY, quality])
    if not ok:
        raise ValueError("Could not encode the photo for the vision model.")
    return "data:image/jpeg;base64," + base64.b64encode(encoded.tobytes()).decode("ascii")


class LLMVisionDescriber:
    def __init__(self, name: str, runnable: Runnable[np.ndarray, VisionReport]):
        self._name = name
        self.runnable = runnable

    @property
    def name(self) -> str:
        return self._name

    def describe(self, image: np.ndarray) -> VisionReport | None:
        return self.runnable.invoke(image)


def build_vision_describer(settings: Settings) -> LLMVisionDescriber | None:
    """None when switched off or the provider has no key or package installed."""
    if settings.vision_provider == "off":
        return None
    try:
        model = build_chat_model(settings, settings.vision_provider, settings.vision_model)
    except (ImportError, ValueError) as error:
        logger.warning("vision_describer_unavailable reason=%s", error)
        return None

    def prompt_input(image: np.ndarray) -> dict[str, str]:
        return {
            "image_url": image_url(image, settings.vision_image_size, settings.vision_jpeg_quality)
        }

    chain = (
        RunnableLambda(prompt_input)
        | VISION_PROMPT
        | model.with_structured_output(VisionReport, method="function_calling")
    )
    return LLMVisionDescriber(f"{settings.vision_provider}:{settings.vision_model}", chain)
