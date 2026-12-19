"""Turns the storage sources into retrieval passages, each with structured facts.

Sources (under FRESHLIFE_RAG_SOURCES_PATH):
- foodkeeper.json: the USDA FSIS FoodKeeper data, unchanged
  (https://www.fsis.usda.gov/shared/data/EN/foodkeeper.json), every product.
- fao_storage.json: FAO's recommended storage conditions and compatibility groups.
- fsis_molds.json: USDA FSIS "Molds on Food" handling for fruits and vegetables.
"""

import hashlib
import json
from pathlib import Path

from langchain_core.documents import Document

FOODKEEPER = "foodkeeper.json"
FAO = "fao_storage.json"
FSIS = "fsis_molds.json"

# FoodKeeper column prefixes, and the place each one describes.
PLACES = [
    ("Pantry", "Pantry_tips", "pantry"),
    ("DOP_Pantry", "DOP_Pantry_tips", "pantry, from purchase"),
    ("Pantry_After_Opening", None, "pantry, after opening"),
    ("Refrigerate", "Refrigerate_tips", "refrigerator"),
    ("DOP_Refrigerate", "DOP_Refrigerate_tips", "refrigerator, from purchase"),
    ("Refrigerate_After_Opening", None, "refrigerator, after opening"),
    ("Refrigerate_After_Thawing", None, "refrigerator, after thawing"),
    ("Freeze", "Freeze_Tips", "freezer"),
    ("DOP_Freeze", "DOP_Freeze_Tips", "freezer, from purchase"),
]


def _row(cells: list[dict]) -> dict:
    return {key: value for cell in cells for key, value in cell.items()}


def _number(value) -> str:
    return f"{float(value):g}"


def _duration(row: dict, prefix: str) -> str | None:
    low, high = row.get(f"{prefix}_Min"), row.get(f"{prefix}_Max")
    metric = row.get(f"{prefix}_Metric")
    if not metric:
        return None
    if low in (None, "") and high in (None, ""):
        return str(metric)
    if low in (None, "") or high in (None, "") or float(low) == float(high):
        return f"{_number(high if low in (None, '') else low)} {metric}"
    return f"{_number(low)}-{_number(high)} {metric}"


def foodkeeper_passages(data: dict, title: str) -> list[Document]:
    sheets = {sheet["name"]: sheet["data"] for sheet in data["sheets"]}
    categories = {}
    for cells in sheets["Category"]:
        row = _row(cells)
        name = " / ".join(
            str(value) for value in (row.get("Category_Name"), row.get("Subcategory_Name")) if value
        )
        categories[row["ID"]] = name
    passages = []
    for cells in sheets["Product"]:
        row = _row(cells)
        if not row.get("Name"):
            continue
        product = str(row["Name"]).strip()
        subtitle = str(row.get("Name_subtitle") or "").strip()
        windows = []
        for prefix, tips, place in PLACES:
            duration = _duration(row, prefix)
            if duration:
                note = str(row.get(tips) or "").strip() if tips else ""
                windows.append({"place": place, "duration": duration, "note": note or None})
        if not windows:
            continue
        category = categories.get(row.get("Category_ID"), "")
        name = f"{product} ({subtitle})" if subtitle else product
        lines = [f"USDA FoodKeeper: {name}. Category: {category}."]
        if row.get("Keywords"):
            lines.append(f"Keywords: {row['Keywords']}.")
        lines += [
            f"{window['place'].capitalize()}: {window['duration']}."
            + (f" {window['note']}" if window["note"] else "")
            for window in windows
        ]
        passages.append(
            Document(
                id=f"foodkeeper-{row['ID']}",
                page_content=" ".join(lines),
                metadata={
                    "source": "foodkeeper",
                    "title": f"{title}: {name}",
                    "facts": {
                        "product": name,
                        "keywords": str(row.get("Keywords") or ""),
                        "category": category,
                        "shelf_life": windows,
                    },
                },
            )
        )
    return passages


def fao_passages(data: dict) -> list[Document]:
    passages = []
    for index, row in enumerate(data["rows"]):
        text = (
            f"FAO recommended storage for {row['product']}: {row['temperature_c']} °C, "
            f"{row['relative_humidity_percent']}% relative humidity, approximate storage "
            f"life {row['storage_life']}."
        )
        passages.append(
            Document(
                id=f"fao-{index}",
                page_content=text,
                metadata={
                    "source": "fao_storage",
                    "title": f"FAO storage table: {row['product']}",
                    "facts": dict(row),
                },
            )
        )
    for group, details in data["compatibility_groups"].items():
        passages.append(
            Document(
                id=f"fao-group-{group}",
                page_content=(
                    f"FAO compatibility group {group}: {details['conditions']} "
                    f"Products: {details['products']}."
                ),
                metadata={
                    "source": "fao_group",
                    "title": f"FAO compatibility group {group}",
                    "facts": {
                        "group": group,
                        "conditions": details["conditions"],
                        "product": details["products"],
                    },
                },
            )
        )
    passages.append(
        Document(
            id="fao-ethylene",
            page_content=f"FAO on storing produce together: {data['ethylene']}",
            metadata={
                "source": "fao_general",
                "title": "FAO: storing produce together",
                "facts": {"note": data["ethylene"]},
            },
        )
    )
    return passages


def fsis_passages(data: dict) -> list[Document]:
    passages = [
        Document(
            id=f"fsis-{rule['texture']}",
            page_content=f"USDA FSIS mold guidance: {rule['food']}. {rule['handling']} "
            f"{rule['reason']}",
            metadata={
                "source": "fsis_molds",
                "title": f"USDA FSIS mold guidance: {rule['texture']} produce",
                "facts": {
                    "texture": rule["texture"],
                    "handling": rule["handling"],
                    "product": rule["food"],
                },
            },
        )
        for rule in data["rules"]
    ]
    passages.append(
        Document(
            id="fsis-steps",
            page_content="USDA FSIS, when you see moldy food: " + " ".join(data["steps"]),
            metadata={
                "source": "fsis_general",
                "title": "USDA FSIS: handling moldy food",
                "facts": {"steps": data["steps"]},
            },
        )
    )
    return passages


def load_corpus(directory: Path) -> tuple[list[Document], dict[str, str]]:
    """All passages, and the SHA-256 of each source file (recorded with the index)."""
    paths = {name: directory / name for name in (FOODKEEPER, FAO, FSIS)}
    if missing := [str(path) for path in paths.values() if not path.is_file()]:
        raise FileNotFoundError(f"Missing storage sources: {', '.join(missing)}")
    contents = {name: path.read_bytes() for name, path in paths.items()}
    foodkeeper = json.loads(contents[FOODKEEPER])
    documents = [
        *foodkeeper_passages(foodkeeper, "USDA FoodKeeper"),
        *fao_passages(json.loads(contents[FAO])),
        *fsis_passages(json.loads(contents[FSIS])),
    ]
    digests = {name: hashlib.sha256(value).hexdigest() for name, value in contents.items()}
    return documents, digests
