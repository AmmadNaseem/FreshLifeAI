"""Build the local vector index over the storage sources (RAG).

Reads FRESHLIFE_RAG_SOURCES_PATH (foodkeeper.json, fao_storage.json, fsis_molds.json),
embeds every passage with FRESHLIFE_RAG_EMBEDDING_MODEL at its pinned revision, and
writes FRESHLIFE_RAG_INDEX_PATH plus a .meta.json with the source checksums.

Usage:
  python -m freshlife.ml.knowledge_index [--query apple --query rambutan]
"""

import argparse
import json
from collections import Counter
from datetime import UTC, datetime

from langchain_core.vectorstores import InMemoryVectorStore

from freshlife.core.config import load_settings
from freshlife.infrastructure.knowledge.corpus import load_corpus
from freshlife.infrastructure.knowledge.rag import (
    TransformerEmbeddings,
    build_retriever,
    index_metadata_path,
)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--query", action="append", default=[], help="Names to try afterwards")
    args = parser.parse_args()
    settings = load_settings()
    documents, digests = load_corpus(settings.rag_sources_path)
    counts = Counter(document.metadata["source"] for document in documents)
    print(f"{len(documents)} passages: {dict(counts)}", flush=True)
    store = InMemoryVectorStore(TransformerEmbeddings(settings))
    store.add_documents(documents)
    settings.rag_index_path.parent.mkdir(parents=True, exist_ok=True)
    store.dump(str(settings.rag_index_path))
    index_metadata_path(settings).write_text(
        json.dumps(
            {
                "built_at": datetime.now(UTC).isoformat(),
                "embedding_model": settings.rag_embedding_model,
                "embedding_revision": settings.rag_embedding_revision,
                "pooling": settings.rag_pooling,
                "passages": dict(counts),
                "sources_sha256": digests,
            },
            indent=2,
        ),
        encoding="utf-8",
    )
    print(f"Index written to {settings.rag_index_path}")
    retriever = build_retriever(settings)
    for query in args.query:
        print(f"\n{query}:")
        for passage in retriever.retrieve(query)[:5]:
            print(f"  {passage.score:.3f}  {passage.title}")


if __name__ == "__main__":
    main()
