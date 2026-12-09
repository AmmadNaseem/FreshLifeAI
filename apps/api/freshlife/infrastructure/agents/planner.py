from langchain_core.runnables import RunnableLambda
from langchain_core.tools import StructuredTool

from freshlife.core.config import Settings
from freshlife.domain.models import AnalysisPlan, ImageQuality
from freshlife.infrastructure.agents.prompts import PLANNER_PROMPT


def rule_plan(quality: ImageQuality, settings: Settings) -> AnalysisPlan:
    return AnalysisPlan(
        denoise=quality.noise > settings.noise_threshold,
        enhance_contrast=quality.brightness < settings.contrast_brightness_threshold,
        reason="Select bounded preprocessing from measured lighting and noise.",
    )


def build_planner(settings: Settings):
    if settings.planner_provider == "rules":
        tool = StructuredTool.from_function(
            func=lambda quality: rule_plan(ImageQuality.model_validate(quality), settings),
            name="select_preprocessing",
            description="Select safe preprocessing using measured image quality.",
        )
        return RunnableLambda(lambda quality: tool.invoke({"quality": quality.model_dump()}))
    if settings.planner_provider == "openai":
        from langchain_openai import ChatOpenAI

        model = ChatOpenAI(model=settings.llm_model, temperature=0, timeout=30, max_retries=2)
    else:
        from langchain_anthropic import ChatAnthropic

        model = ChatAnthropic(
            model_name=settings.llm_model, temperature=0, timeout=30, max_retries=2
        )
    return (
        RunnableLambda(lambda quality: {"quality": quality.model_dump_json()})
        | PLANNER_PROMPT
        | model.with_structured_output(AnalysisPlan)
    )
