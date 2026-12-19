import logging
from collections.abc import Sequence

from langchain_core.runnables import Runnable, RunnableLambda
from langchain_core.tools import StructuredTool

from freshlife.core.config import Settings
from freshlife.domain.models import AnalysisPlan, ImageQuality
from freshlife.domain.planning import next_untried, variant
from freshlife.infrastructure.agents.prompts import PLANNER_PROMPT

logger = logging.getLogger(__name__)


RETRY_REASON = (
    "The previous preprocessing gave an uncertain result; try the closest untried variant."
)
SHARPEN_RETRY_REASON = (
    "The image is blurred and the previous sharpening gave an uncertain result; "
    "try the next sharpening method."
)


def rule_plan(
    quality: ImageQuality, settings: Settings, tried: Sequence[AnalysisPlan] = ()
) -> AnalysisPlan:
    """Rules from the measurements: denoise when noisy, CLAHE when the scene is dim,
    the first configured sharpening when blurred, gamma when badly exposed. On a retry
    a blurred image moves to the next sharpening method before anything else changes."""
    methods = settings.sharpen_methods
    exposure = "brighten" if quality.underexposed else "darken" if quality.overexposed else "none"
    scene = quality.scene_brightness if quality.scene_brightness is not None else quality.brightness
    reasons = ["Select bounded preprocessing from measured lighting and noise."]
    if quality.blurred and methods:
        reasons.append("The produce is blurred, so sharpen it.")
    if exposure != "none":
        reasons.append(f"The produce is badly exposed, so {exposure} it.")
    plan = AnalysisPlan(
        denoise=quality.noise > settings.noise_threshold,
        enhance_contrast=scene < settings.contrast_brightness_threshold,
        sharpen=methods[0] if quality.blurred and methods else "none",
        exposure=exposure,
        reason=" ".join(reasons),
    )
    if not tried:
        return plan
    used = {variant(item) for item in tried}
    if quality.blurred:
        for method in methods:
            candidate = plan.model_copy(update={"sharpen": method, "reason": SHARPEN_RETRY_REASON})
            if variant(candidate) not in used:
                return candidate
    return next_untried(plan, tried, RETRY_REASON, methods) or plan


class PlanRequest(dict):
    """Input of the planner runnables: the measurements and the plans already tried."""

    @classmethod
    def of(cls, quality: ImageQuality, tried: Sequence[AnalysisPlan]) -> "PlanRequest":
        return cls(quality=quality, tried=list(tried))


class RulePlanner:
    """Deterministic Planner adapter using measured quality thresholds only."""

    def __init__(self, settings: Settings):
        self.settings = settings

    def invoke(self, quality: ImageQuality, /, tried: Sequence[AnalysisPlan] = ()) -> AnalysisPlan:
        return rule_plan(quality, self.settings, tried)


class RunnablePlanner:
    """Planner adapter over a LangChain runnable chain."""

    def __init__(self, runnable: Runnable[PlanRequest, AnalysisPlan]):
        self.runnable = runnable

    def invoke(self, quality: ImageQuality, /, tried: Sequence[AnalysisPlan] = ()) -> AnalysisPlan:
        return self.runnable.invoke(PlanRequest.of(quality, tried))


def build_chat_model(
    settings: Settings,
    provider: str | None = None,
    model: str | None = None,
    timeout: float | None = None,
    max_retries: int | None = None,
    max_tokens: int | None = None,
):
    """Chat model for a provider (the planner's by default) and model name (the
    provider's configured model by default); timeout and retries default to the
    FRESHLIFE_LLM_* settings; max_tokens is left to the provider when None."""
    provider = provider or settings.planner_provider
    key = getattr(settings, f"{provider}_api_key")
    if not key or not key.get_secret_value().strip():
        raise ValueError(f"Set {provider.upper()}_API_KEY in the backend .env file.")
    options = {
        "api_key": key.get_secret_value(),
        "temperature": settings.llm_temperature,
        "timeout": settings.llm_timeout_seconds if timeout is None else timeout,
        "max_retries": settings.llm_max_retries if max_retries is None else max_retries,
    }
    if max_tokens is not None:
        options["max_tokens"] = max_tokens
    if provider == "anthropic":
        from langchain_anthropic import ChatAnthropic

        return ChatAnthropic(model_name=model or settings.llm_model, **options)
    from langchain_openai import ChatOpenAI

    if provider in {"gemini", "groq", "ollama"}:
        return ChatOpenAI(
            model=model or getattr(settings, f"{provider}_model"),
            base_url=getattr(settings, f"{provider}_base_url"),
            **options,
        )
    return ChatOpenAI(model=model or settings.llm_model, **options)


def build_planner(settings: Settings) -> RunnablePlanner:
    tool = StructuredTool.from_function(
        func=lambda quality, tried: rule_plan(
            ImageQuality.model_validate(quality),
            settings,
            [AnalysisPlan.model_validate(plan) for plan in tried],
        ),
        name="select_preprocessing",
        description="Select safe preprocessing using measured image quality and tried plans.",
    )

    def rules(request: PlanRequest) -> AnalysisPlan:
        return tool.invoke(
            {
                "quality": request["quality"].model_dump(),
                "tried": [plan.model_dump() for plan in request["tried"]],
            }
        )

    if settings.planner_provider == "rules":
        return RunnablePlanner(RunnableLambda(rules))

    def fallback(request: PlanRequest) -> AnalysisPlan:
        logger.warning("planner_fallback provider=%s", settings.planner_provider)
        plan = rule_plan(request["quality"], settings, request["tried"])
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

    def prompt_input(request: PlanRequest) -> dict[str, str]:
        tried = [
            plan.model_dump(include={"denoise", "enhance_contrast", "sharpen", "exposure"})
            for plan in request["tried"]
        ]
        return {
            "quality": request["quality"].model_dump_json(),
            "tried": str(tried) if tried else "none",
            "sharpen_methods": ", ".join(settings.sharpen_methods) or "none (disabled)",
        }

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
