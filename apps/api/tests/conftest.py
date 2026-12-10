import pytest


@pytest.fixture(autouse=True)
def produce_gate_off(monkeypatch):
    """Unit tests use synthetic images and must not download CLIP."""
    monkeypatch.setenv("FRESHLIFE_PRODUCE_GATE", "off")
