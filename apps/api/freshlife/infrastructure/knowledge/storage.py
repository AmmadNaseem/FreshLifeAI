"""StorageKnowledge adapter over the versioned JSON knowledge base."""

import json
from pathlib import Path

from pydantic import BaseModel

from freshlife.domain.models import Citation, FreshnessRule, KnowledgeEntry, ProduceFacts


class _Source(BaseModel):
    title: str
    url: str
    data_url: str | None = None


class _RottenSafety(BaseModel):
    source: str
    steps: list[str]


class _ItemFacts(ProduceFacts):
    produce: str = ""


class _KnowledgeFile(BaseModel):
    version: str
    sources: dict[str, _Source]
    freshness: dict[str, FreshnessRule]
    rotten_safety: _RottenSafety
    items: dict[str, _ItemFacts]


class JsonStorageKnowledge:
    """Loads and validates the knowledge base once; every source id must be defined."""

    def __init__(self, path: Path):
        data = _KnowledgeFile.model_validate(json.loads(path.read_text(encoding="utf-8")))
        used = {data.rotten_safety.source}
        for item in data.items.values():
            used.update(entry.source for entry in item.shelf_life)
            used.update(
                note.source
                for note in (item.ideal_temperature, item.ethylene, item.keep_apart)
                if note is not None
            )
            if item.foodkeeper is not None:
                used.add("foodkeeper")
        if missing := used - data.sources.keys():
            raise ValueError(f"Knowledge base {path} cites undefined sources: {sorted(missing)}")
        self.data = data
        self.version = data.version

    @property
    def produce(self) -> set[str]:
        return set(self.data.items)

    def lookup(self, produce: str) -> KnowledgeEntry | None:
        item = self.data.items.get(produce)
        if item is None:
            return None
        return KnowledgeEntry(
            version=self.data.version,
            facts=ProduceFacts.model_validate(item.model_dump() | {"produce": produce}),
            freshness=self.data.freshness,
            rotten_safety=self.data.rotten_safety.steps,
            rotten_safety_source=self.data.rotten_safety.source,
            citations={
                key: Citation(id=key, title=source.title, url=source.url)
                for key, source in self.data.sources.items()
            },
        )
