"""AdviceWriter adapter: an LLM rewords knowledge-base facts, through a LangChain chain."""

from langchain_core.runnables import Runnable, RunnableLambda
from pydantic import BaseModel, Field

from freshlife.core.config import Settings
from freshlife.domain.models import StorageGuidance
from freshlife.infrastructure.agents.planner import build_chat_model
from freshlife.infrastructure.agents.prompts import ADVICE_PROMPT

FACT_FIELDS = {
    "produce",
    "freshness",
    "action",
    "freshness_guidance",
    "location",
    "shelf_life",
    "ideal_temperature",
    "keep_apart",
    "safety",
}


class PhrasedAdvice(BaseModel):
    advice: str = Field(description="One or two sentences using only the given facts.")


class LLMAdviceWriter:
    def __init__(self, name: str, runnable: Runnable[StorageGuidance, str]):
        self._name = name
        self.runnable = runnable

    @property
    def name(self) -> str:
        return self._name

    def phrase(self, guidance: StorageGuidance) -> str:
        return self.runnable.invoke(guidance)


def build_advice_writer(settings: Settings) -> LLMAdviceWriter | None:
    """None keeps the template wording: chosen in .env, or no usable provider."""
    if settings.advice_writer == "template" or settings.planner_provider == "rules":
        return None
    try:
        model = build_chat_model(settings)
    except (ImportError, ValueError):
        return None

    def facts(guidance: StorageGuidance) -> dict[str, str]:
        return {"facts": guidance.model_dump_json(include=FACT_FIELDS)}

    chain = (
        RunnableLambda(facts)
        | ADVICE_PROMPT
        | model.with_structured_output(PhrasedAdvice, method="function_calling")
        | RunnableLambda(lambda result: result.advice)
    )
    return LLMAdviceWriter(settings.planner_provider, chain)
