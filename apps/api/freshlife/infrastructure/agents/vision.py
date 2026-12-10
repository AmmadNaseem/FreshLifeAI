"""VisionDescriber adapter: a vision language model names the item and judges its
freshness, through a LangChain chain with structured output. A second provider is
tried when the first fails (an overloaded endpoint answers HTTP 503)."""

import base64
import logging

import cv2
import numpy as np
from langchain_core.runnables import Runnable, RunnableLambda
from pydantic import BaseModel, Field

from freshlife.core.config import Settings
from freshlife.domain.models import Freshness, VisionReport
from freshlife.infrastructure.agents.planner import build_chat_model
from freshlife.infrastructure.agents.prompts import VISION_PROMPT

logger = logging.getLogger(__name__)


class VisionAnswer(BaseModel):
    """The structured output requested from the model."""

    is_produce: bool = Field(description="True when the photo shows a fruit or vegetable.")
    name: str = Field(description="Common English name of the produce.")
    freshness: Freshness
    confidence: float = Field(ge=0, le=1, description="Confidence that the name is right.")
    evidence: list[str] = Field(description="Short visible signs behind the freshness.")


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


def _chain(settings: Settings, provider: str, model_name: str) -> Runnable | None:
    try:
        model = build_chat_model(
            settings,
            provider,
            model_name,
            timeout=settings.vision_timeout_seconds,
            max_retries=settings.vision_max_retries,
            max_tokens=settings.vision_max_output_tokens,
        )
    except (ImportError, ValueError) as error:
        logger.warning("vision_model_unavailable provider=%s reason=%s", provider, error)
        return None
    label = f"{provider}:{model_name}"

    def prompt_input(image: np.ndarray) -> dict[str, str]:
        return {
            "image_url": image_url(image, settings.vision_image_size, settings.vision_jpeg_quality)
        }

    def report(answer: VisionAnswer | None) -> VisionReport:
        # A small local model sometimes returns no tool call: fail so the fallback runs.
        if answer is None:
            raise ValueError(f"{label} returned no structured answer")
        return VisionReport(**answer.model_dump(), model=label)

    return (
        RunnableLambda(prompt_input)
        | VISION_PROMPT
        | model.with_structured_output(VisionAnswer, method="function_calling")
        | RunnableLambda(report)
    ).with_config(run_name=label)


def build_vision_describer(settings: Settings) -> LLMVisionDescriber | None:
    """None when switched off or no provider has a key and package installed."""
    chains = []
    if settings.vision_provider != "off":
        chains.append(
            (
                settings.vision_provider,
                _chain(settings, settings.vision_provider, settings.vision_model),
            )
        )
    if settings.vision_fallback_provider != "off":
        chains.append(
            (
                settings.vision_fallback_provider,
                _chain(settings, settings.vision_fallback_provider, settings.vision_fallback_model),
            )
        )
    usable = [chain for _, chain in chains if chain is not None]
    if not usable:
        return None
    first, *rest = usable
    runnable = first.with_fallbacks(rest) if rest else first
    name = f"{settings.vision_provider}:{settings.vision_model}"
    return LLMVisionDescriber(name, runnable)
