"""Resumable, full-dataset comparison with group-disjoint train/validation/test sets."""

import argparse
import hashlib
import json
import time
from pathlib import Path

import cv2
import joblib
import numpy as np
from sklearn.calibration import CalibratedClassifierCV
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix, f1_score
from sklearn.model_selection import StratifiedGroupKFold
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

from freshlife.core.config import ROOT, load_settings
from freshlife.infrastructure.agents.planner import rule_plan
from freshlife.infrastructure.vision.features import load_dino
from freshlife.infrastructure.vision.processing import (
    assess_quality,
    classical_features,
    decode_image,
    preprocess,
)
from freshlife.ml.training import PRODUCE, original_group, parse_label

DIRECTORY = ROOT / "artifacts/comparison"


def save_json(path: Path, value) -> None:
    temporary = path.with_suffix(path.suffix + ".tmp")
    temporary.write_text(json.dumps(value, indent=2), encoding="utf-8")
    # Windows readers and virus scanners can briefly hold a destination without delete sharing.
    for attempt in range(6):
        try:
            temporary.replace(path)
            return
        except PermissionError:
            if attempt == 5:
                raise
            time.sleep(0.05 * 2**attempt)


def shared_split(labels, groups, settings):
    count = round(1 / settings.test_fraction)
    if count < 3:
        raise ValueError("Comparison requires at least three folds for train/validation/test.")
    splitter = StratifiedGroupKFold(n_splits=count, shuffle=True, random_state=settings.seed)
    folds = list(splitter.split(np.zeros(len(labels)), labels, groups))
    test = folds[0][1]
    validation = folds[1][1]
    train = np.setdiff1d(np.arange(len(labels)), np.concatenate([test, validation]))
    for indices in (train, validation, test):
        if set(labels[indices]) != set(labels):
            raise ValueError(
                "Each split must contain all classes; more independent groups are needed."
            )
    group_sets = [set(groups[indices]) for indices in (train, validation, test)]
    if any(group_sets[a] & group_sets[b] for a, b in [(0, 1), (0, 2), (1, 2)]):
        raise ValueError("Source-group leakage detected.")
    return {"train": train.tolist(), "validation": validation.tolist(), "test": test.tolist()}


def prepare(settings):
    DIRECTORY.mkdir(parents=True, exist_ok=True)
    manifest_path = DIRECTORY / "manifest.json"
    if manifest_path.exists():
        manifest = json.loads(manifest_path.read_text())
        if manifest["settings"] != feature_settings(settings):
            raise ValueError("Cached feature settings differ. Use a separate comparison directory.")
        if manifest.get("split_count", 5) != round(1 / settings.test_fraction):
            raise ValueError("Cached split fraction differs from the configured comparison.")
        return manifest
    rows, values, mirrors, seen = [], [], [], set()
    skipped = 0
    for folder in sorted(settings.dataset_path.iterdir()):
        if not folder.is_dir():
            continue
        label = parse_label(folder.name)
        for path in sorted(folder.iterdir()):
            if path.suffix.lower() not in {".jpg", ".jpeg", ".png", ".webp"}:
                continue
            try:
                content = path.read_bytes()
                image = decode_image(content, settings)
            except (ValueError, OSError):
                skipped += 1
                continue
            digest = hashlib.sha256(image.tobytes()).hexdigest()
            if digest in seen:
                skipped += 1
                continue
            seen.add(digest)
            quality = assess_quality(image, settings)
            image = preprocess(image, rule_plan(quality, settings), settings)
            values.append(classical_features(image, settings.image_size))
            mirrors.append(classical_features(cv2.flip(image, 1), settings.image_size))
            rows.append(
                {
                    "path": str(path.relative_to(settings.dataset_path)),
                    "label": label,
                    "group": original_group(path),
                    "sha256": hashlib.sha256(content).hexdigest(),
                    "quality_acceptable": quality.acceptable,
                }
            )
        print(f"Prepared {folder.name}: cumulative {len(rows)} images", flush=True)
    labels = np.array([row["label"] for row in rows])
    groups = np.array([row["group"] for row in rows])
    if len(set(labels)) != len(PRODUCE) * 3:
        raise ValueError("Full comparison requires all 24 classes.")
    split = shared_split(labels, groups, settings)
    manifest = {
        "settings": feature_settings(settings),
        "rows": rows,
        "split": split,
        "skipped": skipped,
        "seed": settings.seed,
        "split_count": round(1 / settings.test_fraction),
        "group_overlap": 0,
    }
    np.savez_compressed(
        DIRECTORY / "classical.npz", values=np.asarray(values), mirrors=np.asarray(mirrors)
    )
    save_json(manifest_path, manifest)
    return manifest


def feature_settings(settings):
    return {
        name: str(getattr(settings, name))
        for name in (
            "dataset_path",
            "image_size",
            "noise_threshold",
            "contrast_brightness_threshold",
            "quality_size",
            "min_detail_threshold",
            "blur_effect_threshold",
            "blur_effect_unrecoverable",
            "sharpen_methods",
            "min_brightness",
            "max_brightness",
            "seed",
        )
    }


def deep_features(settings, manifest):
    path = DIRECTORY / "dino.npz"
    metadata = DIRECTORY / "dino.json"
    fingerprint = hashlib.sha256(json.dumps(manifest, sort_keys=True).encode()).hexdigest()
    identity = {
        "model": settings.dino_model,
        "revision": settings.dino_revision,
        "manifest": fingerprint,
    }
    if path.exists() and metadata.exists():
        if json.loads(metadata.read_text()) != identity:
            raise ValueError("DINO cache identity differs from this experiment.")
        return
    import torch
    from PIL import Image

    token = settings.hf_token.get_secret_value() if settings.hf_token else None
    processor, model, device = load_dino(settings.dino_model, settings.dino_revision, token)
    checkpoint = DIRECTORY / "dino.partial.npy"
    progress = DIRECTORY / "dino.progress.json"
    completed = 0
    if progress.exists():
        saved = json.loads(progress.read_text())
        if saved["identity"] != identity:
            raise ValueError("Partial DINO checkpoint belongs to another experiment.")
        completed = saved["completed"]
    shape = (len(manifest["rows"]) * 2, model.config.hidden_size)
    output = np.lib.format.open_memmap(
        checkpoint, mode="r+" if completed else "w+", dtype=np.float32, shape=shape
    )
    if output.shape != shape or not 0 <= completed <= shape[0]:
        raise ValueError("Invalid DINO checkpoint dimensions or progress.")
    batch = []

    def flush():
        nonlocal completed
        inputs = processor(images=batch, return_tensors="pt").to(device)
        with torch.inference_mode():
            features = model(**inputs).last_hidden_state[:, 0].float().cpu().numpy()
        features /= np.maximum(np.linalg.norm(features, axis=1, keepdims=True), 1e-8)
        output[completed : completed + len(features)] = features
        output.flush()
        completed += len(features)
        save_json(progress, {"identity": identity, "completed": completed})
        batch.clear()

    for index, row in enumerate(manifest["rows"]):
        if index * 2 + 1 < completed:
            continue
        content = (settings.dataset_path / row["path"]).read_bytes()
        if hashlib.sha256(content).hexdigest() != row["sha256"]:
            raise ValueError("Dataset changed after the split was frozen.")
        image = decode_image(content, settings)
        image = preprocess(
            image, rule_plan(assess_quality(image, settings), settings), settings
        )
        for offset, frame in enumerate((image, cv2.flip(image, 1))):
            if index * 2 + offset < completed:
                continue
            batch.append(Image.fromarray(cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)))
            if len(batch) >= settings.dino_batch_size:
                flush()
        if (index + 1) % 100 == 0:
            print(f"DINO features {index + 1}/{len(manifest['rows'])} on {device}", flush=True)
    if batch:
        flush()
    np.savez_compressed(path, values=output[::2], mirrors=output[1::2])
    save_json(metadata, identity)


def evaluate(model, values, mirrors, labels, quality, settings):
    started = time.perf_counter()
    probabilities = model.predict_proba(values)
    elapsed = time.perf_counter() - started
    order = np.argsort(probabilities, axis=1)
    predicted = model.classes_[order[:, -1]]
    ranked = np.take_along_axis(probabilities, order, axis=1)
    accepted = (
        quality
        & (ranked[:, -1] >= settings.confidence_threshold)
        & (ranked[:, -1] - ranked[:, -2] >= settings.margin_threshold)
    )
    if settings.verify_flip:
        mirrored = model.classes_[model.predict_proba(mirrors).argmax(axis=1)]
        accepted &= mirrored == predicted
    return {
        "accuracy": accuracy_score(labels, predicted),
        "macro_f1": f1_score(labels, predicted, average="macro", zero_division=0),
        "coverage": float(accepted.mean()),
        "accepted_accuracy": accuracy_score(labels[accepted], predicted[accepted])
        if accepted.any()
        else None,
        "svm_batch_ms_per_image": elapsed * 1000 / len(labels),
        "classification_report": classification_report(
            labels, predicted, output_dict=True, zero_division=0
        ),
        "confusion_matrix": confusion_matrix(labels, predicted, labels=model.classes_).tolist(),
    }


def fit_mode(mode, settings, manifest):
    classical = np.load(DIRECTORY / "classical.npz")
    if mode == "classical":
        values, mirrors = classical["values"], classical["mirrors"]
    else:
        deep = np.load(DIRECTORY / "dino.npz")
        values, mirrors = deep["values"], deep["mirrors"]
        if mode == "hybrid":
            values = np.concatenate([classical["values"], values], axis=1)
            mirrors = np.concatenate([classical["mirrors"], mirrors], axis=1)
    labels = np.array([row["label"] for row in manifest["rows"]])
    groups = np.array([row["group"] for row in manifest["rows"]])
    quality = np.array([row["quality_acceptable"] for row in manifest["rows"]])
    train = np.array(manifest["split"]["train"])
    splitter = StratifiedGroupKFold(
        n_splits=settings.cv_folds, shuffle=True, random_state=settings.seed
    )
    folds = list(splitter.split(values[train], labels[train], groups[train]))
    for fit, calibrate in folds:
        if set(labels[train][fit]) != set(labels) or set(labels[train][calibrate]) != set(labels):
            raise ValueError("Calibration folds require all classes.")
    estimator = make_pipeline(StandardScaler(), SVC(C=settings.svm_c, class_weight="balanced"))
    model = CalibratedClassifierCV(estimator, cv=folds, method="sigmoid", ensemble=True)
    print(f"Training {mode} on {len(train)} images, {values.shape[1]} features", flush=True)
    started = time.perf_counter()
    model.fit(values[train], labels[train])
    fit_seconds = time.perf_counter() - started
    # Save immediately after fitting, so an interrupted evaluation retains the trained model.
    artifact = DIRECTORY / f"{mode}.joblib"
    temporary = artifact.with_suffix(".joblib.tmp")
    joblib.dump(
        {
            "model": model,
            "feature_mode": mode,
            "image_size": settings.image_size,
            "dino_model": settings.dino_model,
            "dino_revision": settings.dino_revision,
        },
        temporary,
    )
    temporary.replace(artifact)
    report = {
        "mode": mode,
        "run_settings": run_settings(settings, manifest),
        "fit_seconds": fit_seconds,
        "feature_dimensions": values.shape[1],
        "labels": model.classes_.tolist(),
        "group_overlap": 0,
        "split_sizes": {k: len(v) for k, v in manifest["split"].items()},
    }
    for name in ("validation", "test"):
        indices = np.array(manifest["split"][name])
        report[name] = evaluate(
            model, values[indices], mirrors[indices], labels[indices], quality[indices], settings
        )
    save_json(DIRECTORY / f"{mode}.metrics.json", report)
    print(
        json.dumps(
            {
                "mode": mode,
                "validation_f1": report["validation"]["macro_f1"],
                "test_accuracy": report["test"]["accuracy"],
            }
        ),
        flush=True,
    )
    return report


def run_settings(settings, manifest):
    return {
        "manifest_sha256": hashlib.sha256(
            json.dumps(manifest, sort_keys=True).encode()
        ).hexdigest(),
        **{
            name: str(getattr(settings, name))
            for name in (
                "svm_c",
                "cv_folds",
                "seed",
                "confidence_threshold",
                "margin_threshold",
                "verify_flip",
                "dino_model",
                "dino_revision",
            )
        },
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stage", choices=["prepare", "classical", "all"], default="all")
    parser.add_argument(
        "--activate", action="store_true", help="Activate only after all three modes finish"
    )
    args = parser.parse_args()
    if args.activate and args.stage != "all":
        parser.error("--activate requires --stage all")
    settings = load_settings()
    manifest = prepare(settings)
    if args.stage == "prepare":
        return
    modes = ["classical"] if args.stage == "classical" else ["classical", "dino", "hybrid"]
    if args.stage == "all":
        deep_features(settings, manifest)
    reports = []
    for mode in modes:
        path = DIRECTORY / f"{mode}.metrics.json"
        cached = json.loads(path.read_text()) if path.exists() else None
        artifact = DIRECTORY / f"{mode}.joblib"
        if (
            cached
            and artifact.exists()
            and cached.get("run_settings") == run_settings(settings, manifest)
        ):
            reports.append(cached)
        else:
            reports.append(fit_mode(mode, settings, manifest))
    if args.stage == "all":
        best = max(
            reports, key=lambda r: (r["validation"]["macro_f1"], r["validation"]["accuracy"])
        )
        save_json(
            DIRECTORY / "comparison.json",
            {
                "selection": "validation macro-F1, then validation accuracy",
                "best_mode": best["mode"],
                "reports": reports,
                "limitations": [
                    "Filename grouping cannot detect every transformed duplicate.",
                    "Test scores are not evidence of real-phone or open-set performance.",
                ],
            },
        )
        print(f"Selected {best['mode']} using validation only. See comparison.json.", flush=True)
        if args.activate:
            from dotenv import set_key

            set_key(
                ROOT / ".env", "FRESHLIFE_MODEL_PATH", str(DIRECTORY / f"{best['mode']}.joblib")
            )
            set_key(ROOT / ".env", "FRESHLIFE_FEATURE_MODE", best["mode"])
            print(
                "Updated backend model configuration. Restart the API to load the winner.",
                flush=True,
            )


if __name__ == "__main__":
    main()
