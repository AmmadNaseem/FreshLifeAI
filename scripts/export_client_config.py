"""Export only explicitly public settings; never bundle the backend .env in clients."""

import json
import sys

from freshlife.core.config import ROOT, get_settings


def public_config() -> dict[str, str | int | bool]:
    config = get_settings()
    return {
        "APP_NAME": config.app_name,
        "API_BASE_URL": config.mobile_api_base_url,
        "REQUEST_TIMEOUT_SECONDS": config.mobile_request_timeout_seconds,
        "CONNECTION_TIMEOUT_SECONDS": config.mobile_connection_timeout_seconds,
        "MAX_UPLOAD_BYTES": config.max_upload_bytes,
        "PHOTO_MAX_WIDTH": config.mobile_photo_max_width,
        "PHOTO_QUALITY": config.mobile_photo_quality,
        "HISTORY_LIMIT": config.mobile_history_limit,
        "ONBOARDING_ENABLED": config.mobile_onboarding_enabled,
        "SCAN_DURATION_MS": config.mobile_scan_duration_ms,
    }


def main() -> None:
    config = get_settings()
    if "--firewall" in sys.argv:
        print(
            json.dumps(
                {
                    "host": str(config.hotspot_host),
                    "port": config.api_port,
                    "subnet": str(config.hotspot_subnet),
                }
            )
        )
        return
    target = ROOT / "apps/mobile/.env"
    target.write_text(
        "\n".join(
            f"{key}={str(value).lower() if isinstance(value, bool) else value}"
            for key, value in public_config().items()
        )
        + "\n",
        encoding="utf-8",
    )
    web = ROOT / "apps/web/public/config.json"
    web.write_text(
        json.dumps(
            {
                "apiBaseUrl": config.web_api_base_url,
                "maxUploadBytes": config.max_upload_bytes,
            }
        ),
        encoding="utf-8",
    )
    (ROOT / "apps/web/proxy.conf.json").write_text(
        json.dumps(
            {"/api": {"target": config.web_proxy_target, "secure": True}}, indent=2
        )
        + "\n",
        encoding="utf-8",
    )
    print("Exported public mobile and web configuration. No credentials exported.")


if __name__ == "__main__":
    main()
