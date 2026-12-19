"""Item- and freshness-specific storage advice, grounded in the knowledge base.

Every fact comes from the StorageKnowledge port. An optional AdviceWriter may reword
the summary, but a rewording that introduces a number the facts do not contain, or
that fails, is discarded in favour of the template wording.
"""

import logging
import re

from freshlife.domain.models import KnowledgeEntry, Prediction, ShelfLife, StorageGuidance
from freshlife.domain.ports import AdviceWriter, StorageKnowledge

logger = logging.getLogger(__name__)

MAX_ADVICE_CHARS = 600
NUMBER = re.compile(r"\d+(?:\.\d+)?")


def _temperature(entry: KnowledgeEntry) -> str | None:
    value = entry.facts.ideal_temperature
    if value is None:
        return None
    span = f"{value.min_c:g}" if value.min_c == value.max_c else f"{value.min_c:g}-{value.max_c:g}"
    text = f"{span} °C"
    if value.humidity:
        text += f", {value.humidity}"
    return f"{text}. {value.note}" if value.note else text


def _windows(shelf_life: list[ShelfLife]) -> str:
    return "; ".join(f"{item.place}: {item.duration}" for item in shelf_life)


def _template(guidance: StorageGuidance) -> str:
    if guidance.action == "discard":
        return " ".join(filter(None, [guidance.freshness_guidance, *guidance.safety[:1]]))
    parts = [guidance.location] if guidance.action == "store" else [guidance.freshness_guidance]
    if guidance.shelf_life:
        parts.append(_windows(guidance.shelf_life).capitalize() + ".")
    return " ".join(filter(None, parts))


def grounded(text: str, guidance: StorageGuidance) -> bool:
    """True when the text is short and every number in it appears in the facts."""
    if not text.strip() or len(text) > MAX_ADVICE_CHARS:
        return False
    facts = guidance.model_dump_json(exclude={"advice", "phrased_by", "knowledge_version"})
    return set(NUMBER.findall(text)) <= set(NUMBER.findall(facts))


class AdviceService:
    def __init__(self, knowledge: StorageKnowledge, writer: AdviceWriter | None = None):
        self.knowledge = knowledge
        self.writer = writer

    def advise(self, prediction: Prediction) -> StorageGuidance | None:
        entry = self.knowledge.lookup(prediction.produce)
        if entry is None:
            logger.warning("knowledge_missing produce=%s", prediction.produce)
            return None
        facts = entry.facts
        rule = entry.freshness[prediction.freshness]
        discard = rule.action == "discard"
        shelf_life = [] if discard else facts.shelf_life
        if facts.foodkeeper:
            primary = "foodkeeper"
        else:
            primary = facts.shelf_life[0].source
        used = {primary, *(item.source for item in shelf_life)}
        if discard:
            used.add(entry.rotten_safety_source)
        else:
            used.update(
                note.source
                for note in (facts.ideal_temperature, facts.ethylene, facts.keep_apart)
                if note is not None
            )
        citation = entry.citations[primary]
        source = citation.title
        if facts.foodkeeper:
            source = f'{citation.title}, entry "{facts.foodkeeper.name}"'
        guidance = StorageGuidance(
            advice="",
            source=source,
            source_url=citation.url,
            produce=facts.produce,
            freshness=prediction.freshness,
            action=rule.action,
            freshness_guidance=rule.guidance,
            location=None if discard else facts.storage_location,
            shelf_life=shelf_life,
            ideal_temperature=None if discard else _temperature(entry),
            ethylene=None if discard or not facts.ethylene else facts.ethylene.note,
            keep_apart=None if discard or not facts.keep_apart else facts.keep_apart.note,
            safety=entry.rotten_safety if discard else [],
            citations=[entry.citations[key] for key in entry.citations if key in used],
            knowledge_version=entry.version,
        )
        guidance.advice = _template(guidance)
        if self.writer is None:
            return guidance
        try:
            phrased = self.writer.phrase(guidance).strip()
        except Exception:  # noqa: BLE001 - any provider failure keeps the template wording
            logger.warning("advice_writer_failed writer=%s", self.writer.name)
            return guidance
        if not grounded(phrased, guidance):
            logger.warning("advice_writer_ungrounded writer=%s", self.writer.name)
            return guidance
        return guidance.model_copy(update={"advice": phrased, "phrased_by": self.writer.name})
