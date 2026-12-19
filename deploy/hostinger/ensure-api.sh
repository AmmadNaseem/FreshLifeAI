#!/usr/bin/env bash
# Starts the FreshLife API on its Unix socket unless it is already answering.
# Run by the PHP bridge when the API is down, by deploy.py after an upload, and, if you
# add it in hPanel > Advanced > Cron Jobs, every few minutes as a watchdog.
# Usage: ensure-api.sh [--restart]
set -euo pipefail

app_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# Written by deploy.py from .env: FRESHLIFE_DEPLOY_SOCKET, FRESHLIFE_DEPLOY_TORCH_THREADS,
# FRESHLIFE_DEPLOY_HEALTH_TIMEOUT_SECONDS.
# shellcheck source=/dev/null
source "$app_dir/runtime.env"

socket="$app_dir/$FRESHLIFE_DEPLOY_SOCKET"
mkdir -p "$(dirname "$socket")" "$app_dir/logs"

is_up() {
  [ -S "$socket" ] && curl -sf -m "$FRESHLIFE_DEPLOY_HEALTH_TIMEOUT_SECONDS" \
    --unix-socket "$socket" http://localhost/api/v1/health >/dev/null
}

# One starter at a time: several browser requests can arrive while the API is down.
exec 9>"$app_dir/logs/ensure.lock"
flock -n 9 || exit 0

pid_file="$app_dir/logs/api.pid"
if [ "${1:-}" = "--restart" ] && [ -f "$pid_file" ]; then
  kill "$(cat "$pid_file")" 2>/dev/null || true
  sleep 2
elif is_up; then
  exit 0
fi

# A running process that is still loading its models owns the socket: leave it alone.
if [ -f "$pid_file" ] && kill -0 "$(cat "$pid_file")" 2>/dev/null && [ "${1:-}" != "--restart" ]; then
  exit 0
fi

rm -f "$socket"
cd "$app_dir"
# The host reports dozens of CPU cores, and each native library would start one thread
# per core. Shared hosting counts threads against a small per-account process limit, so
# a full set leaves no room for SSH logins or new requests. Cap every thread pool.
threads="$FRESHLIFE_DEPLOY_TORCH_THREADS"
export OMP_NUM_THREADS="$threads" MKL_NUM_THREADS="$threads" OPENBLAS_NUM_THREADS="$threads"
export NUMEXPR_NUM_THREADS="$threads" NUMEXPR_MAX_THREADS="$threads" RAYON_NUM_THREADS="$threads"
export OPENCV_FOR_THREADS_NUM="$threads" VECLIB_MAXIMUM_THREADS="$threads"
export TOKENIZERS_PARALLELISM=false
# The Xet downloader starts its own large thread pool; plain HTTP downloads need none.
export HF_HUB_DISABLE_XET=1
setsid "$app_dir/.venv/bin/python" -m uvicorn freshlife.main:app \
  --uds "$socket" --workers 1 --no-access-log \
  >>"$app_dir/logs/api.log" 2>&1 </dev/null 9>&- &
echo $! >"$pid_file"
