"""End-to-end check on photos of produce outside the trained classes.

Runs the real assessment pipeline (CLIP gate, open-set check, CLIP vocabulary, the
vision language model and retrieval) on one folder per kind, named after the produce
(for example "Apple Braeburn" or "Pepper Red"), and reports how often the item was
sent to the estimate branch, estimated or abstained, and how often the estimated name
matches the folder's produce. Cloud calls are paced with --delay to respect free-tier
rate limits.

Usage:
  python -m freshlife.ml.unknown_eval --unknown artifacts/open_set/unknown --per-kind 3
"""

import argparse
import json
import time
from collections import Counter
from pathlib import Path

from freshlife.application.produce import NotProduceError
from freshlife.core.bootstrap import build_gate, build_pipeline
from freshlife.core.config import ROOT, load_settings
from freshlife.infrastructure.knowledge.vocabulary import ProduceVocabulary
from freshlife.ml.open_set import folder_images


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--unknown", type=Path, required=True)
    parser.add_argument("--per-kind", type=int, default=3, help="0 uses every photo")
    parser.add_argument("--delay", type=float, default=4.0, help="Seconds between photos")
    parser.add_argument("--output", type=Path, default=ROOT / "artifacts/open_set/unknown_eval")
    args = parser.parse_args()
    settings = load_settings()
    vocabulary = ProduceVocabulary(settings.produce_vocabulary_path)
    pipeline = build_pipeline(settings, build_gate(settings))
    directory = args.unknown if args.unknown.is_absolute() else ROOT / args.unknown
    seen: Counter[str] = Counter()
    rows = []
    for path, kind in folder_images(directory):
        if args.per_kind and seen[kind] >= args.per_kind:
            continue
        seen[kind] += 1
        truth = vocabulary.canonical(kind)
        started = time.perf_counter()
        try:
            report = pipeline.run(path.read_bytes())
        except (NotProduceError, ValueError) as error:
            rows.append(
                {
                    "path": str(path),
                    "kind": kind,
                    "truth": truth,
                    "status": "rejected",
                    "detail": str(error),
                }
            )
            continue
        estimate = report.estimate
        name = estimate.name if estimate else None
        rows.append(
            {
                "path": str(path),
                "kind": kind,
                "truth": truth,
                "status": report.status,
                "routed_unknown": report.open_set is not None and not report.open_set.supported,
                "classifier": f"{report.prediction.produce}|{report.prediction.freshness}"
                if report.prediction
                else None,
                "estimate": name,
                "estimate_correct": name is not None and vocabulary.canonical(name) == truth,
                "freshness": estimate.freshness if estimate else None,
                "agreement": estimate.agreement if estimate else None,
                "vision_model": estimate.vision_model if estimate else None,
                "candidates": [c.name for c in estimate.candidates] if estimate else [],
                "advice_grounding": report.storage.grounding if report.storage else None,
                "seconds": round(time.perf_counter() - started, 2),
            }
        )
        print(json.dumps(rows[-1]), flush=True)
        time.sleep(args.delay)
    summary = summarize(rows)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.with_suffix(".json").write_text(
        json.dumps({"summary": summary, "rows": rows}, indent=2), encoding="utf-8"
    )
    args.output.with_suffix(".md").write_text(markdown(summary), encoding="utf-8")
    print(markdown(summary))


def summarize(rows: list[dict]) -> dict:
    total = len(rows)
    estimated = [row for row in rows if row["status"] == "estimated"]

    def share(part, whole):
        return round(part / whole, 4) if whole else None

    return {
        "photos": total,
        "kinds": len({row["kind"] for row in rows}),
        "rejected_by_gate": share(sum(row["status"] == "rejected" for row in rows), total),
        "routed_to_estimate": share(sum(bool(row.get("routed_unknown")) for row in rows), total),
        "wrongly_verified_as_trained": share(
            sum(row["status"] == "verified" for row in rows), total
        ),
        "estimated": share(len(estimated), total),
        "abstained": share(
            sum(bool(row.get("routed_unknown")) and row["status"] == "uncertain" for row in rows),
            total,
        ),
        "name_correct_of_estimated": share(
            sum(row["estimate_correct"] for row in estimated), len(estimated)
        ),
        "name_correct_of_all": share(
            sum(row.get("estimate_correct", False) for row in rows), total
        ),
        "freshness_of_estimated": dict(Counter(str(row["freshness"]) for row in estimated)),
        "advice_retrieved_of_estimated": share(
            sum(row["advice_grounding"] == "retrieved" for row in estimated), len(estimated)
        ),
        "seconds_per_photo": round(sum(row.get("seconds", 0) for row in rows) / total, 2)
        if total
        else None,
    }


def markdown(summary: dict) -> str:
    lines = ["# Photos of produce outside the trained classes", ""]
    for key, value in summary.items():
        text = f"{value:.1%}" if isinstance(value, float) and key != "seconds_per_photo" else value
        lines.append(f"- {key.replace('_', ' ')}: {text}")
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    main()
