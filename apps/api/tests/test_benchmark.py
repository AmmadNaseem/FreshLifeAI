import numpy as np
import pytest

from freshlife.core.config import load_settings
from freshlife.ml.benchmark import evaluate, shared_split


def test_checkpoint_retries_transient_windows_file_lock(tmp_path, monkeypatch):
    import json
    from pathlib import Path

    from freshlife.ml import benchmark

    replace = Path.replace
    attempts = []

    def locked_once(path, destination):
        attempts.append(path)
        if len(attempts) == 1:
            raise PermissionError("temporary reader lock")
        return replace(path, destination)

    monkeypatch.setattr(Path, "replace", locked_once)
    monkeypatch.setattr(benchmark.time, "sleep", lambda _: None)
    benchmark.save_json(tmp_path / "progress.json", {"completed": 16})
    assert len(attempts) == 2
    assert json.loads((tmp_path / "progress.json").read_text()) == {"completed": 16}


def test_shared_split_covers_every_row_without_source_group_overlap():
    labels = np.array([str(label) for label in range(3) for _ in range(100)])
    groups = np.array(
        [f"{label}-{source}" for label in range(3) for source in range(50) for _ in range(2)]
    )
    split = shared_split(labels, groups, load_settings(_env_file=None))
    assert sorted(sum(split.values(), [])) == list(range(len(labels)))
    sets = [set(groups[indices]) for indices in split.values()]
    assert not (sets[0] & sets[1] or sets[0] & sets[2] or sets[1] & sets[2])
    assert split == shared_split(labels, groups, load_settings(_env_file=None))


def test_evaluation_includes_quality_and_mirror_abstention():
    class Model:
        classes_ = np.array(["Banana|Fresh", "Banana|Rotten"])

        def predict_proba(self, values):
            return values

    values = np.array([[0.9, 0.1], [0.9, 0.1], [0.9, 0.1]])
    mirrors = np.array([[0.9, 0.1], [0.9, 0.1], [0.1, 0.9]])
    result = evaluate(
        Model(),
        values,
        mirrors,
        np.array(["Banana|Fresh"] * 3),
        np.array([True, False, True]),
        load_settings(_env_file=None),
    )
    assert result["accuracy"] == 1
    assert result["coverage"] == pytest.approx(1 / 3)
    assert result["accepted_accuracy"] == 1


def test_deep_features_resume_after_interrupted_batch(tmp_path, monkeypatch):
    import hashlib
    import json
    from types import SimpleNamespace

    import torch

    from freshlife.ml import benchmark

    settings = load_settings(_env_file=None, dataset_path=tmp_path, dino_batch_size=2)
    content = b"test-image"
    (tmp_path / "image.png").write_bytes(content)
    manifest = {"rows": [{"path": "image.png", "sha256": hashlib.sha256(content).hexdigest()}] * 3}
    monkeypatch.setattr(benchmark, "DIRECTORY", tmp_path)
    monkeypatch.setattr(benchmark, "decode_image", lambda *_: np.zeros((8, 8, 3), np.uint8))
    monkeypatch.setattr(benchmark, "assess_quality", lambda *_: None)
    monkeypatch.setattr(benchmark, "rule_plan", lambda *_: None)
    monkeypatch.setattr(benchmark, "preprocess", lambda image, *_: image)

    class Inputs(dict):
        def to(self, _):
            return self

    class Model:
        config = SimpleNamespace(hidden_size=2)
        calls = 0

        def __call__(self, **_):
            self.calls += 1
            if self.calls == 2:
                raise RuntimeError("simulated interruption")
            return SimpleNamespace(last_hidden_state=torch.ones((2, 1, 2)))

    model = Model()
    monkeypatch.setattr(benchmark, "load_dino", lambda *_: (lambda **_: Inputs(), model, "cpu"))
    with pytest.raises(RuntimeError, match="simulated interruption"):
        benchmark.deep_features(settings, manifest)
    assert json.loads((tmp_path / "dino.progress.json").read_text())["completed"] == 2
    benchmark.deep_features(settings, manifest)
    with np.load(tmp_path / "dino.npz") as checkpoint:
        assert checkpoint["values"].shape == (3, 2)
        assert np.allclose(np.linalg.norm(checkpoint["values"], axis=1), 1)
    assert model.calls == 4
    assert json.loads((tmp_path / "dino.progress.json").read_text())["completed"] == 6
