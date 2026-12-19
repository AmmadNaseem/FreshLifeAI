"""Open-set check: does the photo show one of the produce kinds the classifier was
trained on? A closed-set SVM always answers with a trained class (an apple becomes a
tomato), so two independent signals decide before its answer is trusted:

- CLIP: zero-shot probability of the trained produce names against other produce.
- DINO: Mahalanobis distance of the image embedding from the nearest training class.

Thresholds and the combination rule come from FRESHLIFE_OPEN_SET_* in .env, chosen
with ``python -m freshlife.ml.open_set`` on held-out and non-supported photos.
"""

import logging
from dataclasses import dataclass
from typing import Literal

import numpy as np

from freshlife.domain.models import OpenSetCheck, SupportScore
from freshlife.domain.ports import OutOfDistributionScorer, SupportedProduceScorer

logger = logging.getLogger(__name__)

OpenSetRule = Literal["either", "both", "clip", "ood"]


@dataclass(frozen=True, slots=True)
class OpenSetPolicy:
    rule: OpenSetRule
    clip_threshold: float
    ood_threshold: float


def _clip(scorer: SupportedProduceScorer | None, image: np.ndarray) -> SupportScore | None:
    if scorer is None:
        return None
    try:
        return scorer.supported_score(image)
    except Exception:
        logger.exception("open_set_clip_failed; deciding without it")
        return None


def _distance(scorer: OutOfDistributionScorer | None, image: np.ndarray) -> float | None:
    if scorer is None:
        return None
    try:
        return scorer.distance(image)
    except Exception:
        logger.exception("open_set_ood_failed; deciding without it")
        return None


def decide(
    clip: SupportScore | None, distance: float | None, policy: OpenSetPolicy
) -> OpenSetCheck:
    """Unknown when the configured signals say so. A missing signal never counts as
    unknown, so with both missing the item is treated as supported."""
    clip_unknown = clip is not None and clip.score < policy.clip_threshold
    ood_unknown = distance is not None and distance > policy.ood_threshold
    if policy.rule == "clip":
        unknown = clip_unknown
    elif policy.rule == "ood":
        unknown = ood_unknown
    elif policy.rule == "either":
        unknown = clip_unknown or ood_unknown
    else:  # both, falling back to whichever signal is available
        signals = [
            flag
            for flag, value in ((clip_unknown, clip), (ood_unknown, distance))
            if value is not None
        ]
        unknown = bool(signals) and all(signals)
    reasons = []
    if clip is not None:
        reasons.append(
            f"CLIP gives {clip.score:.0%} to the trained produce kinds "
            f"(needs {policy.clip_threshold:.0%}); closest prompt: {clip.label}."
        )
    if distance is not None:
        relation = "above" if ood_unknown else "within"
        reasons.append(
            f"Feature distance from the training photos is {distance:.1f}, {relation} "
            f"the limit of {policy.ood_threshold:.1f}."
        )
    if clip is None and distance is None:
        reasons.append("No open-set signal was available, so the trained model is used.")
    return OpenSetCheck(
        supported=not unknown,
        rule=policy.rule,
        clip_score=None if clip is None else clip.score,
        clip_label=None if clip is None else clip.label,
        clip_threshold=None if clip is None else policy.clip_threshold,
        ood_distance=distance,
        ood_threshold=None if distance is None else policy.ood_threshold,
        reasons=reasons,
    )


def check_open_set(
    scorer: SupportedProduceScorer | None,
    ood: OutOfDistributionScorer | None,
    image: np.ndarray,
    policy: OpenSetPolicy,
) -> OpenSetCheck:
    result = decide(_clip(scorer, image), _distance(ood, image), policy)
    logger.info(
        "open_set supported=%s clip=%s ood=%s",
        result.supported,
        result.clip_score,
        result.ood_distance,
    )
    return result
