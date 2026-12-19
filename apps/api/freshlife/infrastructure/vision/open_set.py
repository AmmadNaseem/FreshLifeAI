"""Out-of-distribution score: Mahalanobis distance of a DINO embedding from the
nearest training class, with class means and one shared Ledoit-Wolf covariance
(Lee et al., 2018). The statistics are fitted on the training split by
``python -m freshlife.ml.open_set`` and stored at FRESHLIFE_OPEN_SET_STATS_PATH."""

import logging
from threading import Lock

import numpy as np

from freshlife.core.config import Settings
from freshlife.infrastructure.vision.features import dino_embeddings

logger = logging.getLogger(__name__)


def fit_mahalanobis(values: np.ndarray, labels: np.ndarray) -> dict[str, np.ndarray]:
    from sklearn.covariance import LedoitWolf

    classes = np.unique(labels)
    means = np.stack([values[labels == label].mean(axis=0) for label in classes])
    centred = values - means[np.searchsorted(classes, labels)]
    covariance = LedoitWolf().fit(centred).covariance_
    return {
        "classes": classes.astype(str),
        "means": means.astype(np.float64),
        "precision": np.linalg.inv(covariance).astype(np.float64),
    }


def mahalanobis(values: np.ndarray, means: np.ndarray, precision: np.ndarray) -> np.ndarray:
    """Distance of each row of ``values`` to its nearest class mean."""
    values = np.atleast_2d(values)
    differences = values[:, None, :] - means[None, :, :]
    squared = np.einsum("ncd,de,nce->nc", differences, precision, differences)
    return np.sqrt(np.maximum(squared.min(axis=1), 0))


class MahalanobisScorer:
    """OutOfDistributionScorer adapter over the DINO backbone the classifier uses."""

    def __init__(self, settings: Settings):
        self.settings = settings
        self._lock = Lock()
        self._stats: dict[str, np.ndarray] | None = None
        self._missing = False

    def _load(self) -> dict[str, np.ndarray] | None:
        with self._lock:
            if self._stats is None and not self._missing:
                path = self.settings.open_set_stats_path
                if not path.is_file():
                    self._missing = True
                    logger.warning("open_set_stats_missing path=%s; DINO check is off", path)
                    return None
                with np.load(path) as data:
                    stats = {key: data[key] for key in data.files}
                model = str(stats["dino_model"])
                revision = str(stats["dino_revision"])
                if (model, revision) != (self.settings.dino_model, self.settings.dino_revision):
                    raise ValueError(
                        f"{path} was fitted on {model}@{revision}; re-run the open-set "
                        "calibration for the configured DINO model."
                    )
                crop = str(stats["model_input_crop"]) if "model_input_crop" in stats else "centre"
                if crop != self.settings.model_input_crop:
                    raise ValueError(
                        f"{path} was fitted on the {crop} crop; set FRESHLIFE_MODEL_INPUT_CROP "
                        "to match or re-run the calibration."
                    )
                self._stats = stats
        return self._stats

    def distance(self, image: np.ndarray) -> float | None:
        stats = self._load()
        if stats is None:
            return None
        embedding = dino_embeddings([image], self.settings)
        return float(mahalanobis(embedding, stats["means"], stats["precision"])[0])
