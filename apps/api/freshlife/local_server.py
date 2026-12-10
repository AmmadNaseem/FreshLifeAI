"""Development entrypoint bound only to FRESHLIFE_LOCAL_HOST and the laptop hotspot."""

import errno
import json
import socket
from collections.abc import Generator, Sequence
from contextlib import ExitStack, contextmanager
from urllib.error import URLError
from urllib.request import ProxyHandler, build_opener

import uvicorn

from freshlife.core.config import get_settings


def backend_is_running(hosts: Sequence[str], port: int, app_name: str) -> bool:
    """Require a matching, reachable API at every address before reusing it."""
    opener = build_opener(ProxyHandler({}))
    for host in hosts:
        try:
            with opener.open(
                f"http://{host}:{port}/api/v1/health", timeout=get_settings().health_timeout_seconds
            ) as response:
                health = json.load(response)
        except (URLError, OSError, ValueError):
            return False
        if not isinstance(health, dict) or not (
            health.get("status") == "ok"
            and health.get("app_name") == app_name
            and isinstance(health.get("model_ready"), bool)
            and "feature_mode" in health
        ):
            return False
    return True


@contextmanager
def listener_sockets(hosts: Sequence[str], port: int) -> Generator[list[socket.socket]]:
    with ExitStack() as resources:
        listeners = []
        for host in dict.fromkeys(hosts):
            listener = resources.enter_context(socket.socket(socket.AF_INET, socket.SOCK_STREAM))
            if hasattr(socket, "SO_EXCLUSIVEADDRUSE"):
                listener.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)
            listener.bind((host, port))
            listener.listen(socket.SOMAXCONN)
            listener.setblocking(False)
            listeners.append(listener)
        yield listeners


def main() -> None:
    settings = get_settings()
    host = settings.hotspot_host
    if not host.is_private or host.is_loopback or host.is_unspecified or host.is_link_local:
        raise SystemExit("Configure a private IPv4 hotspot address in FRESHLIFE_HOTSPOT_HOST.")
    hosts = [str(settings.local_host), str(host)]
    try:
        with listener_sockets(hosts, settings.api_port) as listeners:
            server = uvicorn.Server(
                uvicorn.Config("freshlife.main:app", log_level=settings.log_level)
            )
            print(f"Phone backend: http://{host}:{settings.api_port}", flush=True)
            print(f"Local backend: http://{settings.local_host}:{settings.api_port}", flush=True)
            server.run(sockets=listeners)
    except OSError as error:
        address_in_use = error.errno in {errno.EADDRINUSE, 10048}
        if address_in_use and backend_is_running(hosts, settings.api_port, settings.app_name):
            print(f"FreshLife backend is already running: http://{host}:{settings.api_port}")
            print("Use the mobile app. Keep the original backend terminal open.")
            return
        raise SystemExit(
            "Could not bind the testing endpoints. Ensure Windows Mobile hotspot is on. "
            f"If port {settings.api_port} is occupied, stop its existing server in its own "
            "terminal and retry; a matching FreshLife API was not reachable at both addresses. "
            f"Network error: {error}"
        ) from error


if __name__ == "__main__":
    main()
