"""A/B test of the model input: the DINO processor's centre square vs a square around
the produce (FRESHLIFE_MODEL_INPUT_CROP).

Both modes see the same photos, a per-class sample (command-line sizes) of the
comparison benchmark's train / validation / test split. For each mode:

1. Features for every photo (rule-preprocessed, exactly like the classifier's input).
2. The configured classifier (scaled SVM with sigmoid calibration) is trained on the
   train photos and scored on the test photos: accuracy, and how many it accepts with
   the configured confidence and margin thresholds.
3. The open-set check: class means and a shared Ledoit-Wolf covariance fitted on the
   train photos, the threshold set so FRESHLIFE_OPEN_SET_TARGET_ACCEPT of validation
   photos stay supported, then reported on test photos and on photos of other produce.

Nothing in .env or the deployed artifacts changes. The produce-crop classifier and
open-set statistics are written under --output, so they can be adopted after review.

Usage:
  python -m freshlife.ml.crop_experiment --features artifacts/comparison-dinov2-small \\
      --unknown artifacts/open_set/unknown
"""

import argparse
import json
from collections import defaultdict
from pathlib import Path

import joblib
import numpy as np
from sklearn.calibration import CalibratedClassifierCV
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

from freshlife.core.config import ROOT, Settings, load_settings
from freshlife.infrastructure.vision.features import dino_embeddings, extract_feature_batch
from freshlife.infrastructure.vision.open_set import fit_mahalanobis, mahalanobis
from freshlife.infrastructure.vision.processing import produce_square
from freshlife.ml.open_set import folder_images, prepared

MODES = ("centre", "produce")


def resolve(path: Path) -> Path:
    return path if path.is_absolute() else ROOT / path


def sample_split(rows, indices, per_class: int, seed: int) -> list[int]:
    """Up to per_class photos of every label, drawn reproducibly."""
    rng = np.random.default_rng(seed)
    by_label = defaultdict(list)
    for index in indices:
        by_label[rows[index]["label"]].append(int(index))
    chosen = []
    for _, members in sorted(by_label.items()):
        chosen += sorted(rng.choice(members, size=min(per_class, len(members)), replace=False))
    return [int(index) for index in chosen]


def load(paths: list[Path], settings: Settings) -> tuple[list[np.ndarray], list[int]]:
    images, kept = [], []
    for position, path in enumerate(paths):
        try:
            images.append(prepared(path, settings))
            kept.append(position)
        except ValueError as error:
            print(f"skipped {path}: {error}", flush=True)
    return images, kept


def accepted(probabilities: np.ndarray, settings: Settings) -> np.ndarray:
    ranked = np.sort(probabilities, axis=1)
    return (ranked[:, -1] >= settings.confidence_threshold) & (
        ranked[:, -1] - ranked[:, -2] >= settings.margin_threshold
    )


def classifier(settings: Settings, folds: int):
    estimator = make_pipeline(StandardScaler(), SVC(C=settings.svm_c, class_weight="balanced"))
    return CalibratedClassifierCV(estimator, cv=folds, method="sigmoid", ensemble=True)


def run_mode(mode: str, data: dict, settings: Settings, output: Path) -> dict:
    settings = settings.model_copy(update={"model_input_crop": mode})
    print(
        f"[{mode}] features for {sum(len(v) for v in data['images'].values())} photos", flush=True
    )
    features = {
        name: extract_feature_batch(images, settings) for name, images in data["images"].items()
    }
    model = classifier(settings, settings.cv_folds)
    model.fit(features["train"], data["labels"]["train"])
    probabilities = model.predict_proba(features["test"])
    predicted = model.classes_[probabilities.argmax(axis=1)]
    truth = data["labels"]["test"]
    keep = accepted(probabilities, settings)

    embeddings = (
        features
        if settings.feature_mode == "dino"
        else {name: dino_embeddings(images, settings) for name, images in data["images"].items()}
    )
    unknown = dino_embeddings(data["unknown"], settings) if data["unknown"] else None
    stats = fit_mahalanobis(embeddings["train"], data["labels"]["train"])

    def distances(values):
        return mahalanobis(values, stats["means"], stats["precision"])

    threshold = float(
        np.quantile(distances(embeddings["validation"]), settings.open_set_target_accept)
    )
    test_distance = distances(embeddings["test"])
    report = {
        "mode": mode,
        "accuracy": round(float((predicted == truth).mean()), 4),
        "coverage": round(float(keep.mean()), 4),
        "accepted_accuracy": (
            round(float((predicted[keep] == truth[keep]).mean()), 4) if keep.any() else None
        ),
        "per_produce_accuracy": {
            produce: round(float((predicted[mask] == truth[mask]).mean()), 4)
            for produce in sorted({label.split("|")[0] for label in truth})
            if (mask := np.char.startswith(truth.astype(str), produce + "|")).any()
        },
        "ood_threshold": round(threshold, 2),
        "test_kept_supported": round(float((test_distance <= threshold).mean()), 4),
        "unknown_detected": (
            round(float((distances(unknown) > threshold).mean()), 4)
            if unknown is not None
            else None
        ),
    }
    if mode == "produce":
        output.mkdir(parents=True, exist_ok=True)
        joblib.dump(
            {
                "model": model,
                "feature_mode": settings.feature_mode,
                "image_size": settings.image_size,
                "dino_model": settings.dino_model,
                "dino_revision": settings.dino_revision,
                "model_input_crop": mode,
                "trained_on": "crop_experiment sample",
            },
            output / "classifier-produce.joblib",
        )
        np.savez_compressed(
            output / "open_set_stats-produce.npz",
            **stats,
            dino_model=np.array(settings.dino_model),
            dino_revision=np.array(settings.dino_revision),
            model_input_crop=np.array(mode),
            train_images=np.array(len(data["images"]["train"])),
        )
    print(json.dumps(report, indent=2), flush=True)
    return report


def gather(features: Path, unknown: Path | None, sizes: dict, settings: Settings) -> dict:
    manifest = json.loads((features / "manifest.json").read_text(encoding="utf-8"))
    rows = manifest["rows"]
    data = {"images": {}, "labels": {}, "paths": {}}
    for name, per_class in sizes.items():
        indices = sample_split(rows, manifest["split"][name], per_class, settings.seed)
        paths = [settings.dataset_path / rows[index]["path"] for index in indices]
        images, kept = load(paths, settings)
        data["images"][name] = images
        data["labels"][name] = np.array([rows[indices[i]]["label"] for i in kept])
        data["paths"][name] = [paths[i] for i in kept]
    unknown_paths = [path for path, _ in folder_images(unknown)]
    data["unknown"], _ = load(unknown_paths, settings)
    data["produce_found"] = {
        name: round(float(np.mean([produce_square(i, settings)[1] for i in images])), 4)
        for name, images in [*data["images"].items(), ("unknown", data["unknown"])]
        if images
    }
    return data


def markdown(reports: list[dict], data: dict) -> str:
    keys = [
        ("accuracy", "Test accuracy"),
        ("coverage", "Accepted (confidence + margin)"),
        ("accepted_accuracy", "Accuracy on accepted"),
        ("ood_threshold", "Open-set threshold"),
        ("test_kept_supported", "Test photos kept as supported"),
        ("unknown_detected", "Other produce detected"),
    ]
    lines = [
        "# Model input crop: centre square vs produce square",
        "",
        "| Metric | " + " | ".join(report["mode"] for report in reports) + " |",
        "|---|" + "---|" * len(reports),
    ]
    for key, title in keys:
        lines.append(f"| {title} | " + " | ".join(str(r[key]) for r in reports) + " |")
    lines += ["", "Produce found on a plain background (else the whole photo, padded):", ""]
    lines += [f"- {name}: {share:.1%}" for name, share in data["produce_found"].items()]
    lines += ["", "Per produce (test accuracy):", ""]
    for produce in reports[0]["per_produce_accuracy"]:
        values = " / ".join(str(r["per_produce_accuracy"].get(produce)) for r in reports)
        lines.append(f"- {produce}: {values}")
    return "\n".join(lines) + "\n"


def run(features: Path, unknown: Path | None, sizes: dict, output: Path) -> list[dict]:
    settings = load_settings()
    data = gather(resolve(features), resolve(unknown) if unknown else None, sizes, settings)
    reports = [run_mode(mode, data, settings, resolve(output)) for mode in MODES]
    resolve(output).mkdir(parents=True, exist_ok=True)
    (resolve(output) / "report.json").write_text(
        json.dumps(
            {"sizes": sizes, "produce_found": data["produce_found"], "modes": reports}, indent=2
        ),
        encoding="utf-8",
    )
    (resolve(output) / "report.md").write_text(markdown(reports, data), encoding="utf-8")
    return reports


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--features", type=Path, required=True, help="Comparison directory")
    parser.add_argument("--unknown", type=Path, help="Folders of produce outside the classes")
    parser.add_argument("--train-per-class", type=int, default=120)
    parser.add_argument("--validation-per-class", type=int, default=40)
    parser.add_argument("--test-per-class", type=int, default=60)
    parser.add_argument("--output", type=Path, default=Path("artifacts/crop_experiment"))
    args = parser.parse_args()
    sizes = {
        "train": args.train_per_class,
        "validation": args.validation_per_class,
        "test": args.test_per_class,
    }
    run(args.features, args.unknown, sizes, args.output)
    print((resolve(args.output) / "report.md").read_text(encoding="utf-8"))


if __name__ == "__main__":
    main()
