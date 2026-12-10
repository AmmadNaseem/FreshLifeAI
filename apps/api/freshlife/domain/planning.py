"""Preprocessing variants the agent may try, and how to pick one not yet tried."""

from collections.abc import Sequence

from freshlife.domain.models import AnalysisPlan

# Every bounded preprocessing combination the processor supports.
VARIANTS: tuple[tuple[bool, bool], ...] = (
    (False, False),
    (True, False),
    (False, True),
    (True, True),
)


def variant(plan: AnalysisPlan) -> tuple[bool, bool]:
    return plan.denoise, plan.enhance_contrast


def untried(tried: Sequence[AnalysisPlan]) -> list[tuple[bool, bool]]:
    used = {variant(plan) for plan in tried}
    return [option for option in VARIANTS if option not in used]


def next_untried(
    preferred: AnalysisPlan, tried: Sequence[AnalysisPlan], reason: str
) -> AnalysisPlan | None:
    """Keeps the preferred plan when it is new, otherwise the closest untried variant."""
    remaining = untried(tried)
    if not remaining:
        return None
    if variant(preferred) in remaining:
        return preferred
    wanted = variant(preferred)
    closest = min(
        remaining, key=lambda option: sum(a != b for a, b in zip(option, wanted, strict=True))
    )
    return preferred.model_copy(
        update={"denoise": closest[0], "enhance_contrast": closest[1], "reason": reason}
    )
