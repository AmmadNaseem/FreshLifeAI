"""FastAPI providers: the only module that reads application state."""

import asyncio
from typing import Annotated

from fastapi import Depends, Request

from freshlife.application.pipeline import FreshLifePipeline
from freshlife.core.config import Settings
from freshlife.domain.ports import CourseLabRunner, ImageInspector


def get_app_settings(request: Request) -> Settings:
    return request.app.state.settings


def get_inference_slots(request: Request) -> asyncio.Semaphore:
    return request.app.state.inference_slots


def get_pipeline(request: Request) -> FreshLifePipeline:
    return request.app.state.pipeline


def get_inspector(request: Request) -> ImageInspector:
    return request.app.state.inspector


def get_course_lab(request: Request) -> CourseLabRunner:
    return request.app.state.course_lab


SettingsDependency = Annotated[Settings, Depends(get_app_settings)]
PipelineDependency = Annotated[FreshLifePipeline, Depends(get_pipeline)]
InspectorDependency = Annotated[ImageInspector, Depends(get_inspector)]
CourseLabDependency = Annotated[CourseLabRunner, Depends(get_course_lab)]
