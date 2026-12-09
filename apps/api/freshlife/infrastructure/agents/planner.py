import logging

from langchain_core.runnables import RunnableLambda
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


def build_planner(settings: Settings):
    tool = StructuredTool.from_function(
        func=lambda quality: rule_plan(ImageQuality.model_validate(quality), settings),
        name="select_preprocessing",
        description="Select safe preprocessing using measured image quality.",
    )
    rules = RunnableLambda(lambda quality: tool.invoke({"quality": quality.model_dump()}))
    if settings.planner_provider == "rules":
        return rules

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
        return RunnableLambda(fallback)
    cloud = (
        RunnableLambda(lambda quality: {"quality": quality.model_dump_json()})
        | PLANNER_PROMPT
        | model.with_structured_output(AnalysisPlan, method="function_calling")
        | RunnableLambda(
            lambda plan: plan.model_copy(update={"provider": settings.planner_provider})
        )
    )
    return (
        cloud.with_fallbacks([RunnableLambda(fallback)])
        if settings.planner_fallback_enabled
        else cloud
    )
