"""Download public fruit and vegetable freshness datasets and merge them into one dataset.

The merged dataset uses the same layout as AgriFreshNETDataset, one folder per class named
"<Freshness> <Produce>" (for example "Semi fresh Tomato"), so FRESHLIFE_DATASET_PATH can point
at it. Next to the class folders it writes:

- manifest.csv: one row per image with label, source, licence, original path, hashes, group
  and a group-aware train/validation/test split.
- summary.json: counts per class and source, and what was dropped and why.
- SOURCES.md: attribution for every source used (all are CC BY or as listed on Kaggle).

Every setting comes from the root .env (FRESHLIFE_MERGE_* keys, see .env.example); the list
of sources and the label vocabulary come from FRESHLIFE_MERGE_SOURCES_FILE.

Usage (from the project root):
    python scripts/build_merged_dataset.py                 # download what is missing, then merge
    python scripts/build_merged_dataset.py --only agrifreshnet,fruitnet
    python scripts/build_merged_dataset.py --offline       # merge what is already downloaded
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import os
import random
import re
import shutil
import sys
import urllib.parse
import urllib.request
import zipfile
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from pathlib import Path
from typing import Annotated

from dotenv import load_dotenv
from PIL import Image, ImageOps, UnidentifiedImageError
from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict

ROOT = Path(__file__).resolve().parents[1]
IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".webp", ".bmp", ".tif", ".tiff"}
AUGMENTED = re.compile(r"^aug_\d+_", re.IGNORECASE)
FRESHNESS_FOLDER = {"Fresh": "Fresh", "Semi-fresh": "Semi fresh", "Rotten": "Rotten"}

Fraction = Annotated[float, Field(ge=0, lt=1)]


class MergeSettings(BaseSettings):
    """Values from the root .env; each key is documented in .env.example."""

    model_config = SettingsConfigDict(
        env_prefix="FRESHLIFE_", env_file=ROOT / ".env", extra="ignore"
    )
    merge_output_path: Path
    merge_cache_path: Path
    merge_sources_file: Path
    merge_mendeley_api_url: str
    merge_zenodo_api_url: str
    merge_figshare_api_url: str
    merge_http_timeout_seconds: float = Field(gt=0)
    merge_user_agent: str
    merge_min_side: int = Field(ge=16)
    merge_max_side: int = Field(ge=0)
    merge_jpeg_quality: int = Field(ge=1, le=100)
    merge_near_duplicate_distance: int = Field(ge=-1, le=7)
    merge_min_images_per_class: int = Field(ge=0)
    merge_max_images_per_class: int = Field(ge=0)
    merge_box_padding: float = Field(ge=0, le=1)
    merge_min_box_side: int = Field(ge=8)
    merge_validation_fraction: Fraction
    test_fraction: Fraction
    seed: int

    def resolve(self, path: Path) -> Path:
        return path if path.is_absolute() else ROOT / path


# --------------------------------------------------------------------------- labels


@dataclass
class Vocabulary:
    produce: dict[str, list[str]]
    freshness: dict[str, list[str]]
    skip_tokens: list[str]
    _synonyms: list[tuple[str, str]] = field(init=False)

    def __post_init__(self) -> None:
        pairs = [
            (normalize(word), kind) for kind, words in self.produce.items() for word in words
        ]
        # Longest first, so "pineapple" claims its letters before "apple" can.
        self._synonyms = sorted(pairs, key=lambda pair: len(pair[0]), reverse=True)

    def kinds_in(self, text: str) -> set[str]:
        text = normalize(text)
        taken = [False] * len(text)
        found: set[str] = set()
        for word, kind in self._synonyms:
            for match in re.finditer(re.escape(word), text):
                span = range(match.start(), match.end())
                if any(taken[i] for i in span):
                    continue
                for i in span:
                    taken[i] = True
                found.add(kind)
        return found

    def freshness_in(self, text: str) -> str | None:
        text = normalize(text)
        found = {
            level
            for level, words in self.freshness.items()
            if any(normalize(word) in text for word in words)
        }
        if "Semi-fresh" in found:
            return "Semi-fresh"
        return found.pop() if len(found) == 1 else None

    def skipped(self, text: str) -> bool:
        text = normalize(text)
        return any(normalize(token) in text for token in self.skip_tokens)

    def label(self, relative: Path) -> tuple[str, str] | str:
        """Return (produce, freshness), or the reason the path has no usable label.

        The deepest path component that names exactly one kind (or one freshness level)
        wins, so a dataset root such as "fresh-and-rotten-fruits" never decides a label."""
        if self.skipped(relative.as_posix()):
            return "skipped folder"
        parts = [*relative.parent.parts, relative.stem]
        kind = freshness = None
        for part in reversed(parts):
            if kind is None:
                kinds = self.kinds_in(part)
                if len(kinds) > 1:
                    return "several kinds in one name"
                kind = next(iter(kinds), None)
            if freshness is None:
                freshness = self.freshness_in(part)
        if kind is None:
            return "no known kind in path"
        if freshness is None:
            return "no freshness level in path"
        return kind, freshness


def safe_name(path: Path) -> str:
    return re.sub(r"[^\w\-]+", "_", path.as_posix()).strip("_")


def normalize(text: str) -> str:
    return re.sub(r"[\s_\-.()]+", " ", text.lower()).strip()


# --------------------------------------------------------------------------- downloads


def fetch_json(url: str, settings: MergeSettings) -> dict | list:
    request = urllib.request.Request(url, headers={"User-Agent": settings.merge_user_agent})
    with urllib.request.urlopen(request, timeout=settings.merge_http_timeout_seconds) as reply:
        return json.load(reply)


def download(url: str, target: Path, size: int | None, settings: MergeSettings) -> Path:
    if target.exists() and (size is None or target.stat().st_size == size):
        print(f"  cached {target.name}", flush=True)
        return target
    target.parent.mkdir(parents=True, exist_ok=True)
    partial = target.with_suffix(target.suffix + ".part")
    request = urllib.request.Request(url, headers={"User-Agent": settings.merge_user_agent})
    print(f"  downloading {target.name} ({(size or 0) / 1e6:,.0f} MB)", flush=True)
    with urllib.request.urlopen(request, timeout=settings.merge_http_timeout_seconds) as reply:
        with partial.open("wb") as handle:
            done = 0
            while chunk := reply.read(1 << 20):
                handle.write(chunk)
                done += len(chunk)
                if size and done % (256 << 20) < (1 << 20):
                    print(f"    {done / size:6.1%}", flush=True)
    if size is not None and partial.stat().st_size != size:
        raise OSError(f"{target.name}: got {partial.stat().st_size} bytes, expected {size}")
    partial.replace(target)
    return target


def check_digest(path: Path, algorithm: str, expected: str | None) -> None:
    if not expected:
        return
    digest = hashlib.new(algorithm)
    with path.open("rb") as handle:
        while chunk := handle.read(1 << 20):
            digest.update(chunk)
    if digest.hexdigest() != expected.lower():
        raise OSError(f"{path.name}: {algorithm} mismatch, delete it and run again")


def wanted(name: str, source: dict) -> bool:
    return not source.get("files") or name in source["files"]


def fetch_mendeley(source: dict, folder: Path, settings: MergeSettings) -> list[Path]:
    base = settings.merge_mendeley_api_url.rstrip("/")
    query = urllib.parse.urlencode({"folder_id": "root", "version": source["version"]})
    entries = fetch_json(f"{base}/datasets/{source['dataset']}/files?{query}", settings)
    paths = []
    for entry in entries:
        if not wanted(entry["filename"], source):
            continue
        details = entry["content_details"]
        path = download(details["download_url"], folder / entry["filename"], entry["size"],
                        settings)
        check_digest(path, "sha256", details.get("sha256_hash"))
        paths.append(path)
    return paths


def fetch_zenodo(source: dict, folder: Path, settings: MergeSettings) -> list[Path]:
    base = settings.merge_zenodo_api_url.rstrip("/")
    record = fetch_json(f"{base}/records/{source['record']}", settings)
    paths = []
    for entry in record["files"]:
        if not wanted(entry["key"], source):
            continue
        path = download(entry["links"]["self"], folder / entry["key"], entry["size"], settings)
        algorithm, _, value = entry.get("checksum", "").partition(":")
        check_digest(path, algorithm or "md5", value or None)
        paths.append(path)
    return paths


def fetch_figshare(source: dict, folder: Path, settings: MergeSettings) -> list[Path]:
    base = settings.merge_figshare_api_url.rstrip("/")
    article = fetch_json(f"{base}/articles/{source['article']}", settings)
    paths = []
    for entry in article["files"]:
        if not wanted(entry["name"], source):
            continue
        path = download(entry["download_url"], folder / entry["name"], entry["size"], settings)
        check_digest(path, "md5", entry.get("supplied_md5") or entry.get("computed_md5"))
        paths.append(path)
    return paths


def fetch_kaggle(source: dict, folder: Path, settings: MergeSettings) -> list[Path]:
    # kagglehub keeps its download here; prepare_source reads the images in place.
    os.environ["KAGGLEHUB_CACHE"] = str(folder)
    try:
        import kagglehub
    except ImportError:
        raise RuntimeError("pip install kagglehub to download Kaggle sources") from None
    if not (os.environ.get("KAGGLE_USERNAME") and os.environ.get("KAGGLE_KEY")) and not (
        Path.home() / ".kaggle" / "kaggle.json"
    ).exists():
        raise RuntimeError("set KAGGLE_USERNAME and KAGGLE_KEY in .env (kaggle.com > Settings)")
    return [Path(kagglehub.dataset_download(source["slug"]))]


FETCHERS = {
    "mendeley": fetch_mendeley,
    "zenodo": fetch_zenodo,
    "figshare": fetch_figshare,
    "kaggle": fetch_kaggle,
}


def safe_extract(archive: Path, target: Path) -> None:
    marker = target / ".extracted"
    if marker.exists():
        return
    print(f"  extracting {archive.name}", flush=True)
    root = target.resolve()
    with zipfile.ZipFile(archive) as bundle:
        for member in bundle.infolist():
            destination = (target / member.filename).resolve()
            if not destination.is_relative_to(root):
                raise OSError(f"{archive.name}: unsafe path {member.filename}")
        bundle.extractall(target)
    for inner in sorted(target.rglob("*.zip")):
        safe_extract(inner, inner.with_suffix(""))
    marker.touch()


def prepare_source(source: dict, settings: MergeSettings, offline: bool) -> Path | None:
    """Return the folder that holds the source's images, downloading if needed."""
    if source["type"] == "local":
        path = settings.resolve(Path(source["path"]))
        return path if path.is_dir() else None
    folder = settings.resolve(settings.merge_cache_path) / source["id"]
    downloads = folder / "downloads"
    # kagglehub unpacks into its own cache, so Kaggle images are read where they land.
    images = downloads if source["type"] == "kaggle" else folder / "extracted"
    if offline:
        return images if images.is_dir() else None
    for item in FETCHERS[source["type"]](source, downloads, settings):
        if item.is_file() and item.suffix.lower() == ".zip":
            safe_extract(item, images / item.stem)
    return images


# --------------------------------------------------------------------------- images


@dataclass
class Candidate:
    source: dict
    relative: Path
    produce: str
    freshness: str
    image: Image.Image
    group: str
    name: str


def load_image(path: Path) -> Image.Image:
    with Image.open(path) as image:
        return ImageOps.exif_transpose(image).convert("RGB")


def yolo_classes(root: Path, source: dict) -> list[str]:
    import yaml

    for config in sorted(root.rglob("data.yaml")):
        names = yaml.safe_load(config.read_text(encoding="utf-8")).get("names")
        if isinstance(names, dict):
            return [names[key] for key in sorted(names)]
        if names:
            return list(names)
    raise ValueError(f"{source['id']}: no data.yaml with class names")


def iter_candidates(source: dict, root: Path, vocabulary: Vocabulary, settings: MergeSettings,
                    rejected: Counter):
    classes = yolo_classes(root, source) if source.get("yolo") else None
    for path in sorted(root.rglob("*")):
        if path.suffix.lower() not in IMAGE_SUFFIXES or not path.is_file():
            continue
        relative = path.relative_to(root)
        if classes is None:
            label = vocabulary.label(relative)
            if isinstance(label, str):
                rejected[f"{source['id']}: {label}"] += 1
                continue
            try:
                image = load_image(path)
            except (OSError, UnidentifiedImageError):
                rejected[f"{source['id']}: unreadable"] += 1
                continue
            # Keep AgriFreshNET's "aug_<n>_" prefix in front, so the project's own
            # original_group() still ties an augmented copy to its original photo.
            augmented = AUGMENTED.match(path.name)
            prefix = augmented.group(0) if augmented else ""
            original = relative.with_name(path.name[len(prefix):]).with_suffix("")
            stem = safe_name(original)
            yield Candidate(source, relative, *label, image, f"{source['id']}:{stem.lower()}",
                            f"{prefix}{source['id']}__{stem}")
        else:
            yield from yolo_crops(source, path, relative, classes, vocabulary, settings, rejected)


def yolo_crops(source, path, relative, classes, vocabulary, settings, rejected):
    if vocabulary.skipped(relative.as_posix()):
        rejected[f"{source['id']}: skipped folder"] += 1
        return
    labels = path.parent.parent / "labels" / f"{path.stem}.txt"
    if not labels.exists():
        rejected[f"{source['id']}: image without label file"] += 1
        return
    try:
        image = load_image(path)
    except (OSError, UnidentifiedImageError):
        rejected[f"{source['id']}: unreadable"] += 1
        return
    width, height = image.size
    stem = safe_name(relative.with_suffix(""))
    for index, line in enumerate(labels.read_text().split("\n")):
        values = line.split()
        if len(values) < 5:
            continue
        label = vocabulary.label(Path(classes[int(values[0])]))
        if isinstance(label, str):
            rejected[f"{source['id']}: box {label}"] += 1
            continue
        cx, cy, bw, bh = (float(value) for value in values[1:5])
        pad = settings.merge_box_padding
        box = (
            max(0, round((cx - bw / 2 * (1 + pad)) * width)),
            max(0, round((cy - bh / 2 * (1 + pad)) * height)),
            min(width, round((cx + bw / 2 * (1 + pad)) * width)),
            min(height, round((cy + bh / 2 * (1 + pad)) * height)),
        )
        if min(box[2] - box[0], box[3] - box[1]) < settings.merge_min_box_side:
            rejected[f"{source['id']}: box too small"] += 1
            continue
        # Every crop of one photo shares a group, so a split never divides a photo.
        yield Candidate(source, relative, *label, image.crop(box), f"{source['id']}:{stem}",
                        f"{source['id']}__{stem}__box{index}")


def difference_hash(image: Image.Image) -> int:
    small = image.convert("L").resize((9, 8), Image.Resampling.LANCZOS)
    pixels = small.tobytes()
    bits = 0
    for row in range(8):
        for column in range(8):
            left, right = pixels[row * 9 + column], pixels[row * 9 + column + 1]
            bits = (bits << 1) | (left > right)
    return bits


class NearDuplicateIndex:
    """Finds 64-bit hashes within a Hamming distance below 8: by the pigeonhole principle a
    near copy matches at least one of the eight bytes exactly."""

    def __init__(self, distance: int) -> None:
        self.distance = distance
        self.buckets: list[dict[int, list[tuple[int, str]]]] = [defaultdict(list)
                                                                 for _ in range(8)]

    def find(self, value: int) -> str | None:
        if self.distance < 0:
            return None
        for position, bucket in enumerate(self.buckets):
            for other, label in bucket.get((value >> (8 * position)) & 0xFF, ()):
                if (value ^ other).bit_count() <= self.distance:
                    return label
        return None

    def add(self, value: int, label: str) -> None:
        for position, bucket in enumerate(self.buckets):
            bucket[(value >> (8 * position)) & 0xFF].append((value, label))


def split_for(group: str, settings: MergeSettings) -> str:
    digest = hashlib.sha256(f"{settings.seed}:{group}".encode()).digest()
    position = int.from_bytes(digest[:8], "big") / 2**64
    if position < settings.test_fraction:
        return "test"
    if position < settings.test_fraction + settings.merge_validation_fraction:
        return "validation"
    return "train"


def resized(image: Image.Image, settings: MergeSettings) -> Image.Image:
    if settings.merge_max_side and max(image.size) > settings.merge_max_side:
        image = image.copy()
        image.thumbnail((settings.merge_max_side, settings.merge_max_side),
                        Image.Resampling.LANCZOS)
    return image


# --------------------------------------------------------------------------- merge


def class_name(produce: str, freshness: str) -> str:
    return f"{FRESHNESS_FOLDER[freshness]} {produce}"


def merge(sources: list[dict], vocabulary: Vocabulary, settings: MergeSettings,
          offline: bool) -> dict:
    output = settings.resolve(settings.merge_output_path)
    staging = output.with_name(output.name + ".building")
    if staging.exists():
        shutil.rmtree(staging)
    staging.mkdir(parents=True)
    rows: list[dict] = []
    rejected: Counter = Counter()
    exact: dict[str, str] = {}
    near = NearDuplicateIndex(settings.merge_near_duplicate_distance)
    used, missing = [], []
    for source in sources:
        print(f"[{source['id']}] {source['title']}", flush=True)
        try:
            root = prepare_source(source, settings, offline)
        except Exception as error:  # noqa: BLE001 - one failed source must not stop the rest
            print(f"  skipped: {error}", flush=True)
            missing.append({"id": source["id"], "reason": str(error)})
            continue
        if root is None:
            print("  skipped: not downloaded", flush=True)
            missing.append({"id": source["id"], "reason": "not downloaded"})
            continue
        before = len(rows)
        for candidate in iter_candidates(source, root, vocabulary, settings, rejected):
            label = class_name(candidate.produce, candidate.freshness)
            if min(candidate.image.size) < settings.merge_min_side:
                rejected[f"{source['id']}: smaller than min side"] += 1
                continue
            image = resized(candidate.image, settings)
            pixels = hashlib.sha256(image.tobytes()).hexdigest()
            dhash = difference_hash(image)
            earlier = exact.get(pixels) or near.find(dhash)
            if earlier is not None:
                reason = "duplicate" if earlier == label else "duplicate with another label"
                rejected[f"{source['id']}: {reason}"] += 1
                continue
            exact[pixels] = label
            near.add(dhash, label)
            folder = staging / label
            folder.mkdir(exist_ok=True)
            target = folder / f"{candidate.name}.jpg"
            image.save(target, "JPEG", quality=settings.merge_jpeg_quality, optimize=True)
            rows.append({
                "path": target.relative_to(staging).as_posix(),
                "label": label,
                "produce": candidate.produce,
                "freshness": candidate.freshness,
                "source": source["id"],
                "licence": source["licence"],
                "original_path": candidate.relative.as_posix(),
                "group": candidate.group,
                "split": split_for(candidate.group, settings),
                "width": image.width,
                "height": image.height,
                "pixel_sha256": pixels,
                "dhash": f"{dhash:016x}",
            })
            if len(rows) % 2000 == 0:
                print(f"  {len(rows):,} images so far", flush=True)
        added = len(rows) - before
        print(f"  added {added:,} images", flush=True)
        if added:
            used.append(source)
    rows, dropped_classes = balance(rows, staging, settings)
    write_reports(staging, rows, rejected, dropped_classes, used, missing, settings)
    if output.exists():
        shutil.rmtree(output)
    staging.replace(output)
    return {"output": str(output), "images": len(rows)}


def balance(rows: list[dict], staging: Path, settings: MergeSettings):
    by_label: dict[str, list[dict]] = defaultdict(list)
    for row in rows:
        by_label[row["label"]].append(row)
    kept, dropped = [], {}
    rng = random.Random(settings.seed)
    for label, items in sorted(by_label.items()):
        if len(items) < settings.merge_min_images_per_class:
            dropped[label] = len(items)
            shutil.rmtree(staging / label)
            continue
        cap = settings.merge_max_images_per_class
        if cap and len(items) > cap:
            rng.shuffle(items)
            for row in items[cap:]:
                (staging / row["path"]).unlink()
            items = sorted(items[:cap], key=lambda row: row["path"])
        kept.extend(items)
    return kept, dropped


def write_reports(staging, rows, rejected, dropped_classes, used, missing, settings) -> None:
    with (staging / "manifest.csv").open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=list(rows[0]) if rows else ["path"])
        writer.writeheader()
        writer.writerows(rows)
    per_class = Counter(row["label"] for row in rows)
    per_source = Counter(row["source"] for row in rows)
    per_split = Counter(row["split"] for row in rows)
    kinds = sorted({row["produce"] for row in rows})
    summary = {
        "images": len(rows),
        "classes": len(per_class),
        "kinds": kinds,
        "per_class": dict(sorted(per_class.items())),
        "per_source": dict(sorted(per_source.items())),
        "per_split": dict(sorted(per_split.items())),
        "dropped_classes_below_minimum": dropped_classes,
        "rejected": dict(sorted(rejected.items())),
        "sources_missing": missing,
        "settings": json.loads(settings.model_dump_json()),
    }
    (staging / "summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    lines = [
        "# Sources of the merged FreshLife dataset",
        "",
        "Every image in this folder comes from one of these public datasets. Credit them when",
        "you publish results, and check each licence before you share the images.",
        "",
    ]
    for source in used:
        lines.append(f"- **{source['title']}**: {source['url']} (licence: {source['licence']}, "
                     f"{per_source[source['id']]:,} images)")
    (staging / "SOURCES.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--only", help="comma-separated source ids to use")
    parser.add_argument("--offline", action="store_true",
                        help="use only sources already downloaded")
    parser.add_argument("--list", action="store_true", help="list the sources and exit")
    args = parser.parse_args()
    load_dotenv(ROOT / ".env")  # exposes KAGGLE_USERNAME / KAGGLE_KEY to kagglehub
    settings = MergeSettings()
    config = json.loads(settings.resolve(settings.merge_sources_file).read_text("utf-8"))
    vocabulary = Vocabulary(config["produce"], config["freshness"], config["skip_tokens"])
    sources = config["sources"]
    if args.list:
        for source in sources:
            print(f"{source['id']:18} {source['type']:9} {source['title']}")
        return 0
    if args.only:
        chosen = set(args.only.split(","))
        unknown = chosen - {source["id"] for source in sources}
        if unknown:
            parser.error(f"unknown source ids: {', '.join(sorted(unknown))}")
        sources = [source for source in sources if source["id"] in chosen]
    result = merge(sources, vocabulary, settings, args.offline)
    summary = json.loads((Path(result["output"]) / "summary.json").read_text("utf-8"))
    print(f"\nWrote {summary['images']:,} images in {summary['classes']} classes "
          f"({len(summary['kinds'])} kinds) to {result['output']}")
    for label, count in summary["per_class"].items():
        print(f"  {count:6,}  {label}")
    if summary["dropped_classes_below_minimum"]:
        print(f"Dropped small classes: {summary['dropped_classes_below_minimum']}")
    if summary["sources_missing"]:
        print(f"Sources not used: {summary['sources_missing']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
