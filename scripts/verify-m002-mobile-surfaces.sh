#!/usr/bin/env bash
set -u -o pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILURES=0

run_ui_phase() {
  local name="$1"
  shift

  local tmp
  tmp="$(mktemp)"

  echo ""
  echo "==> ${name}"
  echo "+ $*"

  if "$@" 2>&1 | tee "$tmp"; then
    if grep -q "Executed 0 tests" "$tmp"; then
      FAILURES=$((FAILURES + 1))
      echo "✗ ${name} failed (reported Executed 0 tests)"
    elif grep -Eq "Executed [1-9][0-9]* tests?" "$tmp"; then
      local executed_line
      executed_line="$(grep -E "Executed [1-9][0-9]* tests?" "$tmp" | tail -n 1 | sed 's/^\s*//')"
      echo "✓ ${name} passed (${executed_line})"
    else
      FAILURES=$((FAILURES + 1))
      echo "✗ ${name} failed (no executed-test summary found)"
    fi
  else
    local exit_code=$?
    FAILURES=$((FAILURES + 1))
    if grep -q "Executed 0 tests" "$tmp"; then
      echo "✗ ${name} failed (exit ${exit_code}; reported Executed 0 tests)"
    else
      echo "✗ ${name} failed (exit ${exit_code})"
    fi
  fi

  rm -f "$tmp"
}

cd "$ROOT_DIR"

echo "M002 mobile surface verification"
echo "Repo: $ROOT_DIR"

run_ui_phase "capture relaunch recovery proof" \
  xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests/testFixtureScanReviewRecoversDraftStateAfterRelaunch

run_ui_phase "people recall and detail proof" \
  xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:AllMyCirclesUITests/ContextualRecallUITests

run_ui_phase "sync status attention proof" \
  xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:AllMyCirclesUITests/AccountSyncStatusUITests

if [[ $FAILURES -gt 0 ]]; then
  echo ""
  echo "M002 mobile surface verification failed in ${FAILURES} phase(s)."
  exit 1
fi

echo ""
echo "M002 mobile surface verification passed."
