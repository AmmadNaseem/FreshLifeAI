from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field


class ImageQuality(BaseModel):
    blur_score: float
    brightness: float
    noise: float
    acceptable: bool
    issues: list[str] = Field(default_factory=list)


class ProduceCheck(BaseModel):
    is_produce: bool
    score: float = Field(ge=0, le=1)
    label: str


class AnalysisPlan(BaseModel):
    denoise: bool = False
    enhance_contrast: bool = False
    reason: str
    provider: str = "rules"


class Prediction(BaseModel):
    produce: str
    freshness: Literal["Fresh", "Semi-fresh", "Rotten"]
    confidence: float = Field(ge=0, le=1)
    margin: float = Field(ge=0, le=1)
    alternatives: dict[str, float]
    basis: str | None = None


class DecisionCheck(BaseModel):
    id: str
    title: str
    passed: bool
    detail: str


class DecisionExplanation(BaseModel):
    summary: str
    next_step: str
    checks: list[DecisionCheck]
    mirrored_prediction: Prediction | None = None


class StorageGuidance(BaseModel):
    advice: str
    source: str
    source_url: str


class Assessment(BaseModel):
    id: str
    created_at: datetime
    status: Literal["verified", "uncertain", "retake", "model_unavailable"]
    quality: ImageQuality
    plan: AnalysisPlan | None = None
    prediction: Prediction | None = None
    indicators: dict[str, float] = Field(default_factory=dict)
    storage: StorageGuidance | None = None
    stages: list[str] = Field(default_factory=list)
    notes: list[str] = Field(default_factory=list)
    model_mode: str
    explanation: DecisionExplanation | None = None


class Comparison(BaseModel):
    first: Assessment
    second: Assessment
    preferred: Literal["first", "second", "tie", "incomparable"]
    reason: str


class InspectionVisuals(BaseModel):
    """Rendered previews of a preprocessed image; internal to the inspection use case."""

    visualizations: dict[str, str]
    histogram: dict[str, list[float]]


class Inspection(BaseModel):
    quality: ImageQuality
    plan: AnalysisPlan
    visualizations: dict[str, str]
    histogram: dict[str, list[float]]
    feature_mode: str


class TechniqueOutput(BaseModel):
    id: str
    title: str
    purpose: str
    interpretation: str
    image: str | None = None
    status: Literal["complete", "requires_second_frame", "no_features"] = "complete"
    metrics: dict[str, float] = Field(default_factory=dict)


class CourseLab(BaseModel):
    techniques: list[TechniqueOutput]
    notes: list[str]
