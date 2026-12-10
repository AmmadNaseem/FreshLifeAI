import base64

import cv2
import numpy as np
from skimage.feature import local_binary_pattern

from freshlife.application.produce import ensure_produce
from freshlife.core.config import Settings
from freshlife.domain.models import Inspection
from freshlife.domain.ports import ProduceGate
from freshlife.infrastructure.agents.planner import rule_plan
from freshlife.infrastructure.vision.processing import assess_quality, decode_image, preprocess


def encode_preview(image: np.ndarray) -> str:
    success, encoded = cv2.imencode(".jpg", image, [cv2.IMWRITE_JPEG_QUALITY, 80])
    if not success:
        raise RuntimeError("Preview encoding failed.")
    return "data:image/jpeg;base64," + base64.b64encode(encoded).decode("ascii")


class OpenCVInspector:
    def __init__(self, settings: Settings, produce_gate: ProduceGate | None = None):
        self.settings = settings
        self.produce_gate = produce_gate

    def inspect(self, content: bytes) -> Inspection:
        original = decode_image(content, self.settings)
        ensure_produce(self.produce_gate, original)
        quality = assess_quality(original, self.settings)
        plan = rule_plan(quality, self.settings)
        image = cv2.resize(preprocess(original, plan), (256, 256))
        gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
        hsv = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
        lab = cv2.cvtColor(image, cv2.COLOR_BGR2LAB)
        lbp = local_binary_pattern(gray, 8, 1, method="uniform")
        texture = (lbp * (255 / 9)).astype(np.uint8)
        brown_mask = cv2.inRange(hsv, (5, 45, 20), (25, 255, 150))
        overlay = image.copy()
        overlay[brown_mask > 0] = (45, 150, 245)
        images = {
            "preprocessed": image,
            "hsv": hsv,
            "lab": lab,
            "texture": texture,
            "edges": cv2.Canny(gray, 80, 160),
            "color_mask": overlay,
        }
        histogram = {}
        for index, channel in enumerate(("Hue", "Saturation", "Value")):
            counts = cv2.calcHist([hsv], [index], None, [32], [0, 180 if index == 0 else 256])
            histogram[channel] = (counts.flatten() / max(float(counts.max()), 1)).tolist()
        return Inspection(
            quality=quality,
            plan=plan,
            visualizations={name: encode_preview(value) for name, value in images.items()},
            histogram=histogram,
            feature_mode=self.settings.feature_mode,
        )
