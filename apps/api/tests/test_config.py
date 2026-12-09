import json
import runpy
from pathlib import Path

from freshlife.core.config import ROOT, Settings


def test_relative_artifact_paths_are_independent_of_working_directory(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    settings = Settings(_env_file=None, model_path=Path("artifacts/test.joblib"))
    assert settings.model_path == ROOT / "artifacts/test.joblib"


def test_client_export_cannot_include_provider_credentials():
    module = runpy.run_path(str(ROOT / "scripts/export_client_config.py"))
    export = module["public_config"]
    export.__globals__["get_settings"] = lambda: Settings(
        _env_file=None, groq_api_key="private-groq-value", gemini_api_key="private-gemini-value"
    )
    public = export()
    assert public["API_BASE_URL"].startswith("http")
    assert public["MAX_UPLOAD_BYTES"] > 0
    serialized = json.dumps(public)
    assert "private-" not in serialized
    assert not any("KEY" in name or "TOKEN" in name or "SECRET" in name for name in public)
