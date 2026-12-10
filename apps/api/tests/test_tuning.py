import joblib
import numpy as np
import pytest
from pydantic import ValidationError

from freshlife.ml.tuning import TuningSettings, candidates, estimator, training_folds


def test_weighting_survives_scaling_and_serialization(tmp_path):
    config = TuningSettings(_env_file=None)
    rng = np.random.default_rng(42)
    values = rng.normal(size=(40, 6))
    labels = np.array(["fresh", "rotten"] * 20)
    model = estimator("hybrid", {"C": 1, "gamma": "scale", "classical_weight": 0.2}, 4, 6, config)
    model.fit(values, labels)
    scaled = model.steps[0][1].transform(values)
    assert np.allclose(scaled[:, :4].std(axis=0), 0.2)
    assert np.allclose(scaled[:, 4:].std(axis=0), 1)
    path = tmp_path / "weighted.joblib"
    joblib.dump(model, path)
    assert np.array_equal(model.predict(values), joblib.load(path).predict(values))


def test_candidates_are_reproducible_cover_weights_and_respect_budget():
    config = TuningSettings(_env_file=None)
    grid = candidates("hybrid", config)
    assert len(grid) == config.candidates_per_mode
    assert grid == candidates("hybrid", config)
    assert {p["classical_weight"] for p in grid} == set(config.classical_weights)
    assert {p["C"] for p in grid} == set(config.c_values)
    assert len({str(p["gamma"]) for p in grid}) > 1
    assert {"C": 10, "gamma": "scale", "classical_weight": 1} in grid


def test_cv_groups_remain_disjoint_and_all_classes_present():
    labels = np.array([str(i) for i in range(3) for _ in range(60)])
    groups = np.array([f"{i}-{j}" for i in range(3) for j in range(30) for _ in range(2)])
    for train, score in training_folds(labels, groups, TuningSettings(_env_file=None)):
        assert not set(groups[train]) & set(groups[score])
        assert set(labels[score]) == set(labels[train]) == set(labels)


@pytest.mark.parametrize(
    "update", [{"c_values": [0]}, {"gamma_values": ["bad"]}, {"classical_weights": [float("nan")]}]
)
def test_invalid_search_values_rejected(update):
    with pytest.raises(ValidationError):
        TuningSettings(_env_file=None, **update)


def test_parallel_search_checkpoints_resume_and_reject_changed_features(tmp_path):
    import json

    from freshlife.core.config import load_settings
    from freshlife.ml.tuning import tune_mode

    rng = np.random.default_rng(42)
    values = rng.normal(size=(90, 6)).astype(np.float32)
    np.savez(tmp_path / "classical.npz", values=values, mirrors=values)
    np.savez(tmp_path / "dino.npz", values=values[:, :4], mirrors=values[:, :4])
    (tmp_path / "dino.json").write_text(json.dumps({"model": "test-backbone"}))
    manifest = {
        "rows": [
            {"label": f"Banana|{label}", "group": f"{label}-{i // 2}", "quality_acceptable": True}
            for label in ("Fresh", "Rotten", "Semi-fresh")
            for i in range(30)
        ],
        "split": {
            partition: [offset + i for offset in (0, 30, 60) for i in indices]
            for partition, indices in (
                ("train", range(18)),
                ("validation", range(18, 24)),
                ("test", range(24, 30)),
            )
        },
    }
    settings = load_settings(_env_file=None)
    config = TuningSettings(
        _env_file=None,
        c_values=[1],
        gamma_values=["scale"],
        n_jobs=2,
        output_directory=tmp_path / "tuning",
    )
    report = tune_mode("classical", tmp_path, settings, manifest, config)
    assert len(report["best_cv"]["folds"]) == 3
    model = joblib.load(config.output_directory / "classical.joblib")["model"]
    assert model.predict_proba(values[:2]).shape == (2, 3)
    assert tune_mode("classical", tmp_path, settings, manifest, config) == report
    np.savez(tmp_path / "classical.npz", values=values + 1, mirrors=values)
    with pytest.raises(ValueError, match="Tuning cache settings changed"):
        tune_mode("classical", tmp_path, settings, manifest, config)
