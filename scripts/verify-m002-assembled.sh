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

echo "M002 assembled verification"
echo "Repo: $ROOT_DIR"

run_phase "mobile premium surface proof" \
  bash "$ROOT_DIR/scripts/verify-m002-mobile-surfaces.sh"

run_phase "web companion shell and continuity proof" \
  bash -lc "cd '$ROOT_DIR/web-companion' && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.test.js"

run_phase "hosted continuity regression" \
<<<<<<< HEAD
<<<<<<< HEAD
  bash -lc "xcrun simctl terminate booted com.allmycircles.ios >/dev/null 2>&1 || true; bash '$ROOT_DIR/scripts/verify-s01-live-continuity.sh'"
=======
  bash "$ROOT_DIR/scripts/verify-s01-live-continuity.sh"
>>>>>>> gsd/M002/S04
=======
  bash -lc "xcrun simctl terminate booted com.allmycircles.ios >/dev/null 2>&1 || true; bash '$ROOT_DIR/scripts/verify-s01-live-continuity.sh'"
>>>>>>> gsd/M003/S01

if [[ $FAILURES -gt 0 ]]; then
  echo ""
  echo "M002 assembled verification failed in ${FAILURES} phase(s)."
  exit 1
fi

echo ""
echo "M002 assembled verification passed."
