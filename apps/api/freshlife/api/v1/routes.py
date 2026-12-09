from fastapi import APIRouter, HTTPException, Request, UploadFile

from freshlife.api.dependencies import InspectorDependency, PipelineDependency
from freshlife.api.uploads import process_upload
from freshlife.application.pipeline import compare
from freshlife.domain.models import Assessment, Comparison, CourseLab, Inspection

router = APIRouter(prefix="/api/v1")


@router.post("/course-lab", response_model=CourseLab, tags=["analysis"])
async def course_lab(file: UploadFile, request: Request, second: UploadFile | None = None):
    try:
        later = None
        if second is not None:
            later = await second.read(request.app.state.settings.max_upload_bytes + 1)
            if len(later) > request.app.state.settings.max_upload_bytes:
                raise HTTPException(
                    status_code=413, detail="Second image exceeds the upload limit."
                )
        return await process_upload(
            file, request, lambda content: request.app.state.course_lab(content, second=later)
        )
    finally:
        await file.close()
        if second is not None:
            await second.close()


@router.get("/health", tags=["system"])
def health(request: Request):
    settings = request.app.state.settings
    return {
        "status": "ok",
        "model_ready": request.app.state.model_ready,
        "feature_mode": settings.feature_mode,
        "app_name": settings.app_name,
        "planner_provider": settings.planner_provider,
        "planner_configured": settings.planner_provider == "rules"
        or bool(getattr(settings, f"{settings.planner_provider}_api_key", None)),
    }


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
        b = await process_upload(second, request, pipeline.run)
        return compare(a, b)
    finally:
        await first.close()
        await second.close()
