from functools import lru_cache

import cv2
import numpy as np

from freshlife.core.config import Settings
from freshlife.infrastructure.vision.processing import classical_features, model_view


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


def processor_options(processor, settings: Settings) -> dict:
    """A produce square is already the model's crop: resize it to the processor's input
    size instead of cutting another centre square out of it."""
    if settings.model_input_crop == "centre":
        return {}
    side = processor.crop_size["height"]
    return {"do_center_crop": False, "size": {"height": side, "width": side}}


def dino_embeddings(images: list[np.ndarray], settings: Settings) -> np.ndarray:
    """L2-normalised CLS embeddings of each image's model view, in batches of
    FRESHLIFE_DINO_BATCH_SIZE."""
    import torch
    from PIL import Image

    processor, model, device = dino_for(settings)
    options = processor_options(processor, settings)
    batches = []
    for start in range(0, len(images), settings.dino_batch_size):
        rgb = [
            Image.fromarray(cv2.cvtColor(model_view(image, settings), cv2.COLOR_BGR2RGB))
            for image in images[start : start + settings.dino_batch_size]
        ]
        inputs = processor(images=rgb, return_tensors="pt", **options).to(device)
        with torch.inference_mode():
            batches.append(model(**inputs).last_hidden_state[:, 0].cpu().numpy())
    embeddings = np.concatenate(batches)
    norms = np.maximum(np.linalg.norm(embeddings, axis=1, keepdims=True), 1e-8)
    return embeddings / norms


def extract_feature_batch(images: list[np.ndarray], settings: Settings) -> np.ndarray:
    """One feature row per image; deep features are computed in batches."""
    parts = []
    if settings.feature_mode in {"classical", "hybrid"}:
        parts.append(
            np.stack(
                [
                    classical_features(model_view(image, settings), settings.image_size)
                    for image in images
                ]
            )
        )
    if settings.feature_mode in {"dino", "hybrid"}:
        parts.append(dino_embeddings(images, settings))
    return np.concatenate(parts, axis=1).astype(np.float32)


def extract_features(image: np.ndarray, settings: Settings) -> np.ndarray:
    return extract_feature_batch([image], settings)[0]
