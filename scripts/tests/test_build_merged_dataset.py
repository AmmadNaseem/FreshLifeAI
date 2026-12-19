import csv
import importlib.util
import json
import sys
from pathlib import Path

import pytest
from PIL import Image, ImageDraw

SCRIPT = Path(__file__).resolve().parents[1] / "build_merged_dataset.py"
SOURCES = Path(__file__).resolve().parents[1] / "merged_dataset" / "sources.json"
spec = importlib.util.spec_from_file_location("build_merged_dataset", SCRIPT)
merge_module = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = merge_module
spec.loader.exec_module(merge_module)


@pytest.fixture
def vocabulary():
    config = json.loads(SOURCES.read_text("utf-8"))
    return merge_module.Vocabulary(config["produce"], config["freshness"], config["skip_tokens"])


@pytest.mark.parametrize(
    ("path", "expected"),
    [
        ("Fresh Banana(1-4)/Banana (1).jpeg", ("Banana", "Fresh")),
        ("Semi_Fresh eggplant(4-8)/x.jpg", ("Eggplant", "Semi-fresh")),
        ("Semi Fresh Bittermelon ( 3-5)/x.jpg", ("Bitter melon", "Semi-fresh")),
        ("fruits-fresh-and-rotten-for-classification/dataset/train/rottenapples/a.png",
         ("Apple", "Rotten")),
        ("Rotten Pineapple(25-35)/x.jpg", ("Pineapple", "Rotten")),
        ("Bad Quality_Fruits/Guava_Bad/IMG_1.jpg", ("Guava", "Rotten")),
        ("FruQ-multi/Kaki/Mild/f.png", ("Persimmon", "Semi-fresh")),
        ("Fresh and Stale/stale_capsicum/c.jpg", ("Bell pepper", "Rotten")),
        ("Mixed Quality_Fruits/Apple/x.jpg", "skipped folder"),
        ("Augmented Image/FreshApple/x.jpg", "skipped folder"),
        ("misc/fresh/x.jpg", "no known kind in path"),
        ("Apple/x.jpg", "no freshness level in path"),
    ],
)
def test_labels_come_from_the_deepest_matching_folder(vocabulary, path, expected):
    assert vocabulary.label(Path(path)) == expected


def picture(path: Path, seed: int, size=(160, 120)) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image = Image.new("RGB", size, (seed * 37 % 255, seed * 91 % 255, seed * 53 % 255))
    draw = ImageDraw.Draw(image)
    for step in range(6):
        x = (seed * 13 + step * 29) % size[0]
        y = (seed * 7 + step * 17) % size[1]
        draw.ellipse((x, y, x + 30, y + 20), fill=((seed + step) * 41 % 255, step * 40, 200))
    image.save(path)


def test_merge_dedupes_labels_splits_and_reports(tmp_path, monkeypatch, vocabulary):
    local = tmp_path / "local"
    picture(local / "Fresh Banana(1-4)" / "Banana (1).jpeg", 1)
    picture(local / "Fresh Banana(1-4)" / "aug_2_Banana (1).jpeg", 2)
    picture(local / "Rotten banana(7-13)" / "b.jpeg", 3)
    picture(local / "Rotten banana(7-13)" / "too_small.jpeg", 4, size=(40, 40))
    # The same picture under another label: the first one read (sorted paths) is kept.
    picture(local / "Fresh Tomato(1-10)" / "copy.jpeg", 3)
    picture(local / "Fresh Tomato(1-10)" / "t.jpeg", 5)
    yolo = tmp_path / "cache" / "veg" / "extracted" / "VegQual"
    (yolo / "data.yaml").parent.mkdir(parents=True)
    (yolo / "data.yaml").write_text("names: ['fresh_potato', 'defected_onion']\n")
    picture(yolo / "train" / "images" / "p1.jpg", 6, size=(400, 300))
    (yolo / "train" / "labels").mkdir(parents=True)
    (yolo / "train" / "labels" / "p1.txt").write_text(
        "0 0.25 0.5 0.4 0.6\n1 0.75 0.5 0.4 0.6\n1 0.5 0.5 0.01 0.01\n"
    )
    (yolo.parent / ".extracted").touch()
    env = {
        "FRESHLIFE_MERGE_OUTPUT_PATH": str(tmp_path / "out"),
        "FRESHLIFE_MERGE_CACHE_PATH": str(tmp_path / "cache"),
        "FRESHLIFE_MERGE_SOURCES_FILE": str(SOURCES),
        "FRESHLIFE_MERGE_MENDELEY_API_URL": "https://example.invalid",
        "FRESHLIFE_MERGE_ZENODO_API_URL": "https://example.invalid",
        "FRESHLIFE_MERGE_FIGSHARE_API_URL": "https://example.invalid",
        "FRESHLIFE_MERGE_HTTP_TIMEOUT_SECONDS": "5",
        "FRESHLIFE_MERGE_USER_AGENT": "test",
        "FRESHLIFE_MERGE_MIN_SIDE": "64",
        "FRESHLIFE_MERGE_MAX_SIDE": "128",
        "FRESHLIFE_MERGE_JPEG_QUALITY": "90",
        "FRESHLIFE_MERGE_NEAR_DUPLICATE_DISTANCE": "4",
        "FRESHLIFE_MERGE_MIN_IMAGES_PER_CLASS": "1",
        "FRESHLIFE_MERGE_MAX_IMAGES_PER_CLASS": "0",
        "FRESHLIFE_MERGE_BOX_PADDING": "0.1",
        "FRESHLIFE_MERGE_MIN_BOX_SIDE": "16",
        "FRESHLIFE_MERGE_VALIDATION_FRACTION": "0.1",
        "FRESHLIFE_TEST_FRACTION": "0.2",
        "FRESHLIFE_SEED": "42",
    }
    for key, value in env.items():
        monkeypatch.setenv(key, value)
    settings = merge_module.MergeSettings(_env_file=None)
    sources = [
        {"id": "local", "type": "local", "path": str(local), "title": "L", "url": "u",
         "licence": "CC BY 4.0"},
        {"id": "veg", "type": "figshare", "yolo": True, "title": "V", "url": "u",
         "licence": "CC BY 4.0"},
        {"id": "absent", "type": "zenodo", "title": "A", "url": "u", "licence": "x"},
    ]
    merge_module.merge(sources, vocabulary, settings, offline=True)
    out = tmp_path / "out"
    rows = list(csv.DictReader((out / "manifest.csv").open(encoding="utf-8")))
    labels = sorted(row["label"] for row in rows)
    assert labels == [
        "Fresh Banana", "Fresh Banana", "Fresh Potato", "Fresh Tomato", "Fresh Tomato",
        "Rotten Onion",
    ]
    augmented = next(row for row in rows if row["path"].startswith("Fresh Banana/aug_2_"))
    original = next(
        row for row in rows if row["path"] == "Fresh Banana/local__Fresh_Banana_1-4_Banana_1.jpg"
    )
    assert augmented["group"] == original["group"]
    crops = [row for row in rows if row["source"] == "veg"]
    assert len({row["group"] for row in crops}) == 1
    assert len({row["split"] for row in crops}) == 1
    assert all(max(Image.open(out / row["path"]).size) <= 128 for row in rows)
    summary = json.loads((out / "summary.json").read_text())
    assert summary["rejected"]["local: duplicate with another label"] == 1
    assert summary["rejected"]["local: smaller than min side"] == 1
    assert summary["rejected"]["veg: box too small"] == 1
    assert summary["sources_missing"] == [{"id": "absent", "reason": "not downloaded"}]
    assert "**L**" in (out / "SOURCES.md").read_text()
    assert not (tmp_path / "out.building").exists()
