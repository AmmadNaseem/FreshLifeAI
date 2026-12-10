"""Zero-shot CLIP check: is the image a fruit or vegetable at all?

The SVM classifier is closed-set, so it confidently labels a cat or a car as some
produce class. CLIP compares the photo with text prompts for produce and for common
non-produce subjects, and the probability that lands on the produce prompts decides.
"""

import logging
from threading import Lock

import cv2
import numpy as np

from freshlife.core.config import Settings
from freshlife.domain.models import ProduceCheck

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
    def __init__(self, settings: Settings):
        self.settings = settings
        self._lock = Lock()
        self._model = None
        self._failed = False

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
                    prompts = [f"a photo of {label}." for label in PRODUCE + OTHER]
                    tokens = processor(text=prompts, return_tensors="pt", padding=True).to(device)
                    with torch.inference_mode():
                        text = model.get_text_features(**tokens)
                        text = getattr(text, "pooler_output", text)
                    text = text / text.norm(dim=-1, keepdim=True)
                    self._model = (processor, model, device, text)
                    logger.info("produce_gate_loaded model=%s device=%s", name, device)
                except Exception:
                    if not self.settings.produce_gate_fail_open:
                        raise
                    self._failed = True
                    logger.exception("produce_gate_unavailable; uploads will not be filtered")
        return self._model

    def check(self, image: np.ndarray) -> ProduceCheck:
        loaded = self._load()
        if loaded is None:
            return ProduceCheck(is_produce=True, score=1.0, label="gate unavailable")
        import torch
        from PIL import Image

        processor, model, device, text = loaded
        rgb = Image.fromarray(cv2.cvtColor(image, cv2.COLOR_BGR2RGB))
        inputs = processor(images=rgb, return_tensors="pt").to(device)
        with torch.inference_mode():
            features = model.get_image_features(**inputs)
            features = getattr(features, "pooler_output", features)
            features = features / features.norm(dim=-1, keepdim=True)
            logits = model.logit_scale.exp() * features @ text.T
            probabilities = logits.softmax(dim=-1)[0].cpu().numpy()
        return decide(probabilities, self.settings.produce_gate_threshold)


def decide(probabilities: np.ndarray, threshold: float) -> ProduceCheck:
    labels = PRODUCE + OTHER
    score = float(np.clip(probabilities[: len(PRODUCE)].sum(), 0, 1))
    return ProduceCheck(
        is_produce=score >= threshold,
        score=score,
        label=labels[int(np.argmax(probabilities))],
    )


def build_produce_gate(settings: Settings) -> ClipProduceGate | None:
    return ClipProduceGate(settings) if settings.produce_gate == "clip" else None
