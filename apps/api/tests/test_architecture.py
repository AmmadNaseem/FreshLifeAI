import ast
from pathlib import Path

import numpy as np
from fastapi.testclient import TestClient
from test_pipeline import image_bytes

from freshlife.api.app import create_app
from freshlife.core.config import Settings
from freshlife.infrastructure.vision.inspector import OpenCVInspector


def test_inspection_returns_real_previews():
    result = OpenCVInspector(Settings()).inspect(image_bytes())
    assert result.quality.acceptable
    assert set(result.visualizations) == {
        "preprocessed",
        "hsv",
        "lab",
        "texture",
        "edges",
        "color_mask",
    }
    assert all(
        value.startswith("data:image/jpeg;base64,") for value in result.visualizations.values()
    )
    assert all(
        len(values) == 32 and np.isfinite(values).all() for values in result.histogram.values()
    )


def test_inspection_route_and_upload_limit(tmp_path):
    app = create_app(Settings(model_path=tmp_path / "missing.joblib", max_upload_bytes=100_000))
    with TestClient(app) as client:
        result = client.post(
            "/api/v1/inspections", files={"file": ("produce.png", image_bytes(), "image/png")}
        )
        assert result.status_code == 200
        assert len(result.json()["visualizations"]) == 6
        oversized = client.post(
            "/api/v1/inspections", files={"file": ("large.png", b"x" * 100_001, "image/png")}
        )
        assert oversized.status_code == 413


def test_application_does_not_import_implementations():
    root = Path(__file__).parents[1] / "freshlife"
    for layer in ("application", "domain"):
        for source in (root / layer).rglob("*.py"):
            imports = [
                node.module or ""
                for node in ast.walk(ast.parse(source.read_text()))
                if isinstance(node, ast.ImportFrom)
            ]
            assert not any(
                name.startswith(("freshlife.infrastructure", "freshlife.api")) for name in imports
            )
