"""Use-case settings owned by the application layer, filled in by the composition root."""

from dataclasses import dataclass
from typing import Literal


@dataclass(frozen=True, slots=True)
class AssessmentPolicy:
    model_mode: str
    confidence_threshold: float
    margin_threshold: float
    max_attempts: int
    # Sharpening the agent may use, from FRESHLIFE_SHARPEN_METHODS.
    sharpen_methods: tuple[str, ...]
    # recovery: re-plan only when the photo needs recovery (blur or bad exposure);
    # always: re-plan after any uncertain result.
    retry_scope: Literal["recovery", "always"]
    # A Fresh result is not verified when more of the item than this looks
    # discoloured on the spoilage map (percent of the produce area).
    fresh_max_discoloured_percent: float
    verify_flip: bool = True
