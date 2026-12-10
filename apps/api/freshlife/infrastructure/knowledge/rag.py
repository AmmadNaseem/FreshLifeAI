"""StorageRetriever adapter: a local LangChain vector store over the storage sources,
embedded with a pinned Hugging Face sentence-embedding model."""

import json
import logging
from threading import Lock

import numpy as np
from langchain_core.embeddings import Embeddings
from langchain_core.vectorstores import InMemoryVectorStore

from freshlife.core.config import Settings
from freshlife.domain.models import RetrievedPassage

logger = logging.getLogger(__name__)


class TransformerEmbeddings(Embeddings):
    """Sentence embeddings from a transformers encoder, L2-normalised."""

    def __init__(self, settings: Settings):
        self.settings = settings
        self._lock = Lock()
        self._model = None

    def _load(self):
        with self._lock:
            if self._model is None:
                import torch
                from transformers import AutoModel, AutoTokenizer

                settings = self.settings
                token = settings.hf_token.get_secret_value() if settings.hf_token else None
                name, revision = settings.rag_embedding_model, settings.rag_embedding_revision
                tokenizer = AutoTokenizer.from_pretrained(name, revision=revision, token=token)
                model = AutoModel.from_pretrained(name, revision=revision, token=token).eval()
                device = "cuda" if torch.cuda.is_available() else "cpu"
                self._model = (tokenizer, model.to(device), device)
        return self._model

    def _embed(self, texts: list[str]) -> list[list[float]]:
        import torch

        tokenizer, model, device = self._load()
        rows = []
        for start in range(0, len(texts), self.settings.rag_batch_size):
            batch = tokenizer(
                texts[start : start + self.settings.rag_batch_size],
                padding=True,
                truncation=True,
                return_tensors="pt",
            ).to(device)
            with torch.inference_mode():
                hidden = model(**batch).last_hidden_state
            if self.settings.rag_pooling == "cls":
                pooled = hidden[:, 0]
            else:
                mask = batch["attention_mask"].unsqueeze(-1).to(hidden.dtype)
                pooled = (hidden * mask).sum(dim=1) / mask.sum(dim=1).clamp(min=1)
            rows.append(torch.nn.functional.normalize(pooled, dim=-1).cpu().numpy())
        return np.concatenate(rows).tolist() if rows else []

    def embed_documents(self, texts: list[str]) -> list[list[float]]:
        return self._embed(texts)

    def embed_query(self, text: str) -> list[float]:
        return self._embed([self.settings.rag_query_prefix + text])[0]


def index_metadata_path(settings: Settings):
    return settings.rag_index_path.with_suffix(".meta.json")


class VectorStorageRetriever:
    def __init__(self, settings: Settings, embeddings: Embeddings):
        self.settings = settings
        self.embeddings = embeddings
        self._lock = Lock()
        self._store: InMemoryVectorStore | None = None
        self._checked = False

    def _load(self) -> InMemoryVectorStore | None:
        with self._lock:
            if not self._checked:
                self._checked = True
                path = self.settings.rag_index_path
                if not path.is_file():
                    logger.warning(
                        "rag_index_missing path=%s; run python -m freshlife.ml.knowledge_index",
                        path,
                    )
                    return None
                meta = json.loads(index_metadata_path(self.settings).read_text("utf-8"))
                expected = [self.settings.rag_embedding_model, self.settings.rag_embedding_revision]
                if [meta["embedding_model"], meta["embedding_revision"]] != expected:
                    raise ValueError(
                        f"{path} was built with another embedding model; rebuild it with "
                        "python -m freshlife.ml.knowledge_index."
                    )
                self._store = InMemoryVectorStore.load(str(path), self.embeddings)
        return self._store

    @property
    def ready(self) -> bool:
        return self._load() is not None

    def retrieve(self, name: str) -> list[RetrievedPassage]:
        store = self._load()
        if store is None:
            return []
        results = store.similarity_search_with_score(name, k=self.settings.rag_top_k)
        return [
            RetrievedPassage(
                id=str(document.id),
                source=document.metadata["source"],
                title=document.metadata["title"],
                text=document.page_content,
                score=float(score),
                facts=document.metadata["facts"],
            )
            for document, score in results
            if score >= self.settings.rag_min_score
        ]


def build_retriever(settings: Settings) -> VectorStorageRetriever:
    return VectorStorageRetriever(settings, TransformerEmbeddings(settings))
