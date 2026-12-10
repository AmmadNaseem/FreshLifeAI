"""Measured decision checks, without inventing feature or pixel attribution."""

from freshlife.application.policy import AssessmentPolicy
from freshlife.domain.models import Assessment, DecisionCheck, DecisionExplanation, Prediction


def quality_check(report: Assessment) -> DecisionCheck:
    quality = report.quality
    if not quality.acceptable:
        detail = "; ".join(quality.issues) or "Image quality did not pass the capture checks."
    elif quality.corrections:
        detail = (
            "The image is usable after correction: "
            + " ".join(quality.corrections)
            + " Each attempt below shows the preprocessing it used."
        )
    else:
        detail = "The image passed the configured sharpness and lighting checks."
    return DecisionCheck(
        id="image_quality", title="Image quality", passed=quality.acceptable, detail=detail
    )


def prediction_checks(
    prediction: Prediction, policy: AssessmentPolicy, prefix: str
) -> list[DecisionCheck]:
    name = "Original" if prefix == "original" else "Mirrored"
    return [
        DecisionCheck(
            id=f"{prefix}_confidence",
            title=f"{name}-image confidence",
            passed=prediction.confidence >= policy.confidence_threshold,
            detail=f"{name}-image confidence is {prediction.confidence:.1%}; "
            f"at least {policy.confidence_threshold:.1%} is required.",
        ),
        DecisionCheck(
            id=f"{prefix}_margin",
            title=f"{name}-image separation from runner-up",
            passed=prediction.margin >= policy.margin_threshold,
            detail=f"The {name.lower()} prediction leads its runner-up by "
            f"{prediction.margin * 100:.1f} percentage points; "
            f"at least {policy.margin_threshold * 100:.1f} are required.",
        ),
    ]


def mirrored_checks(
    original: Prediction, mirrored: Prediction | None, policy: AssessmentPolicy
) -> list[DecisionCheck]:
    if mirrored is None:
        return [
            DecisionCheck(
                id="mirror_available",
                title="Mirrored-image prediction",
                passed=False,
                detail="A second prediction was unavailable for the mirrored image.",
            )
        ]
    return [
        DecisionCheck(
            id="mirror_agreement",
            title="Agreement after horizontal mirroring",
            passed=(original.produce, original.freshness) == (mirrored.produce, mirrored.freshness),
            detail=f"Original: {original.produce}, {original.freshness}. "
            f"Mirrored: {mirrored.produce}, {mirrored.freshness}. "
            "A horizontal flip should keep the predicted category unchanged.",
        ),
        *prediction_checks(mirrored, policy, "mirrored"),
    ]


def decision_explanation(
    report: Assessment, checks: list[DecisionCheck], mirrored: Prediction | None
) -> DecisionExplanation:
    failed = [check.detail for check in checks if not check.passed]
    if report.status == "verified":
        summary = "This prediction passed all configured verification checks."
        next_step = "Review the predicted category and general storage guidance below."
    elif report.status == "model_unavailable":
        summary = "The image was checked, but no trained classifier was available."
        next_step = "Connect to a backend with a trained model loaded, then retry."
    else:
        summary = " ".join(failed) or "This assessment could not be verified."
        next_step = (
            "Retake the photo following the image-quality feedback."
            if report.status == "retake"
            else "Take another view of the same item against a plain background, with its whole "
            "surface visible. The model needs a more consistent result before giving guidance."
        )
    return DecisionExplanation(
        summary=summary, next_step=next_step, checks=checks, mirrored_prediction=mirrored
    )
