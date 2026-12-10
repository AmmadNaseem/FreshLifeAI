"""Export only explicitly public settings; never bundle the backend .env in clients.

Usage:
  python scripts/export_client_config.py             write apps/mobile/.env and the web config
  python scripts/export_client_config.py --firewall  print the hotspot firewall settings as JSON
  python scripts/export_client_config.py --dev       print the local development endpoints as JSON
"""

import json
import sys

from freshlife.api.v1.client_config import mobile_client_config
from freshlife.core.config import ROOT, Settings, get_settings


def public_config() -> dict[str, str | int | bool]:
    """Flutter dart-defines (apps/mobile/.env).

    Only API_BASE_URL and LEGACY_API_BASE_URLS are build-only. The rest is the
    first-launch bootstrap: the app replaces it with GET /api/v1/client-config on
    every connection, so later .env changes need an API restart, not a rebuild.
    """
    config = get_settings()
    runtime = {
        key.upper(): value for key, value in mobile_client_config(config).model_dump().items()
    }
    return {
        "API_BASE_URL": config.mobile_api_base_url,
        "LEGACY_API_BASE_URLS": ",".join(config.mobile_legacy_api_base_urls),
        **runtime,
    }


def web_config() -> dict[str, str | int]:
    """Angular runtime configuration (apps/web/public/config.json)."""
    config = get_settings()
    return {
        "apiBaseUrl": config.web_api_base_url,
        "maxUploadBytes": config.max_upload_bytes,
        "historyLimit": config.web_history_limit,
        "photoMaxWidth": config.web_photo_max_width,
        "photoQuality": config.web_photo_quality,
    }


def dev_endpoints(config: Settings) -> dict[str, str | int]:
    """Addresses the development scripts print and serve on."""
    return {
        "backend_local": f"http://{config.local_host}:{config.api_port}",
        "backend_phone": f"http://{config.hotspot_host}:{config.api_port}",
        "web_host": config.web_dev_host,
        "web_port": config.web_dev_port,
        "web_url": f"http://{config.web_dev_host}:{config.web_dev_port}",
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
    if "--dev" in sys.argv:
        print(json.dumps(dev_endpoints(config)))
        return
    target = ROOT / "apps/mobile/.env"
    target.write_text(
        "\n".join(
            f"{key}={str(value).lower() if isinstance(value, bool) else value}"
            for key, value in public_config().items()
        )
        + "\n",
        encoding="utf-8",
        newline="\n",
    )
    web = json.dumps(web_config())
    (ROOT / "apps/web/public/config.json").write_text(web, encoding="utf-8", newline="\n")
    # A built bundle reads config.json at runtime too: refresh it in place, no rebuild.
    built = ROOT / "apps/web/dist/freshlife/browser/config.json"
    if built.parent.is_dir():
        built.write_text(web, encoding="utf-8", newline="\n")
    (ROOT / "apps/web/proxy.conf.json").write_text(
        json.dumps({"/api": {"target": config.web_proxy_target, "secure": True}}, indent=2) + "\n",
        encoding="utf-8",
        newline="\n",
    )
    print("Exported public mobile and web configuration. No credentials exported.")


if __name__ == "__main__":
    main()
