#!/usr/bin/env bash
set -u -o pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILURES=0

run_phase() {
  local name="$1"
  shift

  echo ""
  echo "==> ${name}"
  echo "+ $*"

  if "$@"; then
    echo "✓ ${name} passed"
  else
    local exit_code=$?
    FAILURES=$((FAILURES + 1))
    echo "✗ ${name} failed (exit ${exit_code})"
  fi
}

cd "$ROOT_DIR"

echo "S01 live continuity verification"
echo "Repo: $ROOT_DIR"

run_phase "mobile live backend contract" \
  xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:AllMyCirclesTests/LiveSyncBackendClientTests

run_phase "web live continuity integration" \
  bash -lc "cd '$ROOT_DIR/web-companion' && npm test -- --runInBand people-live-continuity"

run_phase "live continuity smoke flow" \
  bash -lc "cd '$ROOT_DIR/web-companion' && npm test -- --runInBand people-sync-continuity people-live-continuity"

if [[ $FAILURES -gt 0 ]]; then
  echo ""
  echo "S01 live continuity verification failed in ${FAILURES} phase(s)."
  echo "This is expected before the hosted mobile adapter and web live data path are implemented."
  exit 1
fi

echo ""
echo "S01 live continuity verification passed."
