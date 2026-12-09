from pathlib import Path

import joblib
import numpy as np

from freshlife.core.config import Settings
from freshlife.domain.models import Prediction
from freshlife.infrastructure.vision.features import extract_features


class Classifier:
    @property
    def ready(self) -> bool:
        return self.bundle is not None

    def __init__(self, settings: Settings):
        self.settings = settings
        path = Path(settings.model_path)
        # Only load an administrator-controlled artifact; joblib is executable serialization.
        self.bundle = joblib.load(path) if path.is_file() else None
        if self.bundle and self.bundle["feature_mode"] != settings.feature_mode:
            raise ValueError("Configured feature mode does not match the model artifact.")
        if self.bundle and self.bundle["image_size"] != settings.image_size:
            raise ValueError("Configured image size does not match the model artifact.")
        if (
            self.bundle
            and settings.feature_mode != "classical"
            and self.bundle["dino_model"] != settings.dino_model
        ):
            raise ValueError("DINO model does not match the training artifact.")
        if (
            self.bundle
            and settings.feature_mode != "classical"
            and self.bundle.get("dino_revision") != settings.dino_revision
        ):
            raise ValueError("DINO revision does not match the training artifact.")

    def predict(self, image: np.ndarray) -> Prediction | None:
        if self.bundle is None:
            return None
        model = self.bundle["model"]
        values = model.predict_proba([extract_features(image, self.settings)])[0]
        order = np.argsort(values)[::-1]
        label = str(model.classes_[order[0]])
        produce, freshness = label.split("|")
        return Prediction(
            produce=produce,
            freshness=freshness,
            confidence=float(values[order[0]]),
            margin=float(values[order[0]] - values[order[1]]),
            alternatives={str(model.classes_[i]): float(values[i]) for i in order[:3]},
        )
