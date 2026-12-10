from pathlib import Path

import joblib
import numpy as np

from freshlife.core.config import Settings
from freshlife.domain.models import Prediction
from freshlife.infrastructure.vision.features import extract_feature_batch, extract_features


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
        # Artifacts from before the switch existed were trained on the centre square.
        if self.bundle and self.bundle.get("model_input_crop", "centre") != (
            settings.model_input_crop
        ):
            raise ValueError(
                "FRESHLIFE_MODEL_INPUT_CROP does not match the crop the model was trained on."
            )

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
            basis=self.feature_basis(),
        )

    def spoilage_scores(self, images: list[np.ndarray]) -> np.ndarray:
        """P(Semi-fresh or Rotten) for each image, summed over every produce class."""
        if self.bundle is None:
            raise RuntimeError("No classifier artifact is loaded.")
        model = self.bundle["model"]
        spoiled = np.array([not str(label).endswith("|Fresh") for label in model.classes_])
        values = model.predict_proba(extract_feature_batch(images, self.settings))
        return values[:, spoiled].sum(axis=1)

    def feature_basis(self) -> str:
        mode = self.settings.feature_mode
        descriptions = []
        if mode in {"classical", "hybrid"}:
            descriptions.append("HSV color histograms, LBP texture and HOG gradients")
        if mode in {"dino", "hybrid"}:
            descriptions.append(f"frozen visual features from {self.settings.dino_model}")
        basis = "A calibrated SVM classifies " + " together with ".join(descriptions) + "."
        if mode == "hybrid" and self.bundle:
            weight = self.bundle.get("tuning_parameters", {}).get("classical_weight", 1)
            basis += (
                f" After scaling, classical features have weight {weight:g} and deep features 1."
            )
        return basis
