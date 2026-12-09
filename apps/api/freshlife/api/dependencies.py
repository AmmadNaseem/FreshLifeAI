from typing import Annotated

from fastapi import Depends, Request

from freshlife.application.pipeline import FreshLifePipeline
from freshlife.domain.ports import ImageInspector


def get_pipeline(request: Request) -> FreshLifePipeline:
    return request.app.state.pipeline


def get_inspector(request: Request) -> ImageInspector:
    return request.app.state.inspector


PipelineDependency = Annotated[FreshLifePipeline, Depends(get_pipeline)]
InspectorDependency = Annotated[ImageInspector, Depends(get_inspector)]
