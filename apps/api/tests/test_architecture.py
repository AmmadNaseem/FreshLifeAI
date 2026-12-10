import ast
from pathlib import Path

import numpy as np
import pytest
from fastapi.testclient import TestClient
from test_pipeline import image_bytes

from freshlife.api.app import create_app
from freshlife.application.inspection import InspectionService
from freshlife.core.bootstrap import build_inspector
from freshlife.core.config import load_settings
from freshlife.domain.models import AnalysisPlan, ImageQuality
from freshlife.infrastructure.vision.inspector import OpenCVInspectionRenderer
from freshlife.infrastructure.vision.processor import OpenCVProcessor

ROOT = Path(__file__).parents[1] / "freshlife"

# Each layer may import only the freshlife packages listed for it.
ALLOWED_IMPORTS = {
    "domain": ("freshlife.domain",),
    "application": ("freshlife.domain", "freshlife.application"),
    "infrastructure": ("freshlife.domain", "freshlife.infrastructure", "freshlife.core.config"),
    "api": ("freshlife.domain", "freshlife.application", "freshlife.api", "freshlife.core"),
}


def modules_imported(source: Path) -> list[str]:
    names = []
    for node in ast.walk(ast.parse(source.read_text(encoding="utf-8"))):
        if isinstance(node, ast.ImportFrom) and node.module:
            names.append(node.module)
        elif isinstance(node, ast.Import):
            names.extend(alias.name for alias in node.names)
    return [name for name in names if name.split(".")[0] == "freshlife"]


def layer_sources(layer: str) -> list[Path]:
    return sorted((ROOT / layer).rglob("*.py"))


@pytest.mark.parametrize("layer", sorted(ALLOWED_IMPORTS))
def test_layer_imports_only_allowed_packages(layer):
    allowed = ALLOWED_IMPORTS[layer]
    violations = [
        f"{source.relative_to(ROOT)} imports {name}"
        for source in layer_sources(layer)
        for name in modules_imported(source)
        if not any(name == prefix or name.startswith(prefix + ".") for prefix in allowed)
    ]
    assert violations == []


def test_domain_has_no_framework_imports():
    for source in layer_sources("domain"):
        tree = ast.parse(source.read_text(encoding="utf-8"))
        roots = {
            name.split(".")[0]
            for node in ast.walk(tree)
            for name in (
                [node.module]
                if isinstance(node, ast.ImportFrom) and node.module
                else [alias.name for alias in node.names]
                if isinstance(node, ast.Import)
                else []
            )
        }
        assert not roots & {"langgraph", "langchain_core", "fastapi", "cv2"}, source


def test_pipeline_is_an_explicit_langgraph_graph(tmp_path):
    from freshlife.core.bootstrap import build_pipeline

    pipeline = build_pipeline(load_settings(model_path=tmp_path / "missing.joblib"))
    graph = pipeline.graph.get_graph()
    assert {
        "inspect",
        "produce_gate",
        "quality",
        "plan",
        "preprocess",
        "classify",
        "verify",
        "select",
        "explain",
        "advise",
        "open_set",
        "identify",
        "advise_estimate",
        "finalize",
    } <= set(graph.nodes)
    edges = {(edge.source, edge.target) for edge in graph.edges}
    assert ("verify", "plan") in edges and ("produce_gate", "__end__") in edges


def test_core_layers_never_read_global_settings():
    for layer in ("domain", "application", "infrastructure"):
        for source in layer_sources(layer):
            assert "get_settings" not in source.read_text(encoding="utf-8"), source


def test_only_providers_touch_application_state():
    owners = {ROOT / "api/app.py", ROOT / "api/dependencies.py"}
    for source in layer_sources("api"):
        if source not in owners:
            assert "app.state" not in source.read_text(encoding="utf-8"), source


def test_inspection_returns_real_previews():
    result = build_inspector(load_settings()).inspect(image_bytes())
    assert result.quality.acceptable
    assert result.plan.provider == "rules"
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


def test_inspection_plans_through_the_planner_port():
    seen: list[ImageQuality] = []

    class RecordingPlanner:
        def invoke(self, quality: ImageQuality, /, tried=()) -> AnalysisPlan:
            seen.append(quality)
            return AnalysisPlan(reason="test plan", provider="test")

    settings = load_settings()
    service = InspectionService(
        OpenCVProcessor(settings), RecordingPlanner(), OpenCVInspectionRenderer(), "classical"
    )
    result = service.inspect(image_bytes())
    assert seen == [result.quality]
    assert result.plan.provider == "test"


def test_inspection_route_and_upload_limit(tmp_path):
    app = create_app(
        load_settings(model_path=tmp_path / "missing.joblib", max_upload_bytes=100_000)
    )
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


def test_health_reports_model_readiness_through_the_pipeline(tmp_path):
    app = create_app(load_settings(model_path=tmp_path / "missing.joblib"))
    with TestClient(app) as client:
        body = client.get("/api/v1/health").json()
    assert body["status"] == "ok"
    assert body["model_ready"] is False
    assert {"feature_mode", "app_name", "planner_provider", "planner_configured"} <= body.keys()
