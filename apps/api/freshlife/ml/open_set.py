"""Calibrate the open-set check: which photos show one of the trained produce kinds?

1. Fits class means and a shared Ledoit-Wolf covariance on the training split's DINO
   embeddings (the comparison cache, computed on rule-preprocessed images exactly like
   the classifier's input) and writes FRESHLIFE_OPEN_SET_STATS_PATH.
2. Scores held-out supported photos (validation chooses the thresholds, test reports)
   and photos of produce outside the trained classes (one folder per kind), plus
   optional screen photos, with both signals: the DINO Mahalanobis distance and the
   CLIP probability of the trained produce names.
3. Picks each threshold so FRESHLIFE_OPEN_SET_TARGET_ACCEPT of validation photos stay
   supported, and reports every combination rule on test and unknown photos.

It never edits .env: copy the suggested values from artifacts/open_set/calibration.md.

Usage:
  python -m freshlife.ml.open_set --features artifacts/comparison-dinov2-small \\
      --unknown artifacts/open_set/unknown [--screens artifacts/open_set/screens]
"""

import argparse
import json
from collections import defaultdict
from pathlib import Path

import numpy as np

from freshlife.application.open_set import OpenSetPolicy, decide
from freshlife.core.config import ROOT, Settings, load_settings
from freshlife.domain.models import SupportScore
from freshlife.infrastructure.agents.planner import rule_plan
from freshlife.infrastructure.vision.features import dino_embeddings
from freshlife.infrastructure.vision.open_set import fit_mahalanobis, mahalanobis
from freshlife.infrastructure.vision.processing import assess_quality, decode_image, preprocess
from freshlife.infrastructure.vision.produce_gate import build_produce_gate

IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".webp"}
RULES = ("clip", "ood", "either", "both")


def resolve(path: Path) -> Path:
    return path if path.is_absolute() else ROOT / path


def prepared(path: Path, settings: Settings) -> np.ndarray:
    """The classifier's input: decoded, then the rule plan's preprocessing."""
    image = decode_image(path.read_bytes(), settings)
    return preprocess(image, rule_plan(assess_quality(image, settings), settings), settings)


def folder_images(directory: Path | None) -> list[tuple[Path, str]]:
    if directory is None or not directory.is_dir():
        return []
    return [
        (path, folder.name)
        for folder in sorted(directory.iterdir())
        if folder.is_dir()
        for path in sorted(folder.iterdir())
        if path.suffix.lower() in IMAGE_SUFFIXES
    ]


def score(items, settings: Settings, gate, stats) -> list[dict]:
    """Both signals for each image; DINO runs in batches."""
    rows, images = [], []
    for path, group in items:
        try:
            images.append(prepared(path, settings))
        except ValueError as error:
            print(f"skipped {path}: {error}", flush=True)
            continue
        rows.append({"path": str(path), "group": group})
    embeddings = dino_embeddings(images, settings) if images else np.empty((0, 1))
    distances = mahalanobis(embeddings, stats["means"], stats["precision"]) if images else []
    for row, image, distance in zip(rows, images, distances, strict=True):
        clip = gate.supported_score(image) if gate else None
        row["ood"] = float(distance)
        row["clip"] = None if clip is None else clip.score
        row["clip_label"] = None if clip is None else clip.label
    return rows


def unknown_rate(rows: list[dict], policy: OpenSetPolicy) -> float | None:
    if not rows:
        return None
    flags = [
        not decide(
            None if row["clip"] is None else SupportScore(score=row["clip"], label=""),
            row["ood"],
            policy,
        ).supported
        for row in rows
    ]
    return round(float(np.mean(flags)), 4)


def by_group(rows: list[dict], policy: OpenSetPolicy) -> dict[str, float | None]:
    groups = defaultdict(list)
    for row in rows:
        groups[row["group"]].append(row)
    return {name: unknown_rate(items, policy) for name, items in sorted(groups.items())}


def sample(rows, indices, per_class: int, seed: int) -> list[tuple[int, str]]:
    rng = np.random.default_rng(seed)
    groups = defaultdict(list)
    for index in indices:
        groups[rows[index]["label"]].append(index)
    chosen = []
    for label, members in sorted(groups.items()):
        picked = rng.choice(members, size=min(per_class, len(members)), replace=False)
        chosen += [(int(index), label) for index in picked]
    return chosen


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--features", type=Path, required=True, help="Comparison directory")
    parser.add_argument("--unknown", type=Path, required=True, help="Folders of other produce")
    parser.add_argument("--screens", type=Path, help="Optional folders of screen photos")
    parser.add_argument(
        "--clip-per-class", type=int, default=25, help="Held-out photos per class for CLIP"
    )
    args = parser.parse_args()
    settings = load_settings(produce_gate="clip")
    features = resolve(args.features)
    manifest = json.loads((features / "manifest.json").read_text(encoding="utf-8"))
    identity = json.loads((features / "dino.json").read_text(encoding="utf-8"))
    if (identity["model"], identity["revision"]) != (settings.dino_model, settings.dino_revision):
        raise SystemExit("The DINO cache was computed with another model than the .env one.")
    rows = manifest["rows"]
    labels = np.array([row["label"] for row in rows])
    with np.load(features / "dino.npz") as data:
        values = data["values"]
    split = {name: np.array(manifest["split"][name]) for name in ("train", "validation", "test")}

    stats = fit_mahalanobis(values[split["train"]], labels[split["train"]])
    path = settings.open_set_stats_path
    path.parent.mkdir(parents=True, exist_ok=True)
    np.savez_compressed(
        path,
        **stats,
        dino_model=np.array(settings.dino_model),
        dino_revision=np.array(settings.dino_revision),
        model_input_crop=np.array(settings.model_input_crop),
        train_images=np.array(len(split["train"])),
    )
    print(f"Statistics for {len(stats['classes'])} classes written to {path}", flush=True)

    cached = {
        name: mahalanobis(values[split[name]], stats["means"], stats["precision"])
        for name in ("validation", "test")
    }
    gate = build_produce_gate(settings)
    dataset = settings.dataset_path
    held_out = {
        name: score(
            [
                (dataset / rows[index]["path"], label.split("|")[0])
                for index, label in sample(rows, split[name], args.clip_per_class, settings.seed)
            ],
            settings,
            gate,
            stats,
        )
        for name in ("validation", "test")
    }
    unknown = score(folder_images(resolve(args.unknown)), settings, gate, stats)
    screens = score(
        folder_images(resolve(args.screens) if args.screens else None), settings, gate, stats
    )

    target = settings.open_set_target_accept
    ood_threshold = float(np.quantile(cached["validation"], target))
    clip_values = [row["clip"] for row in held_out["validation"] if row["clip"] is not None]
    clip_threshold = float(np.quantile(clip_values, 1 - target)) if clip_values else 0.0
    # The cache and a fresh DINO pass on the same photos must agree.
    fresh = np.array([row["ood"] for row in held_out["validation"]])
    report = {
        "target_accept": target,
        "suggested": {
            "FRESHLIFE_OPEN_SET_OOD_THRESHOLD": round(ood_threshold, 2),
            "FRESHLIFE_OPEN_SET_CLIP_THRESHOLD": round(clip_threshold, 4),
        },
        "cached_distance_percentiles": {
            name: {
                str(q): round(float(np.quantile(cached[name], q)), 2)
                for q in (0.5, 0.9, 0.95, 0.98, 0.99)
            }
            for name in cached
        },
        "fresh_distance_median_validation_sample": round(float(np.median(fresh)), 2)
        if len(fresh)
        else None,
        "test_ood_supported_rate_full_split": round(
            float(np.mean(cached["test"] <= ood_threshold)), 4
        ),
        "rules": {},
        "rows": {
            "validation": held_out["validation"],
            "test": held_out["test"],
            "unknown": unknown,
            "screens": screens,
        },
    }
    for rule in RULES:
        policy = OpenSetPolicy(
            rule=rule, clip_threshold=clip_threshold, ood_threshold=ood_threshold
        )
        test_unknown = unknown_rate(held_out["test"], policy)
        report["rules"][rule] = {
            "test_supported_kept": None if test_unknown is None else round(1 - test_unknown, 4),
            "test_unknown_by_class": by_group(held_out["test"], policy),
            "unknown_detected": unknown_rate(unknown, policy),
            "unknown_detected_by_kind": by_group(unknown, policy),
            "screens_detected": unknown_rate(screens, policy),
        }
    best = max(
        RULES,
        key=lambda rule: (
            (report["rules"][rule]["unknown_detected"] or 0)
            + (report["rules"][rule]["test_supported_kept"] or 0)
        ),
    )
    report["suggested"]["FRESHLIFE_OPEN_SET_RULE"] = best
    output = path.parent / "calibration.json"
    output.write_text(json.dumps(report, indent=2), encoding="utf-8")
    output.with_suffix(".md").write_text(markdown(report), encoding="utf-8")
    print(markdown(report))


def markdown(report: dict) -> str:
    def pct(value):
        return "n/a" if value is None else f"{value:.1%}"

    lines = [
        "# Open-set calibration",
        "",
        f"Target: {report['target_accept']:.0%} of held-out supported photos stay supported.",
        "",
        "Suggested .env values:",
        "",
        *[f"    {key}={value}" for key, value in report["suggested"].items()],
        "",
        "| rule | test photos kept (trained kinds) | other produce detected | screens detected |",
        "|---|---|---|---|",
    ]
    for rule, row in report["rules"].items():
        lines.append(
            f"| {rule} | {pct(row['test_supported_kept'])} | {pct(row['unknown_detected'])} "
            f"| {pct(row['screens_detected'])} |"
        )
    best = report["suggested"]["FRESHLIFE_OPEN_SET_RULE"]
    lines += ["", f"Other produce detected by kind (rule {best}):", ""]
    lines += [
        f"- {kind}: {pct(rate)}"
        for kind, rate in report["rules"][best]["unknown_detected_by_kind"].items()
    ]
    lines += ["", f"Trained kinds wrongly sent to the estimate branch (rule {best}, test):", ""]
    lines += [
        f"- {kind}: {pct(rate)}"
        for kind, rate in report["rules"][best]["test_unknown_by_class"].items()
    ]
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    main()
