import asyncio
import logging
from collections.abc import AsyncGenerator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from freshlife.api.v1.routes import router
from freshlife.core.bootstrap import (
    build_course_lab,
    build_gate,
    build_inspector,
    build_pipeline,
)
from freshlife.core.config import Settings, get_settings


def create_app(settings: Settings | None = None) -> FastAPI:
    config = settings or get_settings()

    @asynccontextmanager
    async def lifespan(application: FastAPI) -> AsyncGenerator[None]:
        logging.basicConfig(level=config.log_level.upper())
        application.state.settings = config
        produce_gate = build_gate(config)
        application.state.pipeline = build_pipeline(config, produce_gate)
        application.state.model_ready = application.state.pipeline.classifier.ready
        application.state.inspector = build_inspector(config, produce_gate)
        application.state.course_lab = build_course_lab(config)
        application.state.inference_slots = asyncio.Semaphore(config.inference_concurrency)
        yield

    application = FastAPI(title=config.app_name, version="0.2.0", lifespan=lifespan)
    application.add_middleware(
        CORSMiddleware,
        allow_origins=config.cors_origins,
        allow_methods=["GET", "POST"],
        allow_headers=["Content-Type"],
        expose_headers=["X-FreshLife-Error"],
    )
    application.include_router(router)
    return application


app = create_app()
