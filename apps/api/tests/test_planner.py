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
