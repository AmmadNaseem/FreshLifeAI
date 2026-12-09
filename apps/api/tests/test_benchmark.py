import numpy as np
import pytest

from freshlife.core.config import Settings
from freshlife.ml.benchmark import evaluate, shared_split


def test_shared_split_covers_every_row_without_source_group_overlap():
    labels = np.array([str(label) for label in range(3) for _ in range(100)])
    groups = np.array(
        [f"{label}-{source}" for label in range(3) for source in range(50) for _ in range(2)]
    )
    split = shared_split(labels, groups, Settings(_env_file=None))
    assert sorted(sum(split.values(), [])) == list(range(len(labels)))
    sets = [set(groups[indices]) for indices in split.values()]
    assert not (sets[0] & sets[1] or sets[0] & sets[2] or sets[1] & sets[2])
    assert split == shared_split(labels, groups, Settings(_env_file=None))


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
        Settings(_env_file=None),
    )
    assert result["accuracy"] == 1
    assert result["coverage"] == pytest.approx(1 / 3)
    assert result["accepted_accuracy"] == 1
