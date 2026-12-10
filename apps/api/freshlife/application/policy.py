"""Use-case settings owned by the application layer, filled in by the composition root."""

from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class AssessmentPolicy:
    model_mode: str
    confidence_threshold: float
    margin_threshold: float
    max_attempts: int
    # Sharpening the agent may use, from FRESHLIFE_SHARPEN_METHODS.
    sharpen_methods: tuple[str, ...]
    verify_flip: bool = True
