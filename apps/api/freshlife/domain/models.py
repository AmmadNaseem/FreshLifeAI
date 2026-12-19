from datetime import datetime
from typing import Any, Literal

from pydantic import BaseModel, Field

SharpenMethod = Literal["none", "unsharp_mask", "wiener", "richardson_lucy"]
ExposureCorrection = Literal["none", "brighten", "darken"]


class ImageQuality(BaseModel):
    """Capture measurements, taken on the produce foreground when it can be separated.

    ``acceptable`` is False only for problems no preprocessing can fix (``issues``).
    Recoverable problems are flagged and listed in ``corrections``; the agent plans
    sharpening or exposure correction for them."""

    blur_score: float
    brightness: float
    noise: float
    acceptable: bool
    issues: list[str] = Field(default_factory=list)
    # 0 (sharp) to 1 (fully blurred), Crete-Roffet no-reference blur measure.
    blur_effect: float | None = None
    # Whole-frame brightness, background included; drives the contrast rule.
    scene_brightness: float | None = None
    blurred: bool = False
    underexposed: bool = False
    overexposed: bool = False
    corrections: list[str] = Field(default_factory=list)
    measured_on: Literal["foreground", "whole_image"] = "whole_image"

    @property
    def needs_recovery(self) -> bool:
        return self.blurred or self.underexposed or self.overexposed


class ProduceCheck(BaseModel):
    is_produce: bool
    score: float = Field(ge=0, le=1)
    label: str


Freshness = Literal["Fresh", "Semi-fresh", "Rotten"]


class SupportScore(BaseModel):
    """CLIP probability that the photo shows one of the trained produce kinds rather
    than other produce."""

    score: float = Field(ge=0, le=1)
    label: str


class OpenSetCheck(BaseModel):
    """Is the item one the trained classifier knows? Two independent signals."""

    supported: bool
    rule: Literal["either", "both", "clip", "ood"]
    clip_score: float | None = Field(default=None, ge=0, le=1)
    clip_label: str | None = None
    clip_threshold: float | None = None
    # Mahalanobis distance of the DINO embedding from the nearest training class.
    ood_distance: float | None = None
    ood_threshold: float | None = None
    reasons: list[str] = Field(default_factory=list)


class EstimateCandidate(BaseModel):
    name: str
    freshness: Freshness | None = None
    probability: float = Field(ge=0, le=1)
    source: Literal["clip", "vision_llm"]


class VisionReport(BaseModel):
    """What a vision language model reports about the photo (structured output)."""

    is_produce: bool
    name: str
    freshness: Freshness
    confidence: float = Field(ge=0, le=1)
    evidence: list[str] = Field(default_factory=list)
    # Which provider and model answered (set by the adapter, not by the model).
    model: str | None = None


ESTIMATE_LABEL = "Estimated (outside the trained model)"


class ProduceEstimate(BaseModel):
    """Name and freshness of an item outside the trained classes. Never verified."""

    label: str = ESTIMATE_LABEL
    abstained: bool
    name: str | None = None
    freshness: Freshness | None = None
    confidence: float | None = Field(default=None, ge=0, le=1)
    agreement: Literal["agree", "name_only", "disagree", "single_source", "none"]
    reason: str
    evidence: list[str] = Field(default_factory=list)
    candidates: list[EstimateCandidate] = Field(default_factory=list)
    vision_model: str | None = None
    # Set when the estimated name is one of the trained classes.
    trained_class: str | None = None


class AnalysisPlan(BaseModel):
    denoise: bool = False
    enhance_contrast: bool = False
    sharpen: SharpenMethod = "none"
    exposure: ExposureCorrection = "none"
    reason: str
    provider: str = "rules"


class Prediction(BaseModel):
    produce: str
    freshness: Freshness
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


class Citation(BaseModel):
    id: str
    title: str
    url: str


class ShelfLife(BaseModel):
    place: str
    duration: str
    note: str | None = None
    source: str


class TemperatureRange(BaseModel):
    min_c: float
    max_c: float
    humidity: str | None = None
    note: str | None = None
    source: str


class SourcedNote(BaseModel):
    note: str
    source: str


class FoodKeeperEntry(BaseModel):
    id: int
    name: str
    category: str


class ProduceFacts(BaseModel):
    """One knowledge-base entry: every value names the source it was copied from."""

    produce: str
    foodkeeper: FoodKeeperEntry | None = None
    storage_location: str
    shelf_life: list[ShelfLife]
    ideal_temperature: TemperatureRange | None = None
    ethylene: SourcedNote | None = None
    keep_apart: SourcedNote | None = None


AdviceAction = Literal["store", "use_soon", "discard"]


class FreshnessRule(BaseModel):
    action: AdviceAction
    guidance: str


class KnowledgeEntry(BaseModel):
    """Everything the knowledge base knows that applies to one produce class."""

    version: str
    facts: ProduceFacts
    freshness: dict[str, FreshnessRule]
    rotten_safety: list[str]
    rotten_safety_source: str
    citations: dict[str, Citation]


class RetrievedPassage(BaseModel):
    """A knowledge passage returned by retrieval, with its structured facts."""

    id: str
    source: str
    title: str
    text: str
    score: float
    facts: dict[str, Any] = Field(default_factory=dict)


class GeneralKnowledge(BaseModel):
    """Knowledge-base rules that apply to any produce, for items it has no entry for."""

    version: str
    freshness: dict[str, FreshnessRule]
    rotten_safety: list[str]
    rotten_safety_source: str
    general: list[SourcedNote]
    citations: dict[str, Citation]


class StorageGuidance(BaseModel):
    # Original fields, kept for older clients: advice is the readable summary.
    advice: str
    source: str
    source_url: str
    # Item- and freshness-specific facts from the versioned knowledge base.
    produce: str | None = None
    freshness: str | None = None
    action: AdviceAction | None = None
    freshness_guidance: str | None = None
    location: str | None = None
    shelf_life: list[ShelfLife] = Field(default_factory=list)
    ideal_temperature: str | None = None
    ethylene: str | None = None
    keep_apart: str | None = None
    safety: list[str] = Field(default_factory=list)
    citations: list[Citation] = Field(default_factory=list)
    phrased_by: str = "template"
    knowledge_version: str | None = None
    # direct: knowledge-base lookup for a trained class. retrieved: RAG over the
    # indexed sources. general: nothing relevant was retrieved.
    grounding: Literal["direct", "retrieved", "general"] = "direct"
    matched: list[str] = Field(default_factory=list)


class AgentStep(BaseModel):
    """One pass of the agent's plan, preprocess, classify and verify loop."""

    attempt: int = Field(ge=1)
    plan: AnalysisPlan
    prediction: Prediction | None = None
    # outside_trained_classes: the open-set check sent the item to the estimate branch.
    outcome: Literal["verified", "uncertain", "model_unavailable", "outside_trained_classes"]
    failed_checks: list[str] = Field(default_factory=list)
    selected: bool = False
    # Quality re-measured on the preprocessed image.
    quality_after: ImageQuality | None = None


class SpoilageRegion(BaseModel):
    """A discoloured area; box coordinates are fractions of the overlay size."""

    x: float = Field(ge=0, le=1)
    y: float = Field(ge=0, le=1)
    width: float = Field(ge=0, le=1)
    height: float = Field(ge=0, le=1)
    area_percent: float = Field(ge=0, le=100)
    model_evidence: float = Field(ge=0, le=1)


class SpoilageMap(BaseModel):
    """Where the classifier finds spoilage evidence, and how much area looks discoloured."""

    method: str
    target: str
    overlay: str
    width: int
    height: int
    baseline_score: float = Field(ge=0, le=1)
    peak_evidence: float = Field(ge=0, le=1)
    affected_area_percent: float | None = Field(default=None, ge=0, le=100)
    regions: list[SpoilageRegion] = Field(default_factory=list)
    legend: str
    notes: list[str] = Field(default_factory=list)


class Assessment(BaseModel):
    id: str
    created_at: datetime
    status: Literal["verified", "estimated", "uncertain", "retake", "model_unavailable"]
    quality: ImageQuality
    plan: AnalysisPlan | None = None
    prediction: Prediction | None = None
    indicators: dict[str, float] = Field(default_factory=dict)
    storage: StorageGuidance | None = None
    stages: list[str] = Field(default_factory=list)
    notes: list[str] = Field(default_factory=list)
    model_mode: str
    explanation: DecisionExplanation | None = None
    spoilage_map: SpoilageMap | None = None
    agent_trace: list[AgentStep] = Field(default_factory=list)
    # Open-set check, and the estimate for items outside the trained classes.
    open_set: OpenSetCheck | None = None
    estimate: ProduceEstimate | None = None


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
