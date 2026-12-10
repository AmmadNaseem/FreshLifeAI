"""Reproducible, group-separated SVM training and held-out evaluation."""

import argparse
import hashlib
import json
import re
from pathlib import Path

import joblib
import numpy as np
from sklearn.calibration import CalibratedClassifierCV
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
from sklearn.model_selection import StratifiedGroupKFold
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

from freshlife.core.config import Settings, load_settings
from freshlife.infrastructure.agents.planner import rule_plan
from freshlife.infrastructure.vision.features import extract_features
from freshlife.infrastructure.vision.processing import assess_quality, decode_image, preprocess

PRODUCE = (
    "banana",
    "bittermelon",
    "cucumber",
    "eggplant",
    "orange",
    "papaya",
    "pineapple",
    "tomato",
)


def parse_label(folder: str) -> str:
    normalized = folder.lower().replace("_", " ")
    produce = next((item for item in PRODUCE if item in normalized), None)
    if produce is None:
        raise ValueError(f"Unrecognized dataset folder: {folder}")
    freshness = (
        "Semi-fresh" if "semi" in normalized else "Rotten" if "rotten" in normalized else "Fresh"
    )
    return f"{produce.title()}|{freshness}"


def original_group(path: Path) -> str:
    return re.sub(r"^aug_\d+_", "", path.name.lower())


def collect(settings: Settings, max_per_class: int):
    features, labels, groups = [], [], []
    seen: dict[str, str] = {}
    skipped = 0
    rng = np.random.default_rng(settings.seed)
    for folder in sorted(settings.dataset_path.iterdir()):
        if not folder.is_dir():
            continue
        label = parse_label(folder.name)
        paths = sorted(
            p for p in folder.iterdir() if p.suffix.lower() in {".jpg", ".jpeg", ".png", ".webp"}
        )
        rng.shuffle(paths)
        accepted = 0
        for path in paths:
            if max_per_class and accepted >= max_per_class:
                break
            try:
                image = decode_image(path.read_bytes(), settings)
            except ValueError:
                skipped += 1
                continue
            digest = hashlib.sha256(image.tobytes()).hexdigest()
            group = original_group(path)
            if digest in seen:
                # Exact copies are removed across all labels, not just within a folder.
                skipped += 1
                continue
            seen[digest] = group
            quality = assess_quality(image, settings)
            image = preprocess(image, rule_plan(quality, settings), settings)
            features.append(extract_features(image, settings))
            labels.append(label)
            groups.append(group)
            accepted += 1
        print(f"{label}: {accepted} images", flush=True)
    return np.asarray(features), np.asarray(labels), np.asarray(groups), skipped


def train(settings: Settings, max_per_class: int) -> dict:
    x, y, groups, skipped = collect(settings, max_per_class)
    if len(set(y)) != len(PRODUCE) * 3:
        raise ValueError("Training requires all 24 produce/freshness classes.")
    splits = round(1 / settings.test_fraction)
    outer = StratifiedGroupKFold(n_splits=splits, shuffle=True, random_state=settings.seed)
    train_indices, test_indices = next(outer.split(x, y, groups))
    xt, yt, gt = x[train_indices], y[train_indices], groups[train_indices]
    inner = StratifiedGroupKFold(
        n_splits=settings.cv_folds, shuffle=True, random_state=settings.seed
    )
    folds = list(inner.split(xt, yt, gt))
    for fit, calibrate in folds:
        if set(yt[fit]) != set(y) or set(yt[calibrate]) != set(y):
            raise ValueError(
                "Insufficient independent source groups per class; use more training images."
            )
    estimator = make_pipeline(StandardScaler(), SVC(C=settings.svm_c, class_weight="balanced"))
    model = CalibratedClassifierCV(estimator, cv=folds, method="sigmoid", ensemble=True)
    model.fit(xt, yt)
    predicted = model.predict(x[test_indices])
    probabilities = model.predict_proba(x[test_indices])
    ranked = np.sort(probabilities, axis=1)
    accepted = (ranked[:, -1] >= settings.confidence_threshold) & (
        ranked[:, -1] - ranked[:, -2] >= settings.margin_threshold
    )
    report = {
        "feature_mode": settings.feature_mode,
        "sample_limit_per_class": max_per_class,
        "train_images": len(train_indices),
        "test_images": len(test_indices),
        "skipped_images": skipped,
        "accuracy": accuracy_score(y[test_indices], predicted),
        "coverage": float(accepted.mean()),
        "accepted_accuracy": (
            accuracy_score(y[test_indices][accepted], predicted[accepted])
            if accepted.any()
            else None
        ),
        "group_overlap": len(set(gt) & set(groups[test_indices])),
        "classification_report": classification_report(
            y[test_indices], predicted, output_dict=True, zero_division=0
        ),
        "labels": model.classes_.tolist(),
        "confusion_matrix": confusion_matrix(
            y[test_indices], predicted, labels=model.classes_
        ).tolist(),
        "limitations": [
            "Filename-based augmentation grouping cannot detect every transformed duplicate.",
            "Dataset accuracy does not establish food safety or open-set recognition.",
        ],
    }
    settings.model_path.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump(
        {
            "model": model,
            "feature_mode": settings.feature_mode,
            "image_size": settings.image_size,
            "dino_model": settings.dino_model,
            "dino_revision": settings.dino_revision,
            "model_input_crop": settings.model_input_crop,
        },
        settings.model_path,
    )
    settings.model_path.with_suffix(".metrics.json").write_text(
        json.dumps(report, indent=2), encoding="utf-8"
    )
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--max-per-class", type=int, default=0, help="0 uses the full dataset")
    parser.add_argument("--mode", choices=["classical", "dino", "hybrid"], default="classical")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    if args.max_per_class < 0:
        parser.error("--max-per-class must be nonnegative")
    settings = load_settings(feature_mode=args.mode)
    if args.output:
        settings.model_path = args.output.resolve()
    report = train(settings, args.max_per_class)
    print(
        json.dumps(
            {key: report[key] for key in ("accuracy", "coverage", "group_overlap")}, indent=2
        )
    )


if __name__ == "__main__":
    main()
