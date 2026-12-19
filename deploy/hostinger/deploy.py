"""Deploy FreshLife AI to Hostinger web hosting over SSH (key login, no password).

The API runs in the hosting account as a background uvicorn process on a Unix socket;
the website forwards /api/* to it through api-bridge.php. Every setting comes from the
root .env (FRESHLIFE_DEPLOY_* keys, documented in .env.example).

Usage, from the project root with the project venv:
  .venv/Scripts/python.exe deploy/hostinger/deploy.py api      code, packages, models, .env; restart
  .venv/Scripts/python.exe deploy/hostinger/deploy.py web      ng build and upload the site
  .venv/Scripts/python.exe deploy/hostinger/deploy.py all      both
  .venv/Scripts/python.exe deploy/hostinger/deploy.py restart  restart the API only
  .venv/Scripts/python.exe deploy/hostinger/deploy.py status   API health and the log tail
"""

from __future__ import annotations

import argparse
import io
import json
import os
import shlex
import shutil
import subprocess
import sys
import tarfile
from collections.abc import Iterable
from pathlib import Path
from string import Template

from dotenv import dotenv_values

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
REMOTE_DEPLOY_DIR = "deploy/hostinger"
REQUIRED = (
    "FRESHLIFE_DEPLOY_SSH_HOST",
    "FRESHLIFE_DEPLOY_SSH_PORT",
    "FRESHLIFE_DEPLOY_SSH_USER",
    "FRESHLIFE_DEPLOY_SSH_KEY",
    "FRESHLIFE_DEPLOY_APP_DIR",
    "FRESHLIFE_DEPLOY_WEB_DIR",
    "FRESHLIFE_DEPLOY_SITE_URL",
    "FRESHLIFE_DEPLOY_PYTHON",
    "FRESHLIFE_DEPLOY_TORCH_INDEX_URL",
    "FRESHLIFE_DEPLOY_SOCKET",
    "FRESHLIFE_DEPLOY_TORCH_THREADS",
    "FRESHLIFE_DEPLOY_PROXY_TIMEOUT_SECONDS",
    "FRESHLIFE_DEPLOY_RETRY_AFTER_SECONDS",
    "FRESHLIFE_DEPLOY_HEALTH_TIMEOUT_SECONDS",
    "FRESHLIFE_DEPLOY_ARTIFACTS",
    "FRESHLIFE_DEPLOY_OMIT_KEYS",
)
SKIP_NAMES = {"__pycache__", ".pytest_cache", ".ruff_cache"}


class Deployer:
    def __init__(self) -> None:
        env = {k: v or "" for k, v in dotenv_values(ROOT / ".env").items()}
        missing = [key for key in REQUIRED if not env.get(key)]
        if missing:
            sys.exit(f"Missing in .env (see .env.example): {', '.join(missing)}")
        self.env = env
        self.key = str(Path(os.path.expanduser(env["FRESHLIFE_DEPLOY_SSH_KEY"])))
        self.target = f"{env['FRESHLIFE_DEPLOY_SSH_USER']}@{env['FRESHLIFE_DEPLOY_SSH_HOST']}"
        self.home = f"/home/{env['FRESHLIFE_DEPLOY_SSH_USER']}"
        self.app_dir = f"{self.home}/{env['FRESHLIFE_DEPLOY_APP_DIR']}"
        self.web_dir = f"{self.home}/{env['FRESHLIFE_DEPLOY_WEB_DIR']}"

    # --- SSH helpers -------------------------------------------------------------
    def ssh_command(self) -> list[str]:
        return [
            "ssh", "-o", "BatchMode=yes", "-o", "StrictHostKeyChecking=accept-new",
            "-i", self.key, "-p", self.env["FRESHLIFE_DEPLOY_SSH_PORT"], self.target,
        ]

    def run(self, script: str, stdin: bytes | None = None) -> None:
        print(f"$ {script.splitlines()[0][:100]}")
        result = subprocess.run([*self.ssh_command(), script], input=stdin)
        if result.returncode != 0:
            sys.exit(f"Remote command failed ({result.returncode}).")

    def upload(self, files: Iterable[tuple[Path, str]], remote_dir: str, mode: int | None = None) -> None:
        """Stream a tar of (local path, path inside remote_dir) over SSH and unpack it."""
        buffer = io.BytesIO()
        with tarfile.open(fileobj=buffer, mode="w:gz") as archive:
            for local, name in files:
                info = archive.gettarinfo(str(local), arcname=name)
                if mode is not None:
                    info.mode = mode
                with local.open("rb") as handle:
                    archive.addfile(info, handle)
        size_mb = buffer.tell() / 1_048_576
        print(f"  uploading {size_mb:.1f} MB to {remote_dir}")
        self.run(f"mkdir -p {shlex.quote(remote_dir)} && tar -xmzf - -C {shlex.quote(remote_dir)}",
                 stdin=buffer.getvalue())

    # --- API ----------------------------------------------------------------------
    def tree(self, folder: Path) -> list[tuple[Path, str]]:
        return [
            (path, path.relative_to(ROOT).as_posix())
            for path in sorted(folder.rglob("*"))
            if path.is_file() and not SKIP_NAMES.intersection(path.parts)
            and ".egg-info" not in path.as_posix()
        ]

    def server_env(self) -> str:
        """Root .env minus omitted keys, plus deploy/hostinger/server.env overrides."""
        omit = set(json.loads(self.env["FRESHLIFE_DEPLOY_OMIT_KEYS"]))
        overrides_text = Template((HERE / "server.env").read_text(encoding="utf-8"))
        overrides = dotenv_values(stream=io.StringIO(overrides_text.substitute(self.env)))
        merged = {
            key: value for key, value in self.env.items()
            if key not in omit and not key.startswith("FRESHLIFE_DEPLOY_")
        }
        merged.update({k: v or "" for k, v in overrides.items()})
        lines = ["# Generated by deploy/hostinger/deploy.py; do not edit on the server."]
        for key, value in merged.items():
            escaped = value.replace("\\", "\\\\").replace('"', '\\"')
            lines.append(f'{key}="{escaped}"')
        return "\n".join(lines) + "\n"

    def runtime_env(self) -> str:
        keys = ("FRESHLIFE_DEPLOY_SOCKET", "FRESHLIFE_DEPLOY_TORCH_THREADS",
                "FRESHLIFE_DEPLOY_HEALTH_TIMEOUT_SECONDS")
        return "".join(f"{key}={shlex.quote(self.env[key])}\n" for key in keys)

    def deploy_api(self) -> None:
        print("== API: code")
        files = self.tree(ROOT / "apps" / "api")
        files += [(HERE / name, f"{REMOTE_DEPLOY_DIR}/{name}")
                  for name in ("requirements.txt", "ensure-api.sh")]
        self.upload(files, self.app_dir)

        print("== API: models and indexes")
        artifacts = []
        for entry in json.loads(self.env["FRESHLIFE_DEPLOY_ARTIFACTS"]):
            local = ROOT / entry
            if not local.is_file():
                sys.exit(f"Artifact not found: {local}")
            artifacts.append((local, Path(entry).as_posix()))
        self.upload(artifacts, self.app_dir)

        print("== API: configuration")
        staging = HERE / ".staging"
        staging.mkdir(exist_ok=True)
        try:
            (staging / ".env").write_text(self.server_env(), encoding="utf-8", newline="\n")
            (staging / "runtime.env").write_text(self.runtime_env(), encoding="utf-8", newline="\n")
            self.upload([(staging / ".env", ".env"), (staging / "runtime.env", "runtime.env")],
                        self.app_dir, mode=0o600)
        finally:
            shutil.rmtree(staging, ignore_errors=True)

        print("== API: Python packages (first run takes several minutes)")
        app = shlex.quote(self.app_dir)
        python = shlex.quote(self.env["FRESHLIFE_DEPLOY_PYTHON"])
        index = shlex.quote(self.env["FRESHLIFE_DEPLOY_TORCH_INDEX_URL"])
        self.run(
            f"cd {app} && ([ -x .venv/bin/python ] || {python} -m venv --copies .venv) && "
            ".venv/bin/python -m pip install -q --upgrade pip && "
            f".venv/bin/python -m pip install -q --extra-index-url {index} "
            f"-r {REMOTE_DEPLOY_DIR}/requirements.txt && "
            ".venv/bin/python -m pip install -q --no-deps -e apps/api && "
            f"chmod 700 {REMOTE_DEPLOY_DIR}/ensure-api.sh"
        )
        self.restart()

    def restart(self) -> None:
        print("== API: restart")
        self.run(f"bash {shlex.quote(self.app_dir)}/{REMOTE_DEPLOY_DIR}/ensure-api.sh --restart")
        print("  started; the first answer takes a minute while the models load.")

    def status(self) -> None:
        socket = shlex.quote(f"{self.app_dir}/{self.env['FRESHLIFE_DEPLOY_SOCKET']}")
        timeout = shlex.quote(self.env["FRESHLIFE_DEPLOY_HEALTH_TIMEOUT_SECONDS"])
        self.run(
            f"curl -s -m {timeout} --unix-socket {socket} http://localhost/api/v1/health; echo; "
            f"tail -n 20 {shlex.quote(self.app_dir)}/logs/api.log"
        )

    # --- Web ----------------------------------------------------------------------
    def deploy_web(self) -> None:
        print("== Web: build")
        web = ROOT / "apps" / "web"
        npm = shutil.which("npm")
        if npm is None:
            sys.exit("npm not found.")
        subprocess.run([npm, "run", "build"], cwd=web, check=True)
        browser = web / "dist" / "freshlife" / "browser"
        if not (browser / "index.html").is_file():
            sys.exit(f"Build output missing: {browser}")

        values = {
            "socket": f"{self.app_dir}/{self.env['FRESHLIFE_DEPLOY_SOCKET']}",
            "start_script": f"{self.app_dir}/{REMOTE_DEPLOY_DIR}/ensure-api.sh",
            "timeout": self.env["FRESHLIFE_DEPLOY_PROXY_TIMEOUT_SECONDS"],
            "retry_after": self.env["FRESHLIFE_DEPLOY_RETRY_AFTER_SECONDS"],
        }
        htaccess = Template((HERE / "htaccess.template").read_text(encoding="utf-8")).substitute(values)
        staging = HERE / ".staging"
        staging.mkdir(exist_ok=True)
        try:
            (staging / ".htaccess").write_text(htaccess, encoding="utf-8", newline="\n")
            files = [(path, path.relative_to(browser).as_posix())
                     for path in sorted(browser.rglob("*")) if path.is_file()]
            files += [(staging / ".htaccess", ".htaccess"),
                      (HERE / "api-bridge.php", "api-bridge.php")]
            print("== Web: upload")
            # Replace the old site: remove everything but the new files' folder itself.
            self.run(f"mkdir -p {shlex.quote(self.web_dir)} && "
                     f"find {shlex.quote(self.web_dir)} -mindepth 1 -delete")
            self.upload(files, self.web_dir)
        finally:
            shutil.rmtree(staging, ignore_errors=True)
        print(f"  live at {self.env['FRESHLIFE_DEPLOY_SITE_URL']}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    parser.add_argument("target", choices=["api", "web", "all", "restart", "status"])
    target = parser.parse_args().target
    deployer = Deployer()
    if target in ("api", "all"):
        deployer.deploy_api()
    if target in ("web", "all"):
        deployer.deploy_web()
    if target == "restart":
        deployer.restart()
    if target == "status":
        deployer.status()


if __name__ == "__main__":
    main()
