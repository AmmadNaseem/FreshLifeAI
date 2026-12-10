"""Checkpointed, group-aware SVM search; the original experiment is read-only."""

import hashlib
import json
import time
from itertools import product
from pathlib import Path

import joblib
import numpy as np
from joblib import Parallel, delayed, parallel_config
from pydantic import Field, field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict
from sklearn.calibration import CalibratedClassifierCV
from sklearn.compose import ColumnTransformer
from sklearn.metrics import accuracy_score, f1_score
from sklearn.model_selection import StratifiedGroupKFold
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

from freshlife.core.config import ROOT
from freshlife.ml.benchmark import evaluate, run_settings, save_json


class TuningSettings(BaseSettings):
    model_config = SettingsConfigDict(
        env_prefix="FRESHLIFE_TUNING_",
        env_file=(ROOT / "notebooks/tuning.env.example", ROOT / "notebooks/tuning.env"),
        extra="ignore",
    )
    c_values: list[float] = [1, 10, 100]
    gamma_values: list[float | str] = ["scale", 0.0001, 0.001, 0.01]
    classical_weights: list[float] = [0.05, 0.2, 1]
    candidates_per_mode: int = Field(default=9, ge=3)
    cv_folds: int = Field(default=3, ge=2)
    n_jobs: int = Field(default=3, ge=1, le=8)
    cache_size_mb: int = Field(default=512, ge=64)
    seed: int = 42
    output_directory: Path = ROOT / "artifacts/comparison-dinov2-small/tuning"

    @field_validator("c_values", "classical_weights")
    @classmethod
    def positive_grid(cls, values):
        if not values or any(not np.isfinite(v) or v <= 0 for v in values):
            raise ValueError("Search values must be nonempty, finite and positive.")
        return values

    @field_validator("gamma_values")
    @classmethod
    def valid_gamma(cls, values):
        if not values or any(
            v != "scale" and (not isinstance(v, (int, float)) or not np.isfinite(v) or v <= 0)
            for v in values
        ):
            raise ValueError("Gamma must be 'scale' or a finite positive number.")
        return values


def candidates(mode, config):
    weights = config.classical_weights if mode == "hybrid" else [1.0]
    if config.candidates_per_mode < len(weights):
        raise ValueError("Search budget must cover every hybrid weight.")
    rng = np.random.default_rng(config.seed)
    pool = list(product(config.c_values, config.gamma_values))
    anchor = (config.c_values[len(config.c_values) // 2], config.gamma_values[0])
    selected = []
    for index, weight in enumerate(weights):
        count = config.candidates_per_mode // len(weights)
        count += index < config.candidates_per_mode % len(weights)
        remaining = [pair for pair in pool if pair != anchor]
        order = rng.permutation(len(remaining))
        pairs = [anchor] + [remaining[i] for i in order[: max(count - 1, 0)]]
        selected.extend({"C": c, "gamma": g, "classical_weight": weight} for c, g in pairs)
    return selected


def estimator(mode, parameters, classical_dimensions, total_dimensions, config):
    if mode == "hybrid":
        scaling = ColumnTransformer(
            [
                ("classical", StandardScaler(), slice(0, classical_dimensions)),
                ("dino", StandardScaler(), slice(classical_dimensions, total_dimensions)),
            ],
            transformer_weights={"classical": parameters["classical_weight"], "dino": 1.0},
        )
    else:
        scaling = StandardScaler()
    return make_pipeline(
        scaling,
        SVC(
            C=parameters["C"],
            gamma=parameters["gamma"],
            class_weight="balanced",
            cache_size=config.cache_size_mb,
        ),
    )


def training_folds(labels, groups, config):
    splitter = StratifiedGroupKFold(
        n_splits=config.cv_folds, shuffle=True, random_state=config.seed
    )
    folds = list(splitter.split(np.zeros(len(labels)), labels, groups))
    for fit, score in folds:
        if set(groups[fit]) & set(groups[score]):
            raise ValueError("Source group leakage in CV.")
        if set(labels[fit]) != set(labels) or set(labels[score]) != set(labels):
            raise ValueError("Each group-aware fold must contain every class.")
    return folds


def score_fold(mode, parameters, dimensions, values, labels, fit, score, config):
    model = estimator(mode, parameters, dimensions, values.shape[1], config)
    started = time.perf_counter()
    model.fit(values[fit], labels[fit])
    predicted = model.predict(values[score])
    return {
        "macro_f1": f1_score(labels[score], predicted, average="macro", zero_division=0),
        "accuracy": accuracy_score(labels[score], predicted),
        "seconds": time.perf_counter() - started,
    }


def load_values(directory, mode):
    with np.load(directory / "classical.npz") as archive:
        classical, classical_mirror = archive["values"], archive["mirrors"]
    dimensions = classical.shape[1]
    if mode == "classical":
        return classical, classical_mirror, dimensions
    with np.load(directory / "dino.npz") as archive:
        values, mirrors = archive["values"], archive["mirrors"]
    if mode == "hybrid":
        values = np.concatenate([classical, values], axis=1)
        mirrors = np.concatenate([classical_mirror, mirrors], axis=1)
    return values, mirrors, dimensions


def experiment_identity(directory, settings, manifest, config):
    hashes = {}
    for name in ("classical.npz", "dino.npz"):
        with (directory / name).open("rb") as stream:
            hashes[name] = hashlib.file_digest(stream, "sha256").hexdigest()
    return {
        "version": 1,
        "baseline": run_settings(settings, manifest),
        "dino_cache": json.loads((directory / "dino.json").read_text()),
        "search": config.model_dump(mode="json", exclude={"output_directory", "n_jobs"}),
        "feature_hashes": hashes,
    }


def tune_mode(mode, directory, settings, manifest, config):
    output = config.output_directory
    if not output.is_absolute():
        output = ROOT / output
    output.mkdir(parents=True, exist_ok=True)
    identity = experiment_identity(directory, settings, manifest, config)
    search_path = output / f"{mode}.search.json"
    search = {"identity": identity, "candidates": []}
    if search_path.exists():
        search = json.loads(search_path.read_text())
        if search["identity"] != identity:
            raise ValueError("Tuning cache settings changed; use a new output directory.")
    metrics_path = output / f"{mode}.metrics.json"
    if metrics_path.exists():
        report = json.loads(metrics_path.read_text())
        if report["identity"] == identity and (output / f"{mode}.joblib").exists():
            return report
    values, mirrors, dimensions = load_values(directory, mode)
    labels = np.array([r["label"] for r in manifest["rows"]])
    groups = np.array([r["group"] for r in manifest["rows"]])
    quality = np.array([r["quality_acceptable"] for r in manifest["rows"]])
    train = np.array(manifest["split"]["train"])
    train_values, train_labels = values[train], labels[train]
    folds = training_folds(train_labels, groups[train], config)
    grid = candidates(mode, config)
    for index, parameters in enumerate(grid):
        if index < len(search["candidates"]):
            continue
        print(f"{mode}: CV candidate {index + 1}/{len(grid)} {parameters}", flush=True)
        # Avoid Windows short/long temp-path inconsistencies in joblib's mmap cleanup.
        with parallel_config(backend="loky", inner_max_num_threads=1, max_nbytes=None):
            scores = Parallel(n_jobs=config.n_jobs)(
                delayed(score_fold)(
                    mode, parameters, dimensions, train_values, train_labels, fit, score, config
                )
                for fit, score in folds
            )
        result = {
            "parameters": parameters,
            "folds": scores,
            "mean_macro_f1": float(np.mean([s["macro_f1"] for s in scores])),
            "std_macro_f1": float(np.std([s["macro_f1"] for s in scores])),
            "mean_accuracy": float(np.mean([s["accuracy"] for s in scores])),
        }
        search["candidates"].append(result)
        save_json(search_path, search)
        print(f"{mode}: CV macro-F1 {result['mean_macro_f1']:.4f}", flush=True)
    best = max(search["candidates"], key=lambda r: (r["mean_macro_f1"], r["mean_accuracy"]))
    artifact = output / f"{mode}.joblib"
    fit_metadata = output / f"{mode}.fit.json"
    if artifact.exists() and fit_metadata.exists():
        metadata = json.loads(fit_metadata.read_text())
        if metadata["identity"] != identity or metadata["best_cv"] != best:
            raise ValueError("Fitted checkpoint does not match this search.")
        bundle = joblib.load(artifact)
        model = bundle["model"]
        fit_seconds = metadata["fit_seconds"]
    else:
        model = CalibratedClassifierCV(
            estimator(mode, best["parameters"], dimensions, values.shape[1], config),
            cv=folds,
            method="sigmoid",
            ensemble=True,
            n_jobs=config.n_jobs,
        )
        started = time.perf_counter()
        with parallel_config(backend="loky", inner_max_num_threads=1, max_nbytes=None):
            model.fit(train_values, train_labels)
        fit_seconds = time.perf_counter() - started
        bundle = {
            "model": model,
            "feature_mode": mode,
            "image_size": settings.image_size,
            "dino_model": settings.dino_model,
            "dino_revision": settings.dino_revision,
            "tuning_parameters": best["parameters"],
        }
        temporary = artifact.with_suffix(".joblib.tmp")
        joblib.dump(bundle, temporary)
        temporary.replace(artifact)
        save_json(fit_metadata, {"identity": identity, "best_cv": best, "fit_seconds": fit_seconds})
    report = {
        "mode": mode,
        "identity": identity,
        "best_cv": best,
        "fit_seconds": fit_seconds,
        "feature_dimensions": values.shape[1],
        "labels": model.classes_.tolist(),
        "group_overlap": 0,
        "split_sizes": {k: len(v) for k, v in manifest["split"].items()},
    }
    # Save validation first; the cross-validated candidate is fixed before test evaluation.
    for partition in ("validation", "test"):
        print(f"{mode}: evaluating {partition}", flush=True)
        indices = np.array(manifest["split"][partition])
        report[partition] = evaluate(
            model, values[indices], mirrors[indices], labels[indices], quality[indices], settings
        )
        save_json(output / f"{mode}.evaluation.partial.json", report)
    save_json(metrics_path, report)
    return report
