"""Produce vocabulary: names, synonyms and the trained class each name belongs to."""

import json
import re
from pathlib import Path

from pydantic import BaseModel

from freshlife.domain.models import Freshness

WORD = re.compile(r"[a-z]+")


class VocabularyItem(BaseModel):
    name: str
    synonyms: list[str]
    supported: str | None
    kind: str


class _VocabularyFile(BaseModel):
    version: str
    description: str
    freshness_prompts: dict[Freshness, list[str]]
    items: list[VocabularyItem]


def normalise(text: str) -> str:
    words = WORD.findall(text.lower())
    return " ".join(
        word[:-1] if len(word) > 3 and word.endswith("s") and not word.endswith("ss") else word
        for word in words
    )


class ProduceVocabulary:
    def __init__(self, path: Path):
        data = _VocabularyFile.model_validate(json.loads(path.read_text(encoding="utf-8")))
        self.version = data.version
        self.items = data.items
        self.freshness_prompts = data.freshness_prompts
        self._names: dict[str, VocabularyItem] = {}
        for item in data.items:
            for alias in (item.name, *item.synonyms):
                key = normalise(alias)
                if self._names.get(key, item) is not item:
                    raise ValueError(f"Vocabulary {path} gives '{alias}' to two items.")
                self._names[key] = item

    def lookup(self, name: str) -> VocabularyItem | None:
        """Exact name or synonym first, then the longest vocabulary name inside the text
        ("Granny Smith apple" is an apple, "red bell pepper" a bell pepper)."""
        key = normalise(name)
        if key in self._names:
            return self._names[key]
        padded = f" {key} "
        inside = [alias for alias in self._names if f" {alias} " in padded]
        return self._names[max(inside, key=len)] if inside else None

    def canonical(self, name: str) -> str | None:
        item = self.lookup(name)
        return item.name if item else None

    def aliases(self, name: str) -> list[str]:
        item = self.lookup(name)
        return [item.name, *item.synonyms] if item else []

    def trained_class(self, name: str) -> str | None:
        item = self.lookup(name)
        return item.supported if item else None
