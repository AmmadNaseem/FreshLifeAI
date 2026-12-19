"""Explain step: attach a spoilage map to a classified assessment."""

import logging

import numpy as np

from freshlife.domain.models import Prediction, SpoilageMap
from freshlife.domain.ports import SpoilageExplainer

logger = logging.getLogger(__name__)

SPOILAGE_STAGE = "Spoilage map"


def explain_spoilage(
    explainer: SpoilageExplainer | None,
    image: np.ndarray,
    processed: np.ndarray | None,
    prediction: Prediction | None,
) -> SpoilageMap | None:
    """Returns the map, or None when there is nothing to explain.

    The map is supplementary: an adapter failure is logged and never fails the
    assessment it would explain."""
    if explainer is None or prediction is None or processed is None:
        return None
    try:
        return explainer.explain(image, processed, prediction)
    except Exception:
        logger.exception("spoilage map failed; returning the assessment without it")
        return None


def explain_colour(explainer: SpoilageExplainer | None, image: np.ndarray) -> SpoilageMap | None:
    """Colour and texture outlines for an item outside the trained classes."""
    if explainer is None:
        return None
    try:
        return explainer.explain_colour(image)
    except Exception:
        logger.exception("colour spoilage map failed; returning the assessment without it")
        return None
