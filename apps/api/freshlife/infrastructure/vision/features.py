from functools import lru_cache

import cv2
import numpy as np

from freshlife.core.config import Settings
from freshlife.infrastructure.vision.processing import classical_features


@lru_cache(maxsize=2)
def load_dino(model_name: str, revision: str, token: str | None = None):
    import torch
    from transformers import AutoImageProcessor, AutoModel

    processor = AutoImageProcessor.from_pretrained(model_name, token=token, revision=revision)
    model = AutoModel.from_pretrained(model_name, token=token, revision=revision)
    device = "cuda" if torch.cuda.is_available() else "cpu"
    return processor, model.to(device).eval(), device


def dino_for(settings: Settings):
    """Load the configured DINO backbone with credentials from injected settings."""
    token = settings.hf_token.get_secret_value() if settings.hf_token else None
    return load_dino(settings.dino_model, settings.dino_revision, token)


def extract_features(image: np.ndarray, settings: Settings) -> np.ndarray:
    parts = []
    if settings.feature_mode in {"classical", "hybrid"}:
        parts.append(classical_features(image, settings.image_size))
    if settings.feature_mode in {"dino", "hybrid"}:
        import torch
        from PIL import Image

        processor, model, device = dino_for(settings)
        rgb = Image.fromarray(cv2.cvtColor(image, cv2.COLOR_BGR2RGB))
        inputs = processor(images=rgb, return_tensors="pt").to(device)
        with torch.inference_mode():
            embedding = model(**inputs).last_hidden_state[:, 0].cpu().numpy().flatten()
        parts.append(embedding / max(float(np.linalg.norm(embedding)), 1e-8))
    return np.concatenate(parts).astype(np.float32)
