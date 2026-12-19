"""Storage advice for items outside the trained classes, grounded by retrieval (RAG).

Passages from the indexed USDA FoodKeeper data, FAO storage table and USDA FSIS mould
guidance are retrieved by the estimated name through the StorageRetriever port. Dense
similarity finds candidates; a passage is used only when its product name or keywords
also contain the item's name, so a near neighbour (lychee for rambutan) is never cited
as if it were the item. With nothing relevant, general guidance is given and labelled.
"""

import logging
import re

from freshlife.application.advice import grounded
from freshlife.domain.models import (
    Citation,
    Freshness,
    GeneralKnowledge,
    RetrievedPassage,
    ShelfLife,
    StorageGuidance,
)
from freshlife.domain.ports import AdviceWriter, StorageKnowledge, StorageRetriever

logger = logging.getLogger(__name__)

WORD = re.compile(r"[a-z]+")
GENERAL_NOTE = (
    "No storage record for this item was found in the indexed sources, so this is "
    "general produce guidance, not item-specific advice."
)


def singular(word: str) -> str:
    if word.endswith("ies") and len(word) > 4:
        return word[:-3] + "y"
    if word.endswith(("oes", "ches", "shes", "sses")):
        return word[:-2]
    if word.endswith("s") and not word.endswith("ss") and len(word) > 3:
        return word[:-1]
    return word


def tokens(text: str) -> set[str]:
    return {singular(word) for word in WORD.findall(text.lower())}


def mentions(passage: RetrievedPassage, name: str) -> bool:
    """True when every word of the name appears in the passage's product or keywords."""
    wanted = tokens(name)
    facts = passage.facts
    found = tokens(f"{facts.get('product', '')} {facts.get('keywords', '')}")
    return bool(wanted) and wanted <= found


def _best(
    passages: list[RetrievedPassage], source: str, names: list[str]
) -> RetrievedPassage | None:
    """The passage whose product name has the fewest extra words ("Apples" before
    "Apples, dried"), then the most similar. FoodKeeper passages must be fresh produce:
    the full data set also holds juices, pies and other prepared foods."""
    matches = [
        item
        for item in passages
        if item.source == source
        and (source != "foodkeeper" or str(item.facts.get("category", "")).startswith("Produce"))
    ]
    if not matches:
        return None

    def extra_words(item: RetrievedPassage) -> int:
        product = tokens(str(item.facts.get("product", "")))
        return min(len(product - tokens(name)) for name in names if mentions(item, name))

    return min(matches, key=lambda item: (extra_words(item), -item.score))


def _shelf_life(passage: RetrievedPassage | None) -> list[ShelfLife]:
    if passage is None:
        return []
    return [ShelfLife(**window, source=passage.source) for window in passage.facts["shelf_life"]]


def _temperature(passage: RetrievedPassage | None) -> str | None:
    if passage is None:
        return None
    facts = passage.facts
    return (
        f"{facts['temperature_c']} °C, {facts['relative_humidity_percent']}% RH "
        f"(commercial storage; storage life {facts['storage_life']})"
    )


class RetrievedAdviceService:
    def __init__(
        self,
        retriever: StorageRetriever | None,
        knowledge: StorageKnowledge,
        writer: AdviceWriter | None = None,
    ):
        self.retriever = retriever
        self.knowledge = knowledge
        self.writer = writer

    def relevant(self, names: list[str]) -> list[RetrievedPassage]:
        if self.retriever is None or not self.retriever.ready:
            return []
        found: dict[str, RetrievedPassage] = {}
        for name in dict.fromkeys(filter(None, names)):
            try:
                passages = self.retriever.retrieve(name)
            except Exception:
                logger.exception("storage_retrieval_failed name=%s", name)
                continue
            for passage in passages:
                if mentions(passage, name) and passage.id not in found:
                    found[passage.id] = passage
        return sorted(found.values(), key=lambda item: item.score, reverse=True)

    def advise(self, names: list[str], freshness: Freshness | None) -> StorageGuidance:
        """names: the estimated name first, then any alternative spelling to search."""
        general = self.knowledge.general()
        passages = self.relevant(names)
        record = _best(passages, "foodkeeper", names)
        table = _best(passages, "fao_storage", names)
        group = _best(passages, "fao_group", names)
        mould = _best(passages, "fsis_molds", names)
        rule = general.freshness[freshness] if freshness else None
        discard = rule is not None and rule.action == "discard"
        guidance = self._guidance(names[0], freshness, general, record, table, group, mould)
        if rule is not None:
            guidance.action = rule.action
            guidance.freshness_guidance = rule.guidance
        else:
            guidance.freshness_guidance = (
                "The freshness could not be judged, so check it yourself before storing it."
            )
        if discard:
            guidance.shelf_life, guidance.location = [], None
            guidance.ideal_temperature = guidance.ethylene = guidance.keep_apart = None
            guidance.safety = [
                *([mould.facts["handling"]] if mould else []),
                *general.rotten_safety,
            ]
        guidance.citations = self._citations(guidance, general, discard)
        guidance.advice = self._template(guidance)
        return self._phrase(guidance)

    @staticmethod
    def _guidance(name, freshness, general, record, table, group, mould) -> StorageGuidance:
        used = [item for item in (record, table, group, mould) if item is not None]
        primary = record or table or group
        if primary is None:
            citation = general.citations[general.general[0].source]
            return StorageGuidance(
                advice="",
                source=citation.title,
                source_url=citation.url,
                produce=name,
                freshness=freshness,
                location=GENERAL_NOTE,
                keep_apart=general.general[0].note,
                safety=[],
                knowledge_version=general.version,
                grounding="general",
                matched=[item.title for item in used],
            )
        citation = general.citations[primary.source]
        places = [window["place"] for window in record.facts["shelf_life"]] if record else []
        return StorageGuidance(
            advice="",
            source=f'{citation.title}, entry "{primary.facts["product"]}"',
            source_url=citation.url,
            produce=name,
            freshness=freshness,
            location=(
                "FoodKeeper lists storage in the " + ", ".join(places) + "." if places else None
            ),
            shelf_life=_shelf_life(record),
            ideal_temperature=_temperature(table),
            ethylene=(
                f"FAO compatibility group {group.facts['group']}: {group.facts['conditions']}"
                if group
                else None
            ),
            knowledge_version=general.version,
            grounding="retrieved",
            matched=[item.title for item in used],
        )

    @staticmethod
    def _citations(
        guidance: StorageGuidance, general: GeneralKnowledge, discard: bool
    ) -> list[Citation]:
        used = set()
        if guidance.grounding == "general":
            used.add(general.general[0].source)
        used.update(item.source for item in guidance.shelf_life)
        if guidance.ideal_temperature or guidance.ethylene:
            used.add("fao_storage")
        if discard:
            used.add(general.rotten_safety_source)
        return [citation for key, citation in general.citations.items() if key in used]

    @staticmethod
    def _template(guidance: StorageGuidance) -> str:
        if guidance.action == "discard":
            return " ".join(filter(None, [guidance.freshness_guidance, *guidance.safety[:1]]))
        parts = [guidance.freshness_guidance]
        if guidance.grounding == "general":
            parts.append(guidance.keep_apart)
        if guidance.shelf_life:
            windows = "; ".join(f"{item.place}: {item.duration}" for item in guidance.shelf_life)
            parts.append(windows[:1].upper() + windows[1:] + ".")
        elif guidance.ideal_temperature:
            parts.append(f"Recommended storage: {guidance.ideal_temperature}.")
        return " ".join(filter(None, parts))

    def _phrase(self, guidance: StorageGuidance) -> StorageGuidance:
        if self.writer is None or guidance.grounding == "general":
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
