"""Preprocessing variants the agent may try, and how to pick one not yet tried."""

from collections.abc import Sequence
from itertools import product
from typing import get_args

from freshlife.domain.models import AnalysisPlan, ExposureCorrection, SharpenMethod

Variant = tuple[bool, bool, str, str]
FIELDS = ("denoise", "enhance_contrast", "sharpen", "exposure")
SHARPEN_METHODS: tuple[str, ...] = get_args(SharpenMethod)
EXPOSURE_CORRECTIONS: tuple[str, ...] = get_args(ExposureCorrection)


def variants(sharpen_methods: Sequence[str] = SHARPEN_METHODS) -> list[Variant]:
    """Every bounded combination, ordered so ties prefer the cheapest change: denoise,
    then contrast, then sharpening, then exposure. ``none`` is always allowed."""
    sharpen = ["none", *(method for method in sharpen_methods if method != "none")]
    return [
        (denoise, contrast, method, exposure)
        for exposure, method, contrast, denoise in product(
            EXPOSURE_CORRECTIONS, sharpen, (False, True), (False, True)
        )
    ]


def variant(plan: AnalysisPlan) -> Variant:
    return plan.denoise, plan.enhance_contrast, plan.sharpen, plan.exposure


def untried(
    tried: Sequence[AnalysisPlan], sharpen_methods: Sequence[str] = SHARPEN_METHODS
) -> list[Variant]:
    used = {variant(plan) for plan in tried}
    return [option for option in variants(sharpen_methods) if option not in used]


def next_untried(
    preferred: AnalysisPlan,
    tried: Sequence[AnalysisPlan],
    reason: str,
    sharpen_methods: Sequence[str] = SHARPEN_METHODS,
) -> AnalysisPlan | None:
    """Keeps the preferred plan when it is new and allowed, otherwise the closest
    untried variant (fewest changed operations, cheapest change first)."""
    remaining = untried(tried, sharpen_methods)
    if not remaining:
        return None
    wanted = variant(preferred)
    if wanted in remaining:
        return preferred
    closest = min(
        remaining, key=lambda option: sum(a != b for a, b in zip(option, wanted, strict=True))
    )
    return preferred.model_copy(update=dict(zip(FIELDS, closest, strict=True)) | {"reason": reason})
