"""Shared helpers for the research notebooks (research_*.ipynb).

Research code only: the app never imports this module. Configuration comes from
notebooks/research.env.example, overridden by notebooks/research.env, plus the
root .env for image preprocessing, so the notebooks match the app's pipeline.
"""

import hashlib
import json
import time
from dataclasses import dataclass
from pathlib import Path
from types import SimpleNamespace

import cv2
import numpy as np
from dotenv import dotenv_values
from sklearn.metrics import accuracy_score, confusion_matrix, f1_score

from freshlife.core.config import ROOT, load_settings
from freshlife.infrastructure.agents.planner import rule_plan
from freshlife.infrastructure.vision.processing import assess_quality, decode_image, preprocess

NOTEBOOKS = ROOT / "notebooks"
FRESHNESS = ("Fresh", "Semi-fresh", "Rotten")
# Layout of freshlife classical_features: HSV histogram, LBP histogram, then HOG.
CLASSICAL_BLOCKS = {"hsv": slice(0, 192), "lbp": slice(192, 202), "hog": slice(202, None)}


def research_config() -> SimpleNamespace:
    """RESEARCH_* values with JSON parsed where possible, keyed without the prefix."""
    raw = {
        **dotenv_values(NOTEBOOKS / "research.env.example"),
        **dotenv_values(NOTEBOOKS / "research.env"),
    }
    values = {}
    for key, value in raw.items():
        try:
            parsed = json.loads(value)
        except (TypeError, json.JSONDecodeError):
            parsed = value
        values[key.removeprefix("RESEARCH_").lower()] = parsed
    config = SimpleNamespace(**values)
    config.split_directory = ROOT / config.split_directory
    config.output_directory = ROOT / config.output_directory
    config.external_dataset_path = ROOT / config.external_dataset_path
    config.output_directory.mkdir(parents=True, exist_ok=True)
    return config


def app_settings():
    """The app's settings from the root .env (dataset path, preprocessing thresholds)."""
    return load_settings()


def save_json(path: Path, value) -> None:
    temporary = path.with_suffix(path.suffix + ".tmp")
    temporary.write_text(json.dumps(value, indent=2, default=str))
    temporary.replace(path)


@dataclass
class Split:
    rows: list
    labels: np.ndarray
    groups: np.ndarray
    quality: np.ndarray
    train: np.ndarray
    validation: np.ndarray
    test: np.ndarray

    @property
    def freshness(self) -> np.ndarray:
        return freshness_of(self.labels)

    @property
    def produce(self) -> np.ndarray:
        return np.array([label.split("|")[0] for label in self.labels])


def load_split(config) -> Split:
    """The frozen leak-free split: each original and its augmented copies share one partition."""
    manifest = json.loads((config.split_directory / "manifest.json").read_text())
    rows = manifest["rows"]
    split = Split(
        rows=rows,
        labels=np.array([row["label"] for row in rows]),
        groups=np.array([row["group"] for row in rows]),
        quality=np.array([row["quality_acceptable"] for row in rows]),
        train=np.array(manifest["split"]["train"]),
        validation=np.array(manifest["split"]["validation"]),
        test=np.array(manifest["split"]["test"]),
    )
    parts = [set(split.groups[indices]) for indices in (split.train, split.validation, split.test)]
    if parts[0] & parts[1] or parts[0] & parts[2] or parts[1] & parts[2]:
        raise ValueError("Source-group leakage between partitions.")
    return split


def freshness_of(labels) -> np.ndarray:
    return np.array([label.split("|")[-1] for label in labels])


def prepared_image(path: Path, settings, expected_sha256: str | None = None) -> np.ndarray:
    """Decode and preprocess exactly as the app and the original benchmark do (BGR)."""
    content = path.read_bytes()
    if expected_sha256 and hashlib.sha256(content).hexdigest() != expected_sha256:
        raise ValueError(f"Dataset changed after the split was frozen: {path}")
    image = decode_image(content, settings)
    return preprocess(image, rule_plan(assess_quality(image, settings), settings), settings)


def classical_matrix(config):
    cached = np.load(config.split_directory / "classical.npz")
    return cached["values"], cached["mirrors"]


def dino_features(model_name: str, images: np.ndarray, config, tag: str):
    """CLS and mean-patch embeddings for each cached RGB image and its mirror (resumable).

    Returns arrays shaped (images, 2 views [original, mirror], 2 poolings [cls, mean], dim).
    """
    import torch
    from PIL import Image
    from transformers import AutoImageProcessor, AutoModel

    revision = config.teacher_revisions.get(model_name) or None
    safe = model_name.replace("/", "__")
    directory = config.output_directory / "features"
    directory.mkdir(parents=True, exist_ok=True)
    final = directory / f"{tag}__{safe}.npy"
    meta = directory / f"{tag}__{safe}.json"
    identity = {"model": model_name, "revision": revision, "images": len(images),
                "side": int(images.shape[1])}
    completed = 0
    if final.exists() and meta.exists():
        saved = json.loads(meta.read_text())
        if {k: saved.get(k) for k in identity} == identity:
            if saved.get("complete"):
                return np.load(final, mmap_mode="r"), saved
            completed = saved["completed"]
    processor = AutoImageProcessor.from_pretrained(model_name, revision=revision)
    model = AutoModel.from_pretrained(model_name, revision=revision)
    device = "cuda" if torch.cuda.is_available() else "cpu"
    model = model.to(device).eval()
    dtype = getattr(torch, config.feature_dtype) if device == "cuda" else torch.float32
    resolved = getattr(model.config, "_commit_hash", None)
    shape = (len(images), 2, 2, model.config.hidden_size)
    output = np.lib.format.open_memmap(
        final, mode="r+" if completed else "w+", dtype=np.float32, shape=shape
    )
    started, resumed_at = time.perf_counter(), completed
    for begin in range(completed, len(images), config.feature_batch_size):
        end = min(begin + config.feature_batch_size, len(images))
        frames = []
        for image in images[begin:end]:
            frames += [Image.fromarray(np.ascontiguousarray(image)),
                       Image.fromarray(np.ascontiguousarray(image[:, ::-1]))]
        inputs = processor(images=frames, return_tensors="pt").to(device)
        with torch.inference_mode(), torch.autocast(device, dtype=dtype, enabled=device == "cuda"):
            hidden = model(**inputs).last_hidden_state.float()
        pooled = torch.stack([hidden[:, 0], hidden[:, 1:].mean(dim=1)], dim=1).cpu().numpy()
        output[begin:end] = pooled.reshape(end - begin, 2, 2, -1)
        completed = end
        if (end // config.feature_batch_size) % 20 == 0 or end == len(images):
            output.flush()
            save_json(meta, {**identity, "resolved_revision": resolved, "completed": completed})
            rate = (end - resumed_at) / max(time.perf_counter() - started, 1e-6)
            print(f"{model_name}: {end}/{len(images)} images ({rate:.1f}/s)", flush=True)
    output.flush()
    saved = {**identity, "resolved_revision": resolved, "completed": completed, "complete": True}
    save_json(meta, saved)
    del model
    if device == "cuda":
        torch.cuda.empty_cache()
    return np.load(final, mmap_mode="r"), saved


def l2(values: np.ndarray) -> np.ndarray:
    return values / np.maximum(np.linalg.norm(values, axis=-1, keepdims=True), 1e-8)


def scale(values, weight: float):
    """Picklable FunctionTransformer target that weights a feature block."""
    return values * weight


def svm_pipeline(deep_dim: int, classical_weight: float, C: float, gamma, seed: int, cache_mb):
    """Block-wise standardisation (classical block weighted) followed by an RBF SVM."""
    from sklearn.compose import ColumnTransformer
    from sklearn.pipeline import make_pipeline
    from sklearn.preprocessing import FunctionTransformer, StandardScaler
    from sklearn.svm import SVC

    blocks = [("deep", StandardScaler(), slice(0, deep_dim))]
    if classical_weight > 0:
        blocks.append(
            (
                "classical",
                make_pipeline(
                    StandardScaler(),
                    FunctionTransformer(scale, kw_args={"weight": classical_weight}),
                ),
                slice(deep_dim, None),
            )
        )
    return make_pipeline(
        ColumnTransformer(blocks),
        SVC(
            C=C,
            gamma=gamma,
            class_weight="balanced",
            decision_function_shape="ovr",
            cache_size=cache_mb,
            random_state=seed,
        ),
    )


def tta_scores(model, original, mirror, use_mirror: bool = True) -> np.ndarray:
    scores = model.decision_function(original)
    return (scores + model.decision_function(mirror)) / 2 if use_mirror else scores


def report(true_labels, predicted_labels) -> dict:
    """24-class scores plus freshness-only scores (comparable to 3-class papers) and safety."""
    true_labels, predicted_labels = np.asarray(true_labels), np.asarray(predicted_labels)
    true_fresh, predicted_fresh = freshness_of(true_labels), freshness_of(predicted_labels)
    rotten = true_fresh == "Rotten"
    per_level = f1_score(
        true_fresh, predicted_fresh, labels=list(FRESHNESS), average=None, zero_division=0
    )
    return {
        "accuracy": float(accuracy_score(true_labels, predicted_labels)),
        "macro_f1": float(f1_score(true_labels, predicted_labels, average="macro", zero_division=0)),
        "freshness_accuracy": float(accuracy_score(true_fresh, predicted_fresh)),
        "freshness_macro_f1": float(
            f1_score(true_fresh, predicted_fresh, average="macro", zero_division=0)
        ),
        **{f"f1_{level.lower()}": float(score) for level, score in zip(FRESHNESS, per_level)},
        "produce_accuracy": float(
            np.mean(
                [t.split("|")[0] == p.split("|")[0] for t, p in zip(true_labels, predicted_labels)]
            )
        )
        if "|" in str(true_labels[0])
        else None,
        "rotten_called_fresh": float(np.mean(predicted_fresh[rotten] == "Fresh"))
        if rotten.any()
        else None,
    }


def freshness_confusion(true_labels, predicted_labels) -> np.ndarray:
    return confusion_matrix(
        freshness_of(true_labels), freshness_of(predicted_labels), labels=list(FRESHNESS)
    )


def _cache_chunk(paths, hashes, side):
    settings = app_settings()
    frames = []
    for path, expected in zip(paths, hashes):
        image = prepared_image(Path(path), settings, expected)
        frames.append(cv2.cvtColor(
            cv2.resize(image, (side, side), interpolation=cv2.INTER_AREA), cv2.COLOR_BGR2RGB))
    return np.stack(frames)


def image_cache(paths, path: Path, side: int, workers: int, hashes=None) -> np.ndarray:
    """Images preprocessed like the app, resized to side x side, cached as uint8 RGB (resumable).

    Preprocessing is CPU-bound, so chunks run in parallel worker processes.
    """
    import os

    from joblib import Parallel, delayed

    # Worker processes must be able to import this module and the app package.
    extra = [str(Path(__file__).resolve().parent), str(ROOT / "apps/api")]
    current = os.environ.get("PYTHONPATH", "")
    os.environ["PYTHONPATH"] = os.pathsep.join(extra + ([current] if current else []))
    meta = path.with_suffix(".json")
    identity = {"images": len(paths), "side": side}
    completed = 0
    if path.exists() and meta.exists():
        saved = json.loads(meta.read_text())
        if {k: saved[k] for k in identity} == identity:
            completed = saved["completed"]
    if completed == len(paths):
        return np.load(path, mmap_mode="r")
    output = np.lib.format.open_memmap(
        path, mode="r+" if completed else "w+", dtype=np.uint8, shape=(len(paths), side, side, 3)
    )
    hashes = hashes if hashes is not None else [None] * len(paths)
    chunk, block = 32, 32 * workers * 4
    started, resumed_at = time.perf_counter(), completed
    with Parallel(n_jobs=workers) as parallel:
        for begin in range(completed, len(paths), block):
            end = min(begin + block, len(paths))
            parts = parallel(
                delayed(_cache_chunk)([str(p) for p in paths[i : min(i + chunk, end)]],
                                      hashes[i : min(i + chunk, end)], side)
                for i in range(begin, end, chunk)
            )
            output[begin:end] = np.concatenate(parts)
            output.flush()
            save_json(meta, {**identity, "completed": end})
            rate = (end - resumed_at) / max(time.perf_counter() - started, 1e-6)
            print(f"Cached {end}/{len(paths)} images ({rate:.1f}/s)", flush=True)
    return np.load(path, mmap_mode="r")


class CachedImages:
    """Torch dataset over the memmap cache, with optional teacher soft targets.

    Defined here (not in the notebook) so DataLoader workers can import it on Windows.
    """

    def __init__(self, cache_path, indices, targets, soft=None, train=False, size=224):
        from torchvision.transforms import v2

        self.cache_path, self.indices = str(cache_path), np.asarray(indices)
        self.targets = np.asarray(targets)
        self.soft = None if soft is None else np.asarray(soft, dtype=np.float32)
        self.images = None
        mean, std = (0.485, 0.456, 0.406), (0.229, 0.224, 0.225)
        import torch

        # Colour carries the freshness signal, so only mild brightness/contrast jitter, no hue.
        steps = (
            [
                v2.RandomResizedCrop(size, scale=(0.6, 1.0), antialias=True),
                v2.RandomHorizontalFlip(),
                v2.RandomVerticalFlip(),
                v2.ColorJitter(brightness=0.15, contrast=0.15),
            ]
            if train
            else [v2.CenterCrop(size)]
        )
        self.transform = v2.Compose(
            [v2.ToImage(), *steps, v2.ToDtype(torch.float32, scale=True), v2.Normalize(mean, std)]
        )

    def __len__(self):
        return len(self.indices)

    def __getitem__(self, item):
        if self.images is None:
            self.images = np.load(self.cache_path, mmap_mode="r")
        index = self.indices[item]
        image = self.transform(np.ascontiguousarray(self.images[index]))
        soft = self.soft[item] if self.soft is not None else np.zeros(1, dtype=np.float32)
        return image, int(self.targets[item]), soft


def count_gmacs(model, size: int) -> float:
    """Multiply-accumulates for one size x size image (FLOP counter / 2), in billions."""
    import torch
    from torch.utils.flop_counter import FlopCounterMode

    device = next(model.parameters()).device
    counter = FlopCounterMode(display=False)
    with torch.inference_mode(), counter:
        model(torch.zeros(1, 3, size, size, device=device))
    return counter.get_total_flops() / 2e9


def latency_ms(run, runs: int, warmup: int = 20) -> dict:
    for _ in range(warmup):
        run()
    times = []
    for _ in range(runs):
        started = time.perf_counter()
        run()
        times.append((time.perf_counter() - started) * 1000)
    return {"median_ms": float(np.median(times)), "p90_ms": float(np.percentile(times, 90))}
