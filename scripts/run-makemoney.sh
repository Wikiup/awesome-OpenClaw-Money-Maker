#!/usr/bin/env bash
# run-makemoney.sh — drive the /makemoney skill on a 60s loop.
#
# Usage:
#   ./scripts/run-makemoney.sh            # loop forever, 60s interval
#   INTERVAL=300 ./scripts/run-makemoney.sh   # custom interval
#   MAX_ITERS=10 ./scripts/run-makemoney.sh   # bounded run
#
# Stop with Ctrl-C.

set -uo pipefail

INTERVAL="${INTERVAL:-60}"
MAX_ITERS="${MAX_ITERS:-0}"   # 0 = infinite
PROMPT="${PROMPT:-run /makemoney}"

if ! command -v claude >/dev/null 2>&1; then
  echo "error: 'claude' CLI not found on PATH" >&2
  exit 127
fi

iter=0
trap 'echo; echo "[makemoney] stopped after ${iter} iterations"; exit 0' INT TERM

echo "[makemoney] starting loop — interval=${INTERVAL}s prompt='${PROMPT}'"

while true; do
  iter=$((iter + 1))
  ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "[makemoney] iter=${iter} at ${ts}"

  claude -p "${PROMPT}" || echo "[makemoney] claude exited non-zero (iter=${iter}); continuing"

  if [ "${MAX_ITERS}" != "0" ] && [ "${iter}" -ge "${MAX_ITERS}" ]; then
    echo "[makemoney] reached MAX_ITERS=${MAX_ITERS}, exiting"
    exit 0
  fi

  sleep "${INTERVAL}"
done
