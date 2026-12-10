"""Public mobile settings served at runtime, so they change with .env and a restart."""

from pydantic import BaseModel

from freshlife.core.config import Settings


class MobileClientConfig(BaseModel):
    """Values the phone app applies after connecting. Never add credentials here."""

    app_name: str
    request_timeout_seconds: int
    connection_timeout_seconds: int
    max_upload_bytes: int
    photo_max_width: int
    photo_quality: int
    history_limit: int
    onboarding_enabled: bool
    scan_duration_ms: int


def mobile_client_config(settings: Settings) -> MobileClientConfig:
    return MobileClientConfig(
        app_name=settings.app_name,
        request_timeout_seconds=settings.mobile_request_timeout_seconds,
        connection_timeout_seconds=settings.mobile_connection_timeout_seconds,
        max_upload_bytes=settings.max_upload_bytes,
        photo_max_width=settings.mobile_photo_max_width,
        photo_quality=settings.mobile_photo_quality,
        history_limit=settings.mobile_history_limit,
        onboarding_enabled=settings.mobile_onboarding_enabled,
        scan_duration_ms=settings.mobile_scan_duration_ms,
    )
