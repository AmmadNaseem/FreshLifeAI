"""Use-case settings owned by the application layer, filled in by the composition root."""

from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class AssessmentPolicy:
    model_mode: str
    confidence_threshold: float
    margin_threshold: float
    max_attempts: int
    verify_flip: bool = True
