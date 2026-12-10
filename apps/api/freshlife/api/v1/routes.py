from fastapi import APIRouter, Request, UploadFile

from freshlife.api.dependencies import (
    CourseLabDependency,
    InspectorDependency,
    PipelineDependency,
    SettingsDependency,
)
from freshlife.api.uploads import process_upload, read_limited
from freshlife.api.v1.client_config import MobileClientConfig, mobile_client_config
from freshlife.application.pipeline import compare
from freshlife.domain.models import Assessment, Comparison, CourseLab, Inspection

router = APIRouter(prefix="/api/v1")


@router.post("/course-lab", response_model=CourseLab, tags=["analysis"])
async def course_lab(
    file: UploadFile,
    request: Request,
    lab: CourseLabDependency,
    settings: SettingsDependency,
    second: UploadFile | None = None,
):
    later = None
    if second is not None:
        try:
            later = await read_limited(
                second, settings.max_upload_bytes, "Second image exceeds the upload limit."
            )
        except BaseException:
            await file.close()
            raise
        finally:
            await second.close()
    return await process_upload(file, request, lambda content: lab.run(content, second=later))


@router.get("/health", tags=["system"])
def health(settings: SettingsDependency, pipeline: PipelineDependency):
    return {
        "status": "ok",
        "model_ready": pipeline.model_ready,
        "feature_mode": settings.feature_mode,
        "app_name": settings.app_name,
        "planner_provider": settings.planner_provider,
        "planner_configured": settings.planner_provider == "rules"
        or bool(getattr(settings, f"{settings.planner_provider}_api_key", None)),
    }


@router.get("/client-config", response_model=MobileClientConfig, tags=["system"])
def client_config(settings: SettingsDependency) -> MobileClientConfig:
    """Public mobile settings from .env; the app refreshes them on every connection."""
    return mobile_client_config(settings)


@router.post("/inspections", response_model=Inspection, tags=["analysis"])
async def inspection(file: UploadFile, request: Request, inspector: InspectorDependency):
    return await process_upload(file, request, inspector.inspect)


@router.post("/assessments", response_model=Assessment, tags=["analysis"])
async def assessment(file: UploadFile, request: Request, pipeline: PipelineDependency):
    return await process_upload(file, request, pipeline.run)


@router.post("/comparisons", response_model=Comparison, tags=["comparison"])
async def comparison(
    first: UploadFile, second: UploadFile, request: Request, pipeline: PipelineDependency
):
    try:
        a = await process_upload(first, request, pipeline.run)
    except BaseException:
        await second.close()
        raise
    b = await process_upload(second, request, pipeline.run)
    return compare(a, b)
