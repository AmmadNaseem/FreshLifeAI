"""Grounded storage advice from the versioned knowledge base."""

import json

import pytest

from freshlife.application.advice import AdviceService, grounded
from freshlife.core.config import load_settings
from freshlife.domain.models import Prediction
from freshlife.infrastructure.knowledge.storage import JsonStorageKnowledge
from freshlife.ml.training import parse_label

# Every class folder of AgriFreshNET maps to one of these produce names.
CLASSIFIER_PRODUCE = {
    parse_label(f"Fresh {name}(1-2)").split("|")[0]
    for name in (
        "Banana",
        "Bittermelon",
        "Cucumber",
        "eggplant",
        "Orange",
        "Papaya",
        "pineapple",
        "Tomato",
    )
}


@pytest.fixture(scope="module")
def knowledge():
    return JsonStorageKnowledge(load_settings().knowledge_path)


def predicted(produce="Banana", freshness="Fresh"):
    return Prediction(
        produce=produce, freshness=freshness, confidence=0.9, margin=0.5, alternatives={}
    )


def test_knowledge_base_covers_every_classifier_class(knowledge):
    assert CLASSIFIER_PRODUCE <= knowledge.produce


def test_every_fact_is_cited(knowledge):
    for produce in knowledge.produce:
        entry = knowledge.lookup(produce)
        assert entry.facts.shelf_life, produce
        for item in entry.facts.shelf_life:
            assert item.source in entry.citations


def test_undefined_source_is_rejected(tmp_path):
    data = json.loads(load_settings().knowledge_path.read_text(encoding="utf-8"))
    data["items"]["Banana"]["shelf_life"][0]["source"] = "unknown"
    path = tmp_path / "kb.json"
    path.write_text(json.dumps(data), encoding="utf-8")
    with pytest.raises(ValueError, match="unknown"):
        JsonStorageKnowledge(path)


def test_fresh_advice_is_item_specific_and_cites_foodkeeper(knowledge):
    advice = AdviceService(knowledge).advise(predicted("Cucumber"))
    assert advice.action == "store"
    assert advice.location == "Refrigerator."
    assert [(s.place, s.duration) for s in advice.shelf_life][0] == ("refrigerator", "4-6 days")
    assert advice.ideal_temperature.startswith("10-13 °C")
    assert "Cucumbers" in advice.source
    assert advice.source_url == "https://www.foodsafety.gov/keep-food-safe/foodkeeper-app"
    assert {c.id for c in advice.citations} == {"foodkeeper", "fao_storage"}
    assert advice.knowledge_version == knowledge.version
    assert advice.phrased_by == "template"


def test_semi_fresh_advice_says_use_soon(knowledge):
    advice = AdviceService(knowledge).advise(predicted("Banana", "Semi-fresh"))
    assert advice.action == "use_soon"
    assert advice.advice.startswith("It shows visible ripening")


def test_rotten_advice_gives_safety_and_disposal_not_storage(knowledge):
    advice = AdviceService(knowledge).advise(predicted("Tomato", "Rotten"))
    assert advice.action == "discard"
    assert advice.shelf_life == [] and advice.location is None
    assert any("covered trash can" in step for step in advice.safety)
    assert "fsis_molds" in {c.id for c in advice.citations}


def test_item_without_foodkeeper_entry_cites_its_own_source(knowledge):
    advice = AdviceService(knowledge).advise(predicted("Bittermelon"))
    assert advice.source.startswith("FAO")
    assert {c.id for c in advice.citations} == {"fao_storage"}


class Writer:
    name = "test-llm"

    def __init__(self, text):
        self.text = text

    def phrase(self, guidance):
        if isinstance(self.text, Exception):
            raise self.text
        return self.text


def test_writer_phrasing_is_used_when_grounded(knowledge):
    advice = AdviceService(knowledge, Writer("Keep it in the fridge for 4-6 days.")).advise(
        predicted("Cucumber")
    )
    assert advice.advice == "Keep it in the fridge for 4-6 days."
    assert advice.phrased_by == "test-llm"


@pytest.mark.parametrize(
    "text", ["Keep it in the fridge for 2 weeks.", "", RuntimeError("provider down")]
)
def test_ungrounded_or_failed_phrasing_falls_back_to_template(knowledge, text):
    advice = AdviceService(knowledge, Writer(text)).advise(predicted("Cucumber"))
    assert advice.phrased_by == "template"
    assert "4-6 days" in advice.advice


def test_grounding_rejects_new_numbers(knowledge):
    guidance = AdviceService(knowledge).advise(predicted("Banana"))
    assert grounded("Ripe bananas keep 3 days in the fridge.", guidance)
    assert not grounded("Ripe bananas keep 9 days in the fridge.", guidance)
