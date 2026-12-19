import os

import pytest
from dotenv import dotenv_values

from freshlife.core.config import ROOT

# Settings have no built-in defaults. Tests read the documented values from
# .env.example (process variables win over the private .env file), so they do not
# depend on a developer's local .env. Empty placeholders such as API keys stay unset.
for _key, _value in dotenv_values(ROOT / ".env.example").items():
    if _value:
        os.environ.setdefault(_key, _value)


@pytest.fixture(autouse=True)
def produce_gate_off(monkeypatch):
    """Unit tests use synthetic images and must not download CLIP."""
    monkeypatch.setenv("FRESHLIFE_PRODUCE_GATE", "off")


@pytest.fixture(autouse=True)
def open_set_off(monkeypatch):
    """Unit tests build the open-set branch from fakes, never from CLIP or a cloud model."""
    monkeypatch.setenv("FRESHLIFE_OPEN_SET_ENABLED", "false")
    monkeypatch.setenv("FRESHLIFE_VISION_PROVIDER", "off")
