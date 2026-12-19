"""Open-set check, retry scope, and the agent's branch for unknown produce."""

from dataclasses import replace
from itertools import cycle

import numpy as np
import pytest
from test_pipeline import image_bytes

from freshlife.application.identify import EstimatePolicy, estimate
from freshlife.application.open_set import OpenSetPolicy, decide
from freshlife.application.pipeline import OpenSetTools
from freshlife.application.retrieval_advice import RetrievedAdviceService
from freshlife.core.bootstrap import build_pipeline
from freshlife.core.config import load_settings
from freshlife.domain.models import (
    EstimateCandidate,
    ImageQuality,
    Prediction,
    RetrievedPassage,
    SupportScore,
    VisionReport,
)
from freshlife.infrastructure.knowledge.storage import JsonStorageKnowledge
from freshlife.infrastructure.knowledge.vocabulary import ProduceVocabulary
from freshlife.infrastructure.vision.open_set import fit_mahalanobis, mahalanobis
from freshlife.infrastructure.vision.produce_gate import rank_names, supported_score

POLICY = OpenSetPolicy(rule="either", clip_threshold=0.5, ood_threshold=10.0)
ESTIMATE = EstimatePolicy(top_k=3, vision_min_confidence=0.6, clip_min_probability=0.02)


def clip(value: float) -> SupportScore:
    return SupportScore(score=value, label="Fresh tomato")


@pytest.mark.parametrize(
    ("rule", "clip_score", "distance", "supported"),
    [
        ("either", 0.9, 5.0, True),
        ("either", 0.2, 5.0, False),
        ("either", 0.9, 20.0, False),
        ("both", 0.2, 5.0, True),
        ("both", 0.2, 20.0, False),
        ("clip", 0.9, 20.0, True),
        ("ood", 0.2, 5.0, True),
    ],
)
def test_combination_rules(rule, clip_score, distance, supported):
    result = decide(clip(clip_score), distance, replace(POLICY, rule=rule))
    assert result.supported is supported
    assert len(result.reasons) == 2


def test_missing_signals_never_reject():
    assert decide(None, None, POLICY).supported
    # With rule "both", the one available signal decides.
    assert not decide(clip(0.1), None, replace(POLICY, rule="both")).supported


def test_mahalanobis_separates_far_points():
    rng = np.random.default_rng(0)
    values = np.concatenate([rng.normal(0, 1, (200, 4)), rng.normal(5, 1, (200, 4))])
    labels = np.array(["a"] * 200 + ["b"] * 200)
    stats = fit_mahalanobis(values, labels)
    near, far = mahalanobis(
        np.array([[0, 0, 0, 0], [20, -20, 20, -20]]), stats["means"], stats["precision"]
    )
    assert near < 2 < 10 < far


@pytest.fixture(scope="module")
def vocabulary():
    return ProduceVocabulary(load_settings().produce_vocabulary_path)


def test_vocabulary_maps_names_synonyms_and_trained_classes(vocabulary):
    assert vocabulary.canonical("Granny Smith apples") == "apple"
    assert vocabulary.canonical("aubergine") == "eggplant"
    assert vocabulary.canonical("red bell pepper") == "bell pepper"
    assert vocabulary.trained_class("brinjal") == "Eggplant"
    assert vocabulary.trained_class("apple") is None
    assert vocabulary.canonical("spaceship") is None
    trained = {item.supported for item in vocabulary.items if item.supported}
    assert trained == {
        "Banana",
        "Bittermelon",
        "Cucumber",
        "Eggplant",
        "Orange",
        "Papaya",
        "Pineapple",
        "Tomato",
    }


def test_clip_scores_from_vocabulary_probabilities(vocabulary):
    pairs = [
        (item, freshness) for item in vocabulary.items for freshness in vocabulary.freshness_prompts
    ]
    probabilities = np.zeros(len(pairs))
    for index, (item, freshness) in enumerate(pairs):
        if item.name == "apple":
            probabilities[index] = {"Fresh": 0.5, "Semi-fresh": 0.2, "Rotten": 0.1}[freshness]
        if item.name == "tomato" and freshness == "Fresh":
            probabilities[index] = 0.2
    ranked = rank_names(pairs, probabilities)
    assert (ranked[0].name, ranked[0].freshness) == ("apple", "Fresh")
    assert ranked[0].probability == pytest.approx(0.8)
    score = supported_score(pairs, probabilities)
    assert score.score == pytest.approx(0.2)
    assert score.label == "Fresh apple"


class Namer:
    def __init__(self, vocabulary, candidates):
        self.vocabulary, self.candidates = vocabulary, candidates

    def rank(self, image):
        return self.candidates

    def canonical(self, name):
        return self.vocabulary.canonical(name)

    def aliases(self, name):
        return self.vocabulary.aliases(name)

    def trained_class(self, name):
        return self.vocabulary.trained_class(name)


class Describer:
    name = "fake:vision"

    def __init__(self, report):
        self.report = report

    def describe(self, image):
        if isinstance(self.report, Exception):
            raise self.report
        return self.report


def candidate(name, probability, freshness="Fresh"):
    return EstimateCandidate(name=name, freshness=freshness, probability=probability, source="clip")


def vision(name="Apple", freshness="Fresh", confidence=0.9, is_produce=True):
    return VisionReport(
        is_produce=is_produce,
        name=name,
        freshness=freshness,
        confidence=confidence,
        evidence=["firm, glossy red skin"],
    )


IMAGE = np.zeros((8, 8, 3), dtype=np.uint8)


def test_agreeing_sources_give_an_estimate(vocabulary):
    namer = Namer(vocabulary, [candidate("apple", 0.7), candidate("tomato", 0.2)])
    result = estimate(namer, Describer(vision("Red Delicious apple")), IMAGE, ESTIMATE)
    assert not result.abstained
    assert (result.name, result.freshness, result.agreement) == ("Apple", "Fresh", "agree")
    assert result.label == "Estimated (outside the trained model)"
    assert result.trained_class is None
    assert result.evidence == ["firm, glossy red skin"]


@pytest.mark.parametrize(
    ("clip_freshness", "vision_freshness", "shown"),
    [
        ("Fresh", "Semi-fresh", "Semi-fresh"),
        ("Rotten", "Semi-fresh", "Rotten"),
        ("Fresh", "Rotten", None),
    ],
)
def test_freshness_disagreement_is_cautious(vocabulary, clip_freshness, vision_freshness, shown):
    namer = Namer(vocabulary, [candidate("apple", 0.7, clip_freshness)])
    result = estimate(namer, Describer(vision(freshness=vision_freshness)), IMAGE, ESTIMATE)
    assert not result.abstained
    assert result.freshness == shown
    assert result.agreement == "name_only"


@pytest.mark.parametrize(
    ("candidates", "report", "agreement"),
    [
        ([candidate("tomato", 0.8), candidate("cherry", 0.1)], vision("Apple"), "disagree"),
        ([candidate("apple", 0.8)], vision(confidence=0.3), "disagree"),
        ([candidate("apple", 0.8)], vision(is_produce=False), "disagree"),
        ([candidate("apple", 0.8)], RuntimeError("quota"), "single_source"),
        ([candidate("apple", 0.01)], vision("Apple"), "disagree"),
    ],
)
def test_disagreement_or_low_confidence_abstains(vocabulary, candidates, report, agreement):
    result = estimate(Namer(vocabulary, candidates), Describer(report), IMAGE, ESTIMATE)
    assert result.abstained and result.name is None
    assert result.agreement == agreement
    assert result.candidates


class Retriever:
    ready = True

    def __init__(self, passages):
        self.passages = passages

    def retrieve(self, name):
        return self.passages


def passage(source, product, score=0.8, **facts):
    return RetrievedPassage(
        id=f"{source}-{product}",
        source=source,
        title=f"{source}: {product}",
        text=product,
        score=score,
        facts={"product": product, **facts},
    )


APPLES = passage(
    "foodkeeper",
    "Apples",
    category="Produce / Fresh Fruits",
    keywords="Apples",
    shelf_life=[
        {"place": "pantry", "duration": "3 weeks", "note": None},
        {"place": "refrigerator", "duration": "4-6 weeks", "note": None},
    ],
)
APPLE_PIE = passage(
    "foodkeeper",
    "Apple pie",
    score=0.9,
    category="Baked Goods / Bakery",
    keywords="pie",
    shelf_life=[{"place": "refrigerator", "duration": "2-3 days", "note": None}],
)
APPLES_DRIED = passage(
    "foodkeeper",
    "Apples, dried",
    score=0.85,
    category="Produce / Fresh Fruits",
    keywords="",
    shelf_life=[{"place": "pantry", "duration": "6 months", "note": None}],
)
FAO_APPLES = passage(
    "fao_storage",
    "Apples",
    temperature_c="-1-4",
    relative_humidity_percent="90-95",
    storage_life="1-12 months",
)
LYCHEE = passage(
    "fao_storage",
    "Lychees",
    temperature_c="1.5",
    relative_humidity_percent="90-95",
    storage_life="3-5 weeks",
)


@pytest.fixture(scope="module")
def knowledge():
    return JsonStorageKnowledge(load_settings().knowledge_path)


def test_retrieved_advice_cites_the_matching_records(knowledge):
    service = RetrievedAdviceService(
        Retriever([APPLE_PIE, APPLES_DRIED, APPLES, FAO_APPLES, LYCHEE]), knowledge
    )
    advice = service.advise(["Apple", "apple"], "Fresh")
    assert advice.grounding == "retrieved"
    assert advice.source.endswith('"Apples"')
    assert [item.duration for item in advice.shelf_life] == ["3 weeks", "4-6 weeks"]
    assert advice.ideal_temperature.startswith("-1-4 °C, 90-95% RH")
    assert {citation.id for citation in advice.citations} == {"foodkeeper", "fao_storage"}
    assert "foodkeeper: Apple pie" not in advice.matched
    assert advice.action == "store"


def test_near_neighbours_are_not_cited_and_general_guidance_is_labelled(knowledge):
    advice = RetrievedAdviceService(Retriever([LYCHEE]), knowledge).advise(["Rambutan"], "Fresh")
    assert advice.grounding == "general"
    assert not advice.shelf_life and advice.ideal_temperature is None
    assert "general produce guidance" in advice.location
    assert advice.citations


def test_rotten_estimate_gets_disposal_steps(knowledge):
    mould = passage(
        "fsis_molds",
        "Fruits and vegetables, firm (such as cabbage, bell peppers, carrots)",
        texture="firm",
        handling="Use. Cut off 1 inch.",
    )
    advice = RetrievedAdviceService(Retriever([mould]), knowledge).advise(["Bell pepper"], "Rotten")
    assert advice.action == "discard"
    assert advice.safety[0] == "Use. Cut off 1 inch."
    assert not advice.shelf_life


def test_missing_index_falls_back_to_general(knowledge):
    class Missing:
        ready = False

        def retrieve(self, name):
            raise AssertionError("not called")

    advice = RetrievedAdviceService(Missing(), knowledge).advise(["Kiwi"], None)
    assert advice.grounding == "general" and advice.action is None


# --- the agent ----------------------------------------------------------------


def prediction(confidence=0.9, margin=0.6):
    return Prediction(
        produce="Tomato", freshness="Rotten", confidence=confidence, margin=margin, alternatives={}
    )


class Supported:
    def __init__(self, score):
        self.score = score

    def supported_score(self, image):
        return SupportScore(score=self.score, label="Fresh apple")


def agent(tmp_path, vocabulary, knowledge, clip_score, candidates, report, **overrides):
    settings = load_settings(
        model_path=tmp_path / "missing.joblib",
        planner_provider="rules",
        advice_writer="template",
        **overrides,
    )
    pipeline = build_pipeline(settings)
    pipeline.open_set = OpenSetTools(
        policy=POLICY,
        estimate_policy=ESTIMATE,
        advisor=RetrievedAdviceService(Retriever([APPLES, FAO_APPLES]), knowledge),
        supported=Supported(clip_score),
        ood=None,
        namer=Namer(vocabulary, candidates),
        describer=Describer(report),
    )
    pipeline.graph = pipeline.build_graph()
    return pipeline


def test_unknown_item_is_estimated_not_classified(tmp_path, monkeypatch, vocabulary, knowledge):
    pipeline = agent(tmp_path, vocabulary, knowledge, 0.1, [candidate("apple", 0.8)], vision())

    def never(image):
        raise AssertionError("the closed-set classifier must not label an unknown item")

    monkeypatch.setattr(pipeline.classifier, "predict", never)
    report = pipeline.run(image_bytes())
    assert report.status == "estimated"
    assert report.prediction is None
    assert report.open_set is not None and not report.open_set.supported
    assert report.estimate.name == "Apple"
    assert report.storage is not None and report.storage.grounding == "retrieved"
    assert [step.outcome for step in report.agent_trace] == ["outside_trained_classes"]
    assert report.explanation.summary.startswith("Estimated (outside the trained model)")
    assert "Vision model cross-check" in report.stages


def test_abstained_estimate_is_uncertain_without_advice(tmp_path, vocabulary, knowledge):
    pipeline = agent(
        tmp_path, vocabulary, knowledge, 0.1, [candidate("tomato", 0.8)], vision("Apple")
    )
    report = pipeline.run(image_bytes())
    assert report.status == "uncertain"
    assert report.estimate.abstained and report.storage is None


def test_supported_item_continues_to_the_classifier(tmp_path, monkeypatch, vocabulary, knowledge):
    pipeline = agent(tmp_path, vocabulary, knowledge, 0.9, [], vision())
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: prediction())
    report = pipeline.run(image_bytes())
    assert report.status == "verified"
    assert report.open_set.supported and report.estimate is None
    assert report.explanation.checks[1].id == "trained_produce"


def recovery_pipeline(tmp_path, scope):
    return build_pipeline(
        load_settings(
            model_path=tmp_path / "missing.joblib",
            planner_provider="rules",
            advice_writer="template",
            agent_retry_scope=scope,
        )
    )


@pytest.mark.parametrize(("needs_recovery", "attempts"), [(False, 1), (True, 3)])
def test_recovery_scope_retries_only_photos_that_need_it(
    tmp_path, monkeypatch, needs_recovery, attempts
):
    pipeline = recovery_pipeline(tmp_path, "recovery")
    measured = ImageQuality(
        blur_score=50, brightness=120, noise=2, acceptable=True, blurred=needs_recovery
    )
    monkeypatch.setattr(pipeline.processor, "quality", lambda image: measured)
    results = cycle([prediction(0.4, 0.05)])
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: next(results))
    report = pipeline.run(image_bytes())
    assert len(report.agent_trace) == attempts


def test_always_scope_retries_sharp_photos(tmp_path, monkeypatch):
    pipeline = recovery_pipeline(tmp_path, "always")
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: prediction(0.4, 0.05))
    assert len(pipeline.run(image_bytes()).agent_trace) == 3


def colour_pipeline(tmp_path, limit):
    pipeline = build_pipeline(
        load_settings(
            model_path=tmp_path / "missing.joblib",
            planner_provider="rules",
            advice_writer="template",
            fresh_max_discoloured_percent=limit,
        )
    )

    class Explainer:
        def explain(self, original, processed, prediction):
            from freshlife.domain.models import SpoilageMap

            return SpoilageMap(
                method="occlusion_sensitivity+lab_defect_segmentation",
                target="Semi-fresh or Rotten",
                overlay="data:,",
                width=1,
                height=1,
                baseline_score=0.2,
                peak_evidence=0.2,
                affected_area_percent=39.4,
                legend="",
            )

    pipeline.explainer = Explainer()
    return pipeline


@pytest.mark.parametrize(("limit", "status"), [(25.0, "uncertain"), (50.0, "verified")])
def test_fresh_result_must_agree_with_the_discoloured_area(tmp_path, monkeypatch, limit, status):
    pipeline = colour_pipeline(tmp_path, limit)
    fresh = Prediction(
        produce="Banana", freshness="Fresh", confidence=0.9, margin=0.6, alternatives={}
    )
    monkeypatch.setattr(pipeline.classifier, "predict", lambda image: fresh)
    report = pipeline.run(image_bytes())
    assert report.status == status
    check = next(c for c in report.explanation.checks if c.id == "colour_consistency")
    assert check.passed is (status == "verified")
    assert (report.storage is None) is (status == "uncertain")
    assert report.agent_trace[-1].outcome == status


def _tall_item_on_white(height=400, width=300):
    image = np.full((height, width, 3), 255, np.uint8)
    image[60:340, 120:180] = (40, 160, 220)  # a tall yellow-ish item, 280 x 60
    return image


def test_produce_square_keeps_the_whole_item_in_a_square():
    from freshlife.infrastructure.vision.processing import produce_square

    settings = load_settings(_env_file=None, model_crop_margin=0.1)
    square, found = produce_square(_tall_item_on_white(), settings)
    assert found
    assert square.shape[0] == square.shape[1]
    # The item is 280 px tall: the square spans it plus the margin, not the whole photo.
    assert 280 <= square.shape[0] <= 400
    item = np.all(square == (40, 160, 220), axis=2)
    assert item.sum() == 280 * 60


def test_produce_square_letterboxes_when_no_item_is_found():
    from freshlife.infrastructure.vision.processing import produce_square

    noise = np.random.default_rng(0).integers(0, 255, (120, 200, 3), dtype=np.uint8)
    square, found = produce_square(noise, load_settings(_env_file=None))
    assert not found
    assert square.shape[:2] == (200, 200)
    assert np.array_equal(square[40:160], noise)


def test_centre_mode_leaves_the_photo_to_the_processor():
    from freshlife.infrastructure.vision.processing import model_view

    image = _tall_item_on_white()
    settings = load_settings(_env_file=None, model_input_crop="centre")
    assert model_view(image, settings) is image
    cropped = model_view(image, settings.model_copy(update={"model_input_crop": "produce"}))
    assert cropped.shape[0] == cropped.shape[1] < image.shape[0]
