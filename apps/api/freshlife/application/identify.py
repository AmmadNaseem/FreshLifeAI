"""Identify an item outside the trained classes: CLIP over an open produce vocabulary,
cross-checked with a vision language model. The result is labelled Estimated and is
never verified; on disagreement or low confidence the agent abstains."""

import logging
from dataclasses import dataclass

import numpy as np

from freshlife.domain.models import (
    EstimateCandidate,
    Freshness,
    ProduceEstimate,
    VisionReport,
)
from freshlife.domain.ports import ProduceNamer, VisionDescriber

logger = logging.getLogger(__name__)

ORDER: dict[Freshness, int] = {"Fresh": 0, "Semi-fresh": 1, "Rotten": 2}


@dataclass(frozen=True, slots=True)
class EstimatePolicy:
    # A vision-model name must be among CLIP's first top_k names to count as agreement.
    top_k: int
    vision_min_confidence: float
    clip_min_probability: float


def _vision(describer: VisionDescriber | None, image: np.ndarray) -> VisionReport | None:
    if describer is None:
        return None
    try:
        return describer.describe(image)
    except Exception:
        logger.exception("vision_describer_failed provider=%s", describer.name)
        return None


def _freshness(clip: Freshness | None, vision: Freshness) -> tuple[Freshness | None, str]:
    """Agreeing sources give that level; neighbouring levels give the more spoiled one
    (the cautious reading); Fresh against Rotten gives no freshness."""
    if clip is None or clip == vision:
        return vision, ""
    if abs(ORDER[clip] - ORDER[vision]) == 1:
        worse = clip if ORDER[clip] > ORDER[vision] else vision
        return worse, (
            f"CLIP suggests {clip} and the vision model {vision}; the more cautious "
            f"{worse} is shown."
        )
    return None, f"CLIP suggests {clip} but the vision model {vision}, so no freshness is given."


def estimate(
    namer: ProduceNamer | None,
    describer: VisionDescriber | None,
    image: np.ndarray,
    policy: EstimatePolicy,
) -> ProduceEstimate:
    candidates: list[EstimateCandidate] = []
    if namer is not None:
        try:
            candidates = namer.rank(image)[: policy.top_k]
        except Exception:
            logger.exception("produce_namer_failed")
    vision = _vision(describer, image)
    shown = list(candidates)
    model = None
    if describer is not None and vision is not None:
        model = vision.model or describer.name
    if vision is not None:
        shown.append(
            EstimateCandidate(
                name=vision.name,
                freshness=vision.freshness,
                probability=vision.confidence,
                source="vision_llm",
            )
        )

    def abstain(agreement, reason: str) -> ProduceEstimate:
        return ProduceEstimate(
            abstained=True,
            agreement=agreement,
            reason=reason,
            evidence=vision.evidence if vision else [],
            candidates=shown,
            vision_model=model,
        )

    if vision is None:
        if not candidates:
            return abstain("none", "Neither CLIP nor the vision model could name the item.")
        return abstain(
            "single_source",
            "The vision model is unavailable, so CLIP's guesses cannot be cross-checked.",
        )
    if not vision.is_produce:
        return abstain("disagree", "The vision model does not see a fruit or vegetable.")
    if vision.confidence < policy.vision_min_confidence:
        return abstain(
            "single_source" if not candidates else "disagree",
            f"The vision model is only {vision.confidence:.0%} sure it is {vision.name}.",
        )
    name = namer.canonical(vision.name) if namer is not None else None
    match = next((item for item in candidates if item.name == name), None)
    if namer is not None and candidates:
        if match is None or match.probability < policy.clip_min_probability:
            listed = ", ".join(item.name for item in candidates)
            return abstain(
                "disagree",
                f"The vision model says {vision.name}, but CLIP's best matches are {listed}.",
            )
    freshness, note = _freshness(match.freshness if match else None, vision.freshness)
    agreement = "single_source" if match is None else "agree" if not note else "name_only"
    display = (name or vision.name).strip()
    reason = (
        f"CLIP and the vision model both identify {display}."
        if match is not None
        else f"The vision model identifies {display}; CLIP was unavailable to confirm it."
    )
    return ProduceEstimate(
        abstained=False,
        name=display[:1].upper() + display[1:],
        freshness=freshness,
        confidence=vision.confidence,
        agreement=agreement,
        reason=" ".join(filter(None, [reason, note])),
        evidence=vision.evidence,
        candidates=shown,
        vision_model=model,
        trained_class=namer.trained_class(display) if namer is not None else None,
    )
