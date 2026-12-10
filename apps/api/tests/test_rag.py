"""Retrieval index over the storage sources: corpus parsing and the vector store."""

import json
import shutil

import numpy as np
from langchain_core.embeddings import Embeddings
from langchain_core.vectorstores import InMemoryVectorStore

from freshlife.core.config import load_settings
from freshlife.infrastructure.knowledge.corpus import FOODKEEPER, load_corpus
from freshlife.infrastructure.knowledge.rag import VectorStorageRetriever, index_metadata_path


def cells(row: dict) -> list[dict]:
    return [{key: value} for key, value in row.items()]


FOODKEEPER_SAMPLE = {
    "sheets": [
        {
            "name": "Category",
            "data": [
                cells({"ID": 18, "Category_Name": "Produce", "Subcategory_Name": "Fresh Fruits"}),
                cells({"ID": 2, "Category_Name": "Baked Goods", "Subcategory_Name": "Bakery"}),
            ],
        },
        {
            "name": "Product",
            "data": [
                cells(
                    {
                        "ID": 250,
                        "Category_ID": 18,
                        "Name": "Apples",
                        "Name_subtitle": None,
                        "Keywords": "Apples",
                        "Pantry_Min": 3.0,
                        "Pantry_Max": 3.0,
                        "Pantry_Metric": "Weeks",
                        "Refrigerate_Min": 4.0,
                        "Refrigerate_Max": 6.0,
                        "Refrigerate_Metric": "Weeks",
                        "Freeze_Metric": "Not Recommended",
                    }
                ),
                cells(
                    {
                        "ID": 40,
                        "Category_ID": 2,
                        "Name": "Pies",
                        "Name_subtitle": "apple",
                        "Keywords": "Pie",
                        "Refrigerate_Min": 2.0,
                        "Refrigerate_Max": 3.0,
                        "Refrigerate_Metric": "Days",
                    }
                ),
                cells({"ID": 41, "Category_ID": 18, "Name": "Empty", "Keywords": None}),
            ],
        },
    ]
}


class WordEmbeddings(Embeddings):
    """Bag-of-words vectors over a tiny vocabulary: deterministic and offline."""

    WORDS = ["apple", "pie", "lychee", "storage", "fao", "mold", "group", "pantry"]

    def _vector(self, text: str) -> list[float]:
        lowered = text.lower()
        vector = np.array([lowered.count(word) for word in self.WORDS], dtype=float) + 1e-3
        return (vector / np.linalg.norm(vector)).tolist()

    def embed_documents(self, texts):
        return [self._vector(text) for text in texts]

    def embed_query(self, text):
        return self._vector(text)


def sources(tmp_path):
    settings = load_settings()
    shutil.copytree(settings.rag_sources_path, tmp_path, dirs_exist_ok=True)
    (tmp_path / FOODKEEPER).write_text(json.dumps(FOODKEEPER_SAMPLE), encoding="utf-8")
    return tmp_path


def test_corpus_has_every_source_with_structured_facts(tmp_path):
    documents, digests = load_corpus(sources(tmp_path))
    by_id = {document.id: document for document in documents}
    apples = by_id["foodkeeper-250"].metadata
    assert apples["facts"]["category"] == "Produce / Fresh Fruits"
    assert apples["facts"]["shelf_life"] == [
        {"place": "pantry", "duration": "3 Weeks", "note": None},
        {"place": "refrigerator", "duration": "4-6 Weeks", "note": None},
        {"place": "freezer", "duration": "Not Recommended", "note": None},
    ]
    assert "foodkeeper-41" not in by_id  # no storage times
    assert by_id["foodkeeper-40"].metadata["facts"]["product"] == "Pies (apple)"
    sources_seen = {document.metadata["source"] for document in documents}
    assert {"foodkeeper", "fao_storage", "fao_group", "fsis_molds"} <= sources_seen
    assert set(digests) == {"foodkeeper.json", "fao_storage.json", "fsis_molds.json"}


def test_fao_table_restores_lost_range_dashes():
    data = json.loads(
        (load_settings().rag_sources_path / "fao_storage.json").read_text(encoding="utf-8")
    )
    rows = {row["product"]: row for row in data["rows"]}
    assert rows["Pineapples"]["storage_life"] == "2-4 weeks"
    assert rows["Pineapples"]["storage_life_as_printed"] == "24 weeks"
    assert rows["Pummelo"]["storage_life"] == "12 weeks"


def test_vector_index_round_trip_and_score_threshold(tmp_path):
    documents, _ = load_corpus(sources(tmp_path / "sources"))
    settings = load_settings(rag_index_path=tmp_path / "index.json", rag_min_score=0.5)
    store = InMemoryVectorStore(WordEmbeddings())
    store.add_documents(documents)
    store.dump(str(settings.rag_index_path))
    index_metadata_path(settings).write_text(
        json.dumps(
            {
                "embedding_model": settings.rag_embedding_model,
                "embedding_revision": settings.rag_embedding_revision,
            }
        ),
        encoding="utf-8",
    )
    retriever = VectorStorageRetriever(settings, WordEmbeddings())
    assert retriever.ready
    found = retriever.retrieve("apple")
    assert found and all(item.score >= 0.5 for item in found)
    assert "foodkeeper-250" in {item.id for item in found}


def test_missing_index_is_not_ready(tmp_path):
    settings = load_settings(rag_index_path=tmp_path / "absent.json")
    retriever = VectorStorageRetriever(settings, WordEmbeddings())
    assert not retriever.ready and retriever.retrieve("apple") == []
