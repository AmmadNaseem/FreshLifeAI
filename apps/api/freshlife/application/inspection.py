"""Inspection use case: quality, planning and previews without classification."""

from freshlife.application.produce import ensure_produce
from freshlife.domain.models import Inspection
from freshlife.domain.ports import ImageProcessor, InspectionRenderer, Planner, ProduceGate


class InspectionService:
    def __init__(
        self,
        processor: ImageProcessor,
        planner: Planner,
        renderer: InspectionRenderer,
        feature_mode: str,
        produce_gate: ProduceGate | None = None,
    ):
        self.processor = processor
        self.planner = planner
        self.renderer = renderer
        self.feature_mode = feature_mode
        self.produce_gate = produce_gate

    def inspect(self, content: bytes) -> Inspection:
        original = self.processor.decode(content)
        ensure_produce(self.produce_gate, original)
        quality = self.processor.quality(original)
        plan = self.planner.invoke(quality)
        visuals = self.renderer.render(self.processor.prepare(original, plan))
        return Inspection(
            quality=quality,
            plan=plan,
            visualizations=visuals.visualizations,
            histogram=visuals.histogram,
            feature_mode=self.feature_mode,
        )
