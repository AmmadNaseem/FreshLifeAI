import logging

from langchain_core.runnables import Runnable, RunnableLambda
from langchain_core.tools import StructuredTool

from freshlife.core.config import Settings
from freshlife.domain.models import AnalysisPlan, ImageQuality
from freshlife.infrastructure.agents.prompts import PLANNER_PROMPT

logger = logging.getLogger(__name__)


def rule_plan(quality: ImageQuality, settings: Settings) -> AnalysisPlan:
    return AnalysisPlan(
        denoise=quality.noise > settings.noise_threshold,
        enhance_contrast=quality.brightness < settings.contrast_brightness_threshold,
        reason="Select bounded preprocessing from measured lighting and noise.",
    )


class RulePlanner:
    """Deterministic Planner adapter using measured quality thresholds only."""

    def __init__(self, settings: Settings):
        self.settings = settings

    def invoke(self, quality: ImageQuality, /) -> AnalysisPlan:
        return rule_plan(quality, self.settings)


class RunnablePlanner:
    """Planner adapter over a LangChain runnable chain."""

    def __init__(self, runnable: Runnable[ImageQuality, AnalysisPlan]):
        self.runnable = runnable

    def invoke(self, quality: ImageQuality, /) -> AnalysisPlan:
        return self.runnable.invoke(quality)


def build_chat_model(settings: Settings):
    provider = settings.planner_provider
    key = getattr(settings, f"{provider}_api_key")
    if not key or not key.get_secret_value().strip():
        raise ValueError(f"Set {provider.upper()}_API_KEY in the backend .env file.")
    options = {
        "api_key": key.get_secret_value(),
        "temperature": settings.llm_temperature,
        "timeout": settings.llm_timeout_seconds,
        "max_retries": settings.llm_max_retries,
    }
    if provider == "anthropic":
        from langchain_anthropic import ChatAnthropic

        return ChatAnthropic(model_name=settings.llm_model, **options)
    from langchain_openai import ChatOpenAI

    if provider in {"gemini", "groq"}:
        return ChatOpenAI(
            model=getattr(settings, f"{provider}_model"),
            base_url=getattr(settings, f"{provider}_base_url"),
            **options,
        )
    return ChatOpenAI(model=settings.llm_model, **options)


def build_planner(settings: Settings) -> RunnablePlanner:
    tool = StructuredTool.from_function(
        func=lambda quality: rule_plan(ImageQuality.model_validate(quality), settings),
        name="select_preprocessing",
        description="Select safe preprocessing using measured image quality.",
    )

    def rules(quality: ImageQuality) -> AnalysisPlan:
        return tool.invoke({"quality": quality.model_dump()})

    if settings.planner_provider == "rules":
        return RunnablePlanner(RunnableLambda(rules))

    def fallback(quality: ImageQuality) -> AnalysisPlan:
        logger.warning("planner_fallback provider=%s", settings.planner_provider)
        plan = rule_plan(quality, settings)
        return plan.model_copy(
            update={
                "provider": "rules_fallback",
                "reason": (
                    f"{settings.planner_provider} planner unavailable; "
                    "local rules selected preprocessing."
                ),
            }
        )

    try:
        model = build_chat_model(settings)
    except (ImportError, ValueError):
        if not settings.planner_fallback_enabled:
            raise
        return RunnablePlanner(RunnableLambda(fallback))

    def prompt_input(quality: ImageQuality) -> dict[str, str]:
        return {"quality": quality.model_dump_json()}

    def label_provider(plan: AnalysisPlan) -> AnalysisPlan:
        return plan.model_copy(update={"provider": settings.planner_provider})

    cloud = (
        RunnableLambda(prompt_input)
        | PLANNER_PROMPT
        | model.with_structured_output(AnalysisPlan, method="function_calling")
        | RunnableLambda(label_provider)
    )
    return RunnablePlanner(
        cloud.with_fallbacks([RunnableLambda(fallback)])
        if settings.planner_fallback_enabled
        else cloud
    )
