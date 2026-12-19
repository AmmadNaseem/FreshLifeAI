"""Zero-shot CLIP checks: is the image a fruit or vegetable at all, is it one of the
trained produce kinds, and which produce is it?

The SVM classifier is closed-set, so it confidently labels a cat or a car as some
produce class. CLIP compares the photo with text prompts for produce and for common
non-produce subjects, and the probability that lands on the produce prompts decides.
"""

import hashlib
import logging
from threading import Lock

import cv2
import numpy as np

from freshlife.core.config import Settings
from freshlife.domain.models import EstimateCandidate, ProduceCheck, SupportScore
from freshlife.infrastructure.knowledge.vocabulary import ProduceVocabulary

logger = logging.getLogger(__name__)

PRODUCE = [
    "fruit",
    "vegetable",
    "fruits and vegetables",
    "fresh fruit",
    "fresh vegetable",
    "rotten fruit",
    "rotten vegetable",
    "moldy fruit",
    "spoiled vegetable",
    "overripe fruit",
    "bruised fruit",
    "sliced fruit",
    "cut vegetable",
    "banana",
    "bunch of bananas",
    "rotten banana",
    "bitter melon",
    "cucumber",
    "orange",
    "papaya",
    "tomato",
    "rotten tomato",
    "eggplant",
    "pineapple",
    "apple",
    "mango",
    "grapes",
    "lemon",
    "lime",
    "strawberry",
    "watermelon",
    "melon",
    "pear",
    "peach",
    "guava",
    "pomegranate",
    "kiwi fruit",
    "potato",
    "onion",
    "garlic",
    "ginger",
    "carrot",
    "bell pepper",
    "chili pepper",
    "cabbage",
    "cauliflower",
    "broccoli",
    "lettuce",
    "spinach",
    "okra",
    "pumpkin",
    "zucchini",
    "radish",
    "beetroot",
    "corn cob",
    "peas",
]
OTHER = [
    "person",
    "human face",
    "selfie",
    "group of people",
    "baby",
    "dog",
    "cat",
    "bird",
    "animal",
    "insect",
    "car",
    "motorcycle",
    "bicycle",
    "vehicle",
    "building",
    "street",
    "room interior",
    "furniture",
    "bed",
    "computer screen",
    "screenshot of an app",
    "document with text",
    "page of handwriting",
    "mobile phone",
    "laptop",
    "keyboard",
    "electronic device",
    "cooked meal on a plate",
    "pizza",
    "burger",
    "bread",
    "cake",
    "cooked meat",
    "raw meat",
    "fish",
    "eggs",
    "packaged snack",
    "plastic bottle",
    "cup",
    "toy",
    "ball",
    "clothing",
    "shoes",
    "bag",
    "landscape",
    "sky",
    "tree",
    "flower",
    "potted plant",
    "grass",
    "cartoon drawing",
    "logo",
    "plain empty background",
]


class ClipProduceGate:
    """CLIP adapter for three ports, sharing one model and one image encoding:

    - ProduceGate: is it a fruit or vegetable at all?
    - SupportedProduceScorer: one of the trained produce kinds, or other produce?
    - ProduceNamer: which produce and how fresh, over the open vocabulary?

    Names are scored with prompt ensembles: each (name, freshness) pair is the mean text
    embedding of the vocabulary's freshness phrasings."""

    def __init__(self, settings: Settings, vocabulary: ProduceVocabulary):
        self.settings = settings
        self.vocabulary = vocabulary
        self._lock = Lock()
        self._model = None
        self._failed = False
        self._cache: tuple[bytes, np.ndarray] | None = None
        self.pairs = [
            (item, freshness)
            for item in vocabulary.items
            for freshness in vocabulary.freshness_prompts
        ]

    def _encode_text(self, processor, model, device, prompts):
        import torch

        tokens = processor(text=prompts, return_tensors="pt", padding=True).to(device)
        with torch.inference_mode():
            text = model.get_text_features(**tokens)
            text = getattr(text, "pooler_output", text)
        return text / text.norm(dim=-1, keepdim=True)

    def _load(self):
        with self._lock:
            if self._model is None and not self._failed:
                try:
                    import torch
                    from transformers import CLIPModel, CLIPProcessor

                    name = self.settings.produce_gate_model
                    processor = CLIPProcessor.from_pretrained(name)
                    model = CLIPModel.from_pretrained(name).eval()
                    device = "cuda" if torch.cuda.is_available() else "cpu"
                    model = model.to(device)
                    gate = self._encode_text(
                        processor,
                        model,
                        device,
                        [f"a photo of {label}." for label in PRODUCE + OTHER],
                    )
                    phrasings = self.vocabulary.freshness_prompts
                    pairs = []
                    for item, freshness in self.pairs:
                        prompts = [text.format(name=item.name) for text in phrasings[freshness]]
                        mean = self._encode_text(processor, model, device, prompts).mean(dim=0)
                        pairs.append(mean / mean.norm())
                    self._model = (processor, model, device, gate, torch.stack(pairs))
                    logger.info("produce_gate_loaded model=%s device=%s", name, device)
                except Exception:
                    if not self.settings.produce_gate_fail_open:
                        raise
                    self._failed = True
                    logger.exception("produce_gate_unavailable; uploads will not be filtered")
        return self._model

    def _image_features(self, loaded, image: np.ndarray):
        """One encoding per photo: the gate, the open-set check and naming share it."""
        import torch
        from PIL import Image

        digest = hashlib.blake2b(image.tobytes(), digest_size=16).digest() + bytes(
            str(image.shape), "ascii"
        )
        cached = self._cache
        if cached is not None and cached[0] == digest:
            return cached[1]
        processor, model, device, *_ = loaded
        rgb = Image.fromarray(cv2.cvtColor(image, cv2.COLOR_BGR2RGB))
        inputs = processor(images=rgb, return_tensors="pt").to(device)
        with torch.inference_mode():
            features = model.get_image_features(**inputs)
            features = getattr(features, "pooler_output", features)
            features = features / features.norm(dim=-1, keepdim=True)
        self._cache = (digest, features)
        return features

    def _probabilities(self, loaded, image: np.ndarray, text) -> np.ndarray:
        import torch

        model = loaded[1]
        features = self._image_features(loaded, image)
        with torch.inference_mode():
            logits = model.logit_scale.exp() * features @ text.T
            return logits.softmax(dim=-1)[0].cpu().numpy()

    def check(self, image: np.ndarray) -> ProduceCheck:
        loaded = self._load()
        if loaded is None:
            return ProduceCheck(is_produce=True, score=1.0, label="gate unavailable")
        probabilities = self._probabilities(loaded, image, loaded[3])
        return decide(probabilities, self.settings.produce_gate_threshold)

    def vocabulary_probabilities(self, image: np.ndarray) -> np.ndarray | None:
        """Probability of every (name, freshness) pair, in ``self.pairs`` order."""
        loaded = self._load()
        return None if loaded is None else self._probabilities(loaded, image, loaded[4])

    def supported_score(self, image: np.ndarray) -> SupportScore | None:
        probabilities = self.vocabulary_probabilities(image)
        return None if probabilities is None else supported_score(self.pairs, probabilities)

    def rank(self, image: np.ndarray) -> list[EstimateCandidate]:
        probabilities = self.vocabulary_probabilities(image)
        return [] if probabilities is None else rank_names(self.pairs, probabilities)

    def canonical(self, name: str) -> str | None:
        return self.vocabulary.canonical(name)

    def aliases(self, name: str) -> list[str]:
        return self.vocabulary.aliases(name)

    def trained_class(self, name: str) -> str | None:
        return self.vocabulary.trained_class(name)


def supported_score(pairs, probabilities: np.ndarray) -> SupportScore:
    supported = np.array([item.supported is not None for item, _ in pairs])
    best = int(np.argmax(probabilities))
    item, freshness = pairs[best]
    return SupportScore(
        score=float(np.clip(probabilities[supported].sum(), 0, 1)),
        label=f"{freshness} {item.name}",
    )


def rank_names(pairs, probabilities: np.ndarray) -> list[EstimateCandidate]:
    """Names ordered by total probability over their freshness levels; each candidate
    carries its most likely freshness."""
    totals: dict[str, float] = {}
    best: dict[str, tuple[float, str]] = {}
    for (item, freshness), value in zip(pairs, probabilities, strict=True):
        totals[item.name] = totals.get(item.name, 0.0) + float(value)
        if value > best.get(item.name, (-1.0, ""))[0]:
            best[item.name] = (float(value), freshness)
    return [
        EstimateCandidate(
            name=name,
            freshness=best[name][1],
            probability=min(1.0, total),
            source="clip",
        )
        for name, total in sorted(totals.items(), key=lambda pair: pair[1], reverse=True)
    ]


def decide(probabilities: np.ndarray, threshold: float) -> ProduceCheck:
    labels = PRODUCE + OTHER
    score = float(np.clip(probabilities[: len(PRODUCE)].sum(), 0, 1))
    return ProduceCheck(
        is_produce=score >= threshold,
        score=score,
        label=labels[int(np.argmax(probabilities))],
    )


def build_produce_gate(settings: Settings) -> ClipProduceGate | None:
    if settings.produce_gate != "clip":
        return None
    return ClipProduceGate(settings, ProduceVocabulary(settings.produce_vocabulary_path))
