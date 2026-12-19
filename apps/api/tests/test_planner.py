import pytest
from langchain_core.runnables import RunnableLambda

from freshlife.core.config import load_settings
from freshlife.domain.models import ImageQuality
from freshlife.infrastructure.agents import planner


@pytest.fixture(autouse=True)
def no_external_credentials(monkeypatch):
    monkeypatch.delenv("GROQ_API_KEY", raising=False)
    monkeypatch.delenv("GEMINI_API_KEY", raising=False)


def quality():
    return ImageQuality(blur_score=100, brightness=70, noise=15, acceptable=True)


@pytest.mark.parametrize("provider", ["gemini", "groq"])
def test_missing_key_discloses_local_fallback(provider):
    config = load_settings(_env_file=None, planner_provider=provider)
    result = planner.build_planner(config).invoke(quality())
    assert result.provider == "rules_fallback"
    assert provider in result.reason
    assert result.denoise and result.enhance_contrast


def test_fallback_can_be_disabled():
    config = load_settings(_env_file=None, planner_provider="groq", planner_fallback_enabled=False)
    with pytest.raises(ValueError, match="GROQ_API_KEY"):
        planner.build_planner(config)


def test_cloud_failure_falls_back_without_exposing_exception(monkeypatch):
    class UnavailableModel:
        def with_structured_output(self, schema, **options):
            def fail(_value):
                raise RuntimeError("private provider error")

            return RunnableLambda(fail)

    monkeypatch.setattr(planner, "build_chat_model", lambda settings: UnavailableModel())
    result = planner.build_planner(load_settings(_env_file=None, planner_provider="gemini")).invoke(
        quality()
    )
    assert result.provider == "rules_fallback"
    assert "private" not in result.reason


def test_credentials_are_redacted_and_environment_overrides(monkeypatch):
    monkeypatch.setenv("FRESHLIFE_LLM_TIMEOUT_SECONDS", "7")
    config = load_settings(_env_file=None, groq_api_key="test-secret")
    assert config.llm_timeout_seconds == 7
    assert "test-secret" not in repr(config)


@pytest.mark.parametrize("provider", ["gemini", "groq"])
def test_provider_selects_its_configured_model_endpoint_and_key(monkeypatch, provider):
    import sys
    from types import SimpleNamespace

    monkeypatch.setitem(
        sys.modules, "langchain_openai", SimpleNamespace(ChatOpenAI=lambda **options: options)
    )
    config = load_settings(
        _env_file=None,
        planner_provider=provider,
        **{f"{provider}_api_key": "test-key", f"{provider}_model": "test-model"},
    )
    result = planner.build_chat_model(config)
    assert result["model"] == "test-model"
    assert result["api_key"] == "test-key"
    assert result["base_url"] == getattr(config, f"{provider}_base_url")
    assert result["timeout"] == config.llm_timeout_seconds
    assert result["max_retries"] == config.llm_max_retries


def test_planner_prompt_lists_tried_plans(monkeypatch):
    from freshlife.domain.models import AnalysisPlan

    prompts = []

    class RecordingModel:
        def with_structured_output(self, schema, **options):
            def answer(value):
                prompts.append(value.to_string())
                return AnalysisPlan(denoise=True, enhance_contrast=True, reason="retry")

            return RunnableLambda(answer)

    monkeypatch.setattr(planner, "build_chat_model", lambda settings: RecordingModel())
    built = planner.build_planner(load_settings(_env_file=None, planner_provider="groq"))
    tried = [AnalysisPlan(reason="first")]
    result = built.invoke(quality(), tried=tried)
    assert result.provider == "groq"
    assert "'denoise': False" in prompts[0] and "Already tried" in prompts[0]


def test_advice_writer_uses_the_structured_output_chain(monkeypatch):
    from freshlife.domain.models import StorageGuidance
    from freshlife.infrastructure.agents import advice_writer

    seen = []

    class FakeModel:
        def with_structured_output(self, schema, **options):
            def answer(value):
                seen.append(value.to_string())
                return schema(advice="Refrigerate it.")

            return RunnableLambda(answer)

    monkeypatch.setattr(advice_writer, "build_chat_model", lambda settings: FakeModel())
    writer = advice_writer.build_advice_writer(
        load_settings(_env_file=None, planner_provider="groq", advice_writer="llm")
    )
    guidance = StorageGuidance(advice="", source="s", source_url="u", location="Refrigerator.")
    assert writer.phrase(guidance) == "Refrigerate it."
    assert writer.name == "groq"
    assert "Refrigerator." in seen[0] and "source_url" not in seen[0]


@pytest.mark.parametrize(
    "values",
    [
        {"planner_provider": "groq", "advice_writer": "template"},
        {"planner_provider": "rules", "advice_writer": "llm"},
        {"planner_provider": "groq", "advice_writer": "llm"},  # no key in the environment
    ],
)
def test_advice_writer_falls_back_to_template(values):
    from freshlife.infrastructure.agents.advice_writer import build_advice_writer

    assert build_advice_writer(load_settings(_env_file=None, **values)) is None


def test_vision_overrides_reach_a_local_ollama_model(monkeypatch):
    import sys
    from types import SimpleNamespace

    monkeypatch.setitem(
        sys.modules, "langchain_openai", SimpleNamespace(ChatOpenAI=lambda **options: options)
    )
    config = load_settings(_env_file=None, ollama_api_key="unused")
    result = planner.build_chat_model(
        config, "ollama", "vision-model", timeout=7.5, max_retries=0, max_tokens=321
    )
    assert result["model"] == "vision-model"
    assert result["base_url"] == config.ollama_base_url
    assert (result["timeout"], result["max_retries"], result["max_tokens"]) == (7.5, 0, 321)
