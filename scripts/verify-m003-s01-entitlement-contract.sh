#!/usr/bin/env bash
set -u -o pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILURES=0
SIMULATOR_NAME="iPhone 17"
SIMULATOR_UDID=""
DESTINATION=""
LOG_DIR=""

cleanup_logs() {
  if [[ -n "$LOG_DIR" && -d "$LOG_DIR" ]]; then
    rm -rf "$LOG_DIR"
  fi
}

resolve_simulator() {
  if [[ -n "$SIMULATOR_UDID" ]]; then
    return
  fi

  SIMULATOR_UDID="$(xcrun simctl list devices available | awk -v name="$SIMULATOR_NAME" '
    index($0, name " (") {
      if (match($0, /\(([A-F0-9-]+)\)/)) {
        print substr($0, RSTART + 1, RLENGTH - 2)
        exit
      }
    }
  ')"

  if [[ -z "$SIMULATOR_UDID" ]]; then
    echo "Unable to resolve simulator '$SIMULATOR_NAME'."
    exit 1
  fi

  DESTINATION="platform=iOS Simulator,id=$SIMULATOR_UDID"
}

ensure_simulator_ready() {
  resolve_simulator
  xcrun simctl boot "$SIMULATOR_UDID" >/dev/null 2>&1 || true
  xcrun simctl bootstatus "$SIMULATOR_UDID" -b >/dev/null
}

run_phase() {
  local name="$1"
  local log_file="$2"
  shift 2

  echo ""
  echo "==> ${name}"
  echo "+ $*"

  set +e
  "$@" 2>&1 | tee "$log_file"
  local exit_code=${PIPESTATUS[0]}
  set -e

  if grep -Eq 'Executed 0 tests|0 tests, with 0 failures|1\.\.0|# tests 0' "$log_file"; then
    echo "✗ ${name} failed (executed 0 tests)"
    FAILURES=$((FAILURES + 1))
    return
  fi

  if [[ $exit_code -eq 0 ]]; then
    echo "✓ ${name} passed"
  else
    echo "✗ ${name} failed (exit ${exit_code})"
    FAILURES=$((FAILURES + 1))
  fi
}

main() {
  set -e
  cd "$ROOT_DIR"

  echo "M003 / S01 entitlement contract verification"
  echo "Repo: $ROOT_DIR"

  LOG_DIR="$(mktemp -d)"
  trap cleanup_logs EXIT

  ensure_simulator_ready

  run_phase \
    "mobile entitlement snapshot contract" \
    "$LOG_DIR/mobile-entitlement-snapshot.log" \
    xcodebuild test -scheme AllMyCircles -destination "$DESTINATION" \
      -only-testing:AllMyCirclesTests/EntitlementSnapshotTests

  run_phase \
    "mobile contact limit enforcement contract" \
    "$LOG_DIR/mobile-contact-limit.log" \
    xcodebuild test -scheme AllMyCircles -destination "$DESTINATION" \
      -only-testing:AllMyCirclesTests/ContactLimitEnforcementTests

  run_phase \
    "mobile people entitlement projection contract" \
    "$LOG_DIR/mobile-people-entitlement.log" \
    xcodebuild test -scheme AllMyCircles -destination "$DESTINATION" \
      -only-testing:AllMyCirclesTests/PeopleOrganizationViewModelEntitlementTests

  run_phase \
    "mobile entitlement UI diagnostics" \
    "$LOG_DIR/mobile-entitlement-ui.log" \
    xcodebuild test -scheme AllMyCircles -destination "$DESTINATION" \
      -only-testing:AllMyCirclesUITests/EntitlementAndContactLimitUITests

  run_phase \
    "web entitlement continuity contract" \
    "$LOG_DIR/web-entitlement-continuity.log" \
    bash -lc "cd '$ROOT_DIR/web-companion' && npm test -- --runInBand people-entitlement-continuity.test.js"

  run_phase \
    "web workspace entitlement contract" \
    "$LOG_DIR/web-workspace-entitlement.log" \
    bash -lc "cd '$ROOT_DIR/web-companion' && npm test -- --runInBand people-workspace-entitlement.contract.tsx"

  if [[ $FAILURES -gt 0 ]]; then
    echo ""
    echo "M003 / S01 entitlement contract verification failed in ${FAILURES} phase(s)."
    echo "This is expected until the entitlement snapshot, limit enforcement, and cross-surface diagnostics are implemented."
    exit 1
  fi

  echo ""
  echo "M003 / S01 entitlement contract verification passed."
}

main "$@"
