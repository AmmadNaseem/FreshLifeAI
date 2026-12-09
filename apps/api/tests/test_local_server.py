import errno
import io
import json
import socket

import pytest

from freshlife import local_server
from freshlife.local_server import listener_sockets


def test_local_listener_uses_explicit_address_and_closes():
    with listener_sockets(["127.0.0.1"], 0) as listeners:
        listener = listeners[0]
        assert listener.getsockname()[0] == "127.0.0.1"
        assert listener.getsockname()[1] > 0
    assert listener.fileno() == -1


def test_partial_bind_failure_closes_previously_opened_sockets(monkeypatch):
    created = []
    real_socket = socket.socket

    def track_socket(*args, **kwargs):
        result = real_socket(*args, **kwargs)
        created.append(result)
        return result

    monkeypatch.setattr(socket, "socket", track_socket)
    with pytest.raises(OSError), listener_sockets(["127.0.0.1", "invalid host name"], 0):
        pytest.fail("An invalid bind address must fail before yielding listeners.")
    assert created
    assert all(listener.fileno() == -1 for listener in created)


@pytest.mark.parametrize(
    "second_health",
    [
        {
            "status": "ok",
            "app_name": "FreshLife AI",
            "model_ready": True,
            "feature_mode": "classical",
        },
        {"status": "ok", "app_name": "Other API"},
        [],
    ],
)
def test_existing_backend_requires_matching_health_on_both_addresses(monkeypatch, second_health):
    healthy = {
        "status": "ok",
        "app_name": "FreshLife AI",
        "model_ready": True,
        "feature_mode": "classical",
    }
    responses = iter([healthy, second_health])
    urls = []

    class FakeOpener:
        def open(self, url, timeout):
            urls.append(url)
            assert timeout > 0
            return io.StringIO(json.dumps(next(responses)))

    monkeypatch.setattr(local_server, "build_opener", lambda *args: FakeOpener())
    assert local_server.backend_is_running(
        ["127.0.0.1", "192.168.137.1"], 8000, "FreshLife AI"
    ) is (second_health == healthy)
    assert len(urls) == 2


def test_existing_backend_rejects_unreachable_hotspot(monkeypatch):
    class FakeOpener:
        def open(self, url, timeout):
            raise TimeoutError("Unreachable")

    monkeypatch.setattr(local_server, "build_opener", lambda *args: FakeOpener())
    assert not local_server.backend_is_running(["192.168.137.1"], 8000, "FreshLife AI")


@pytest.mark.parametrize("matching_backend", [True, False])
def test_duplicate_start_reuses_only_matching_backend(monkeypatch, capsys, matching_backend):
    def occupied_listeners(hosts, port):
        raise OSError(errno.EADDRINUSE, "Already in use")

    monkeypatch.setattr(local_server, "listener_sockets", occupied_listeners)
    monkeypatch.setattr(local_server, "backend_is_running", lambda *args: matching_backend)
    if matching_backend:
        local_server.main()
        assert "already running" in capsys.readouterr().out
    else:
        with pytest.raises(SystemExit, match="not reachable at both addresses"):
            local_server.main()
