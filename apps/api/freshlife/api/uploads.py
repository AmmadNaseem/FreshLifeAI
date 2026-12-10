"""Upload transport policy shared by versioned endpoints."""

import logging
from collections.abc import Callable
from typing import TypeVar

from fastapi import HTTPException, Request, UploadFile
from fastapi.concurrency import run_in_threadpool

from freshlife.api.dependencies import get_app_settings, get_inference_slots
from freshlife.application.produce import NotProduceError

T = TypeVar("T")
logger = logging.getLogger(__name__)


async def read_limited(
    file: UploadFile, limit: int, detail: str = "Image exceeds the upload limit."
) -> bytes:
    content = await file.read(limit + 1)
    if len(content) > limit:
        raise HTTPException(status_code=413, detail=detail)
    return content


async def process_upload(file: UploadFile, request: Request, operation: Callable[[bytes], T]) -> T:
    """Read, bound and analyze one upload, then close it exactly once."""
    try:
        content = await read_limited(file, get_app_settings(request).max_upload_bytes)
        async with get_inference_slots(request):
            return await run_in_threadpool(operation, content)
    except NotProduceError as error:
        # Clients use the header to offer "choose another photo" instead of "retry".
        raise HTTPException(
            status_code=422, detail=str(error), headers={"X-FreshLife-Error": "not_produce"}
        ) from error
    except ValueError as error:
        raise HTTPException(status_code=422, detail=str(error)) from error
    except (OSError, RuntimeError) as error:
        logger.exception("inference_failed")
        raise HTTPException(
            status_code=503, detail="Analysis is temporarily unavailable."
        ) from error
    finally:
        await file.close()
