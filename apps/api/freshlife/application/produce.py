"""Reject uploads that are not a fruit or vegetable before any analysis runs."""

import logging

import numpy as np

from freshlife.domain.ports import ProduceGate

logger = logging.getLogger(__name__)

NOT_PRODUCE_MESSAGE = (
    "Sorry, this doesn't look like a fruit or vegetable. "
    "Please upload a clear photo of a fruit or vegetable."
)


class NotProduceError(ValueError):
    """Raised when the uploaded image does not show a fruit or vegetable."""

    def __init__(self, message: str = NOT_PRODUCE_MESSAGE):
        super().__init__(message)


def is_produce(gate: ProduceGate | None, image: np.ndarray) -> bool:
    if gate is None:
        return True
    result = gate.check(image)
    logger.info(
        "produce_gate is_produce=%s score=%.3f label=%s",
        result.is_produce,
        result.score,
        result.label,
    )
    return result.is_produce


def ensure_produce(gate: ProduceGate | None, image: np.ndarray) -> None:
    if not is_produce(gate, image):
        raise NotProduceError()
