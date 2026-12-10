"""Calibrate the colour-consistency check: how much of a Fresh item looks discoloured?

Measures the spoilage map's discoloured share (the same colour and texture analysis the
pipeline uses) on held-out test photos of every class, and suggests
FRESHLIFE_FRESH_MAX_DISCOLOURED_PERCENT as the FRESHLIFE_OPEN_SET_TARGET_ACCEPT quantile
of truly Fresh photos, so that share of Fresh photos keeps passing.

Usage:
  python -m freshlife.ml.colour_check --manifest artifacts/comparison-dinov2-small/manifest.json
"""

import argparse
import json
from collections import defaultdict
from pathlib import Path

import numpy as np

from freshlife.core.config import ROOT, load_settings
from freshlife.infrastructure.vision.processing import decode_image
from freshlife.infrastructure.vision.spoilage import OcclusionSpoilageExplainer
from freshlife.ml.blur_benchmark import test_images


class NoScorer:
    """The colour analysis needs no classifier."""

    ready = False

    def spoilage_scores(self, images):
        raise RuntimeError("Not used by the colour analysis.")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--manifest", type=Path, required=True)
    parser.add_argument("--limit-per-class", type=int, default=0, help="0 uses every image")
    args = parser.parse_args()
    settings = load_settings()
    manifest = args.manifest if args.manifest.is_absolute() else ROOT / args.manifest
    explainer = OcclusionSpoilageExplainer(settings, NoScorer())
    areas: dict[str, list[float]] = defaultdict(list)
    skipped = 0
    for path, label in test_images(settings, manifest, args.limit_per_class):
        result = explainer.explain_colour(decode_image(path.read_bytes(), settings))
        if result is None or result.affected_area_percent is None:
            skipped += 1
            continue
        areas[label].append(result.affected_area_percent)
    by_freshness: dict[str, list[float]] = defaultdict(list)
    for label, values in areas.items():
        by_freshness[label.split("|")[1]] += values
    target = settings.open_set_target_accept
    limit = float(np.quantile(by_freshness["Fresh"], target))
    lines = [
        "# Colour-consistency calibration",
        "",
        f"Suggested: FRESHLIFE_FRESH_MAX_DISCOLOURED_PERCENT={limit:.1f} "
        f"(keeps {target:.0%} of truly Fresh test photos)",
        f"Photos without a separable foreground (check skipped): {skipped}",
        "",
        "| class | photos | median % | 90th % | above the limit |",
        "|---|---|---|---|---|",
    ]
    for label, values in sorted(
        list(areas.items()) + [(f"all {key}", value) for key, value in by_freshness.items()]
    ):
        data = np.array(values)
        lines.append(
            f"| {label} | {len(data)} | {np.median(data):.1f} | {np.quantile(data, 0.9):.1f} "
            f"| {np.mean(data > limit):.1%} |"
        )
    report = "\n".join(lines) + "\n"
    output = ROOT / "artifacts/colour_check"
    output.with_suffix(".md").write_text(report, encoding="utf-8")
    output.with_suffix(".json").write_text(
        json.dumps({"limit": limit, "areas": areas, "skipped": skipped}, indent=2),
        encoding="utf-8",
    )
    print(report)


if __name__ == "__main__":
    main()
