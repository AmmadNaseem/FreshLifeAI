"""Blur robustness benchmark: single pass versus the agent's re-planning loop.

Every held-out test image (from a comparison manifest, so none was used for training)
is blurred with a Gaussian of each strength and run through the real LangGraph
pipeline with the configured classifier and the rule planner. The CLIP produce gate,
the spoilage map and the LLM are switched off so only preprocessing differs.

Configurations:
  no_recovery  one pass, sharpening disabled (what the classifier sees unaided)
  single_pass  one pass with the rule planner's first choice (sharpening if blurred)
  agent_loop   up to FRESHLIFE_AGENT_MAX_ATTEMPTS passes, re-planning when uncertain
               and the photo needs recovery (FRESHLIFE_AGENT_RETRY_SCOPE=recovery)
  agent_always the same, re-planning after any uncertain result (scope always)

The open-set check is off too: every test image is one of the trained kinds.

Usage:
  python -m freshlife.ml.blur_benchmark --manifest artifacts/<run>/manifest.json
"""

import argparse
import json
import time
from collections import Counter
from dataclasses import replace
from pathlib import Path

import cv2
import numpy as np

from freshlife.core.bootstrap import build_pipeline
from freshlife.core.config import ROOT, Settings, load_settings
from freshlife.infrastructure.agents.planner import RulePlanner
from freshlife.ml.training import parse_label

IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".webp"}


def blur(image: np.ndarray, sigma: float) -> np.ndarray:
    """Gaussian blur with sigma in pixels of a 512-pixel longest side."""
    if sigma <= 0:
        return image
    scaled = sigma * max(image.shape[:2]) / 512
    return cv2.GaussianBlur(image, (0, 0), scaled)


def test_images(settings: Settings, manifest: Path | None, limit: int) -> list[tuple[Path, str]]:
    if manifest is not None:
        data = json.loads(manifest.read_text(encoding="utf-8"))
        rows = [data["rows"][index] for index in data["split"]["test"]]
        items = [(settings.dataset_path / row["path"], row["label"]) for row in rows]
    else:
        items = [
            (path, parse_label(folder.name))
            for folder in sorted(settings.dataset_path.iterdir())
            if folder.is_dir()
            for path in sorted(folder.iterdir())
            if path.suffix.lower() in IMAGE_SUFFIXES
        ]
    if limit:
        seen: Counter[str] = Counter()
        kept = []
        for path, label in items:
            if seen[label] < limit:
                seen[label] += 1
                kept.append((path, label))
        items = kept
    return items


def summarize(rows: list[dict]) -> dict:
    total = len(rows)
    accepted = [row for row in rows if row["status"] == "verified"]
    rotten = [row for row in rows if row["truth"].endswith("|Rotten")]
    rotten_accepted = [row for row in rotten if row["status"] == "verified"]

    def share(part: int, whole: int) -> float | None:
        return round(part / whole, 4) if whole else None

    def called_fresh(items: list[dict]) -> int:
        return sum(1 for row in items if (row["predicted"] or "").endswith("|Fresh"))

    statuses = Counter(row["status"] for row in rows)
    return {
        "images": total,
        "accepted_rate": share(len(accepted), total),
        "retake_rate": share(statuses["retake"], total),
        "uncertain_rate": share(statuses["uncertain"], total),
        "accuracy_all": share(sum(row["predicted"] == row["truth"] for row in rows), total),
        "accuracy_accepted": share(
            sum(row["predicted"] == row["truth"] for row in accepted), len(accepted)
        ),
        "rotten_images": len(rotten),
        "rotten_called_fresh_any": share(called_fresh(rotten), len(rotten)),
        "rotten_called_fresh_accepted": share(called_fresh(rotten_accepted), len(rotten)),
        "mean_attempts": round(float(np.mean([row["attempts"] for row in rows])), 3)
        if rows
        else None,
        "seconds_per_image": round(float(np.mean([row["seconds"] for row in rows])), 3)
        if rows
        else None,
    }


def configurations(settings: Settings) -> dict[str, tuple[int, list[str], str]]:
    methods = list(settings.sharpen_methods)
    attempts = settings.agent_max_attempts
    return {
        "no_recovery": (1, [], "recovery"),
        "single_pass": (1, methods, "recovery"),
        "agent_loop": (attempts, methods, "recovery"),
        "agent_always": (attempts, methods, "always"),
    }


def run(settings: Settings, items, sigmas: list[float]) -> dict:
    pipeline = build_pipeline(settings)
    if not pipeline.model_ready:
        raise SystemExit(f"No classifier at {settings.model_path}; train one first.")
    base_policy = pipeline.policy
    results: dict = {}
    for name, (attempts, methods, scope) in configurations(settings).items():
        variant = settings.model_copy(update={"sharpen_methods": methods})
        pipeline.policy = replace(
            base_policy, max_attempts=attempts, sharpen_methods=tuple(methods), retry_scope=scope
        )
        pipeline.planner = RulePlanner(variant)
        pipeline.processor.settings = variant
        results[name] = {}
        for sigma in sigmas:
            rows = []
            for path, truth in items:
                image = cv2.imread(str(path), cv2.IMREAD_COLOR)
                if image is None:
                    continue
                ok, encoded = cv2.imencode(".png", blur(image, sigma))
                started = time.perf_counter()
                report = pipeline.run(encoded.tobytes())
                prediction = report.prediction
                rows.append(
                    {
                        "path": str(path),
                        "truth": truth,
                        "status": report.status,
                        "predicted": f"{prediction.produce}|{prediction.freshness}"
                        if prediction
                        else None,
                        "attempts": len(report.agent_trace),
                        "sharpen": [step.plan.sharpen for step in report.agent_trace],
                        "blur_effect": report.quality.blur_effect,
                        "seconds": time.perf_counter() - started,
                    }
                )
            results[name][str(sigma)] = {"summary": summarize(rows), "rows": rows}
            print(f"{name:12s} sigma={sigma:<4} {json.dumps(summarize(rows))}", flush=True)
    return results


def table(results: dict) -> str:
    lines = [
        "| config | blur sigma | accepted | retake | accuracy (all) | accuracy (accepted) "
        "| rotten called fresh (accepted) | mean attempts |",
        "|---|---|---|---|---|---|---|---|",
    ]

    def pct(value: float | None) -> str:
        return "n/a" if value is None else f"{value:.1%}"

    for name, by_sigma in results.items():
        for sigma, block in by_sigma.items():
            row = block["summary"]
            lines.append(
                f"| {name} | {sigma} | {pct(row['accepted_rate'])} | {pct(row['retake_rate'])} "
                f"| {pct(row['accuracy_all'])} | {pct(row['accuracy_accepted'])} "
                f"| {pct(row['rotten_called_fresh_accepted'])} | {row['mean_attempts']} |"
            )
    return "\n".join(lines)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--manifest", type=Path, help="Comparison manifest with a test split")
    parser.add_argument("--sigmas", default="0,1,2,3,4", help="Comma-separated blur sigmas")
    parser.add_argument("--limit-per-class", type=int, default=0, help="0 uses every image")
    parser.add_argument("--output", type=Path, default=ROOT / "artifacts/blur_benchmark.json")
    args = parser.parse_args()
    settings = load_settings(
        produce_gate="off",
        open_set_enabled=False,
        spoilage_map_enabled=False,
        planner_provider="rules",
        advice_writer="template",
    )
    manifest = (
        args.manifest
        if args.manifest is None or args.manifest.is_absolute()
        else (ROOT / args.manifest)
    )
    items = test_images(settings, manifest, args.limit_per_class)
    sigmas = [float(value) for value in args.sigmas.split(",")]
    print(f"{len(items)} images, sigmas {sigmas}, model {settings.model_path}", flush=True)
    results = run(settings, items, sigmas)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(
        json.dumps(
            {
                "model_path": str(settings.model_path),
                "feature_mode": settings.feature_mode,
                "manifest": str(manifest) if manifest else None,
                "sigmas": sigmas,
                "configurations": {
                    name: {"max_attempts": a, "sharpen_methods": m, "retry_scope": scope}
                    for name, (a, m, scope) in configurations(settings).items()
                },
                "results": results,
            },
            indent=2,
        ),
        encoding="utf-8",
    )
    markdown = table(results)
    args.output.with_suffix(".md").write_text(markdown + "\n", encoding="utf-8")
    print(markdown)


if __name__ == "__main__":
    main()
