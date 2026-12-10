import json
import runpy
from pathlib import Path

import pytest

from freshlife.core.config import ROOT, ConfigurationError, Settings, env_name, load_settings


def test_relative_artifact_paths_are_independent_of_working_directory(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    settings = load_settings(_env_file=None, model_path=Path("artifacts/test.joblib"))
    assert settings.model_path == ROOT / "artifacts/test.joblib"


def test_client_export_cannot_include_provider_credentials():
    module = runpy.run_path(str(ROOT / "scripts/export_client_config.py"))
    export = module["public_config"]
    export.__globals__["get_settings"] = lambda: load_settings(
        _env_file=None, groq_api_key="private-groq-value", gemini_api_key="private-gemini-value"
    )
    public = export()
    assert public["API_BASE_URL"].startswith("http")
    assert public["MAX_UPLOAD_BYTES"] > 0
    serialized = json.dumps(public)
    assert "private-" not in serialized
    assert not any("KEY" in name or "TOKEN" in name or "SECRET" in name for name in public)


def test_env_example_documents_every_setting():
    documented = {
        line.lstrip("# ").split("=", 1)[0]
        for line in (ROOT / ".env.example").read_text(encoding="utf-8").splitlines()
        if "=" in line
    }
    expected = {env_name(name) for name in Settings.model_fields}
    assert expected - documented == set()


def test_local_host_must_be_loopback():
    with pytest.raises(ConfigurationError, match="FRESHLIFE_LOCAL_HOST"):
        load_settings(_env_file=None, local_host="192.168.137.1")


def test_missing_settings_are_named(monkeypatch):
    monkeypatch.delenv("FRESHLIFE_HOTSPOT_HOST")
    monkeypatch.delenv("FRESHLIFE_CONFIDENCE_THRESHOLD")
    with pytest.raises(ConfigurationError) as error:
        load_settings(_env_file=None)
    assert "missing FRESHLIFE_CONFIDENCE_THRESHOLD, FRESHLIFE_HOTSPOT_HOST" in str(error.value)


def test_settings_have_no_built_in_defaults():
    optional = {name for name, field in Settings.model_fields.items() if not field.is_required()}
    assert {env_name(name) for name in optional} == {
        "GEMINI_API_KEY",
        "GROQ_API_KEY",
        "OLLAMA_API_KEY",
        "OPENAI_API_KEY",
        "ANTHROPIC_API_KEY",
        "HF_TOKEN",
    }


def test_web_export_carries_every_client_setting():
    module = runpy.run_path(str(ROOT / "scripts/export_client_config.py"))
    export = module["web_config"]
    export.__globals__["get_settings"] = lambda: load_settings(_env_file=None, web_history_limit=7)
    web = export()
    assert web["historyLimit"] == 7
    assert set(web) == {
        "apiBaseUrl",
        "maxUploadBytes",
        "historyLimit",
        "photoMaxWidth",
        "photoQuality",
    }


def test_client_config_endpoint_serves_current_mobile_settings(tmp_path):
    from fastapi.testclient import TestClient

    from freshlife.api.app import create_app

    settings = load_settings(
        model_path=tmp_path / "missing.joblib",
        planner_provider="rules",
        mobile_history_limit=12,
        mobile_scan_duration_ms=1500,
    )
    with TestClient(create_app(settings)) as client:
        body = client.get("/api/v1/client-config").json()
    assert body["history_limit"] == 12
    assert body["scan_duration_ms"] == 1500
    assert not any("key" in name or "token" in name for name in body)


def test_mobile_env_example_matches_the_export():
    module = runpy.run_path(str(ROOT / "scripts/export_client_config.py"))
    exported = set(module["public_config"]())
    documented = {
        line.split("=", 1)[0]
        for line in (ROOT / "apps/mobile/.env.example").read_text(encoding="utf-8").splitlines()
        if "=" in line and not line.startswith("#")
    }
    assert exported == documented
