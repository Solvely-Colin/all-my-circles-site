#!/usr/bin/env bash
set -u -o pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIMULATOR_NAME="iPhone 17"
SIMULATOR_UDID=""
SWIFT_DESTINATION=""
phase_status=0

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
    echo "Unable to resolve simulator '$SIMULATOR_NAME'." >&2
    exit 1
  fi

  SWIFT_DESTINATION="platform=iOS Simulator,id=$SIMULATOR_UDID"
}

prepare_simulator() {
  resolve_simulator
  xcrun simctl terminate "$SIMULATOR_UDID" com.allmycircles.ios >/dev/null 2>&1 || true
  xcrun simctl terminate "$SIMULATOR_UDID" com.allmycircles.ios.uitests.xctrunner >/dev/null 2>&1 || true
  xcrun simctl shutdown "$SIMULATOR_UDID" >/dev/null 2>&1 || true
  sleep 2
  xcrun simctl boot "$SIMULATOR_UDID" >/dev/null 2>&1 || true
  xcrun simctl bootstatus "$SIMULATOR_UDID" -b >/dev/null 2>&1 || true
}

run_phase() {
  local name="$1"
  local kind="$2"
  shift 2
  local log
  log="$(mktemp)"

  echo "==> ${name}"

  if [[ "$kind" == "swift" ]]; then
    prepare_simulator
  fi

  (
    cd "$ROOT_DIR"
    "$@"
  ) >"$log" 2>&1
  local exit_code=$?
  cat "$log"

  if [[ $exit_code -eq 0 ]]; then
    case "$kind" in
      swift)
        if grep -Eq 'Executed 0 tests|0 tests, with 0 failures|1\.\.0|# tests 0' "$log"; then
          echo "[${name}] zero-test false green: XCTest reported zero executed tests." >&2
          exit_code=1
        elif ! grep -Eq 'Executed [1-9][0-9]* tests?' "$log"; then
          echo "[${name}] zero-test false green: no XCTest execution summary found." >&2
          exit_code=1
        fi
        ;;
      node)
        if ! grep -Eq 'ℹ tests [1-9][0-9]*' "$log"; then
          echo "[${name}] zero-test false green: node:test reported zero executed tests." >&2
          exit_code=1
        fi
        ;;
    esac
  fi

  if [[ $exit_code -ne 0 ]]; then
    phase_status=1
    echo "[${name}] FAILED"
  else
    echo "[${name}] PASSED"
  fi
  echo

  rm -f "$log"
}

pick_available_port() {
  local preferred_port="$1"

  python3 - "$preferred_port" <<'PY'
import socket
import sys

preferred = int(sys.argv[1])


def can_bind(port: int) -> bool:
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    try:
        sock.bind(("127.0.0.1", port))
        return True
    except OSError:
        return False
    finally:
        sock.close()


if can_bind(preferred):
    print(preferred)
else:
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    sock.bind(("127.0.0.1", 0))
    print(sock.getsockname()[1])
    sock.close()
PY
}

run_server_smoke_phase() {
  local name="web: local-server-smoke"
  local smoke_port
  local requested_smoke_port="${AMC_WEB_COMPANION_SMOKE_PORT:-3310}"
  local log
  local people_html
  local circles_html
  local server_pid=""
  local ready=0

  smoke_port="$(pick_available_port "$requested_smoke_port")"
  log="$(mktemp)"
  people_html="$(mktemp)"
  circles_html="$(mktemp)"

  cleanup() {
    if [[ -n "$server_pid" ]]; then
      kill "$server_pid" >/dev/null 2>&1 || true
      wait "$server_pid" >/dev/null 2>&1 || true
    fi
    rm -f "$log" "$people_html" "$circles_html"
  }

  echo "==> ${name}"

  (
    cd "$ROOT_DIR/web-companion"
    PORT="$smoke_port" WEB_COMPANION_SEED="synchronized-success-and-failure" node server.mjs
  ) >"$log" 2>&1 &
  server_pid=$!

  for _ in {1..30}; do
    if curl -fsS "http://127.0.0.1:${smoke_port}/people" >/dev/null 2>&1; then
      ready=1
      break
    fi

    if ! kill -0 "$server_pid" >/dev/null 2>&1; then
      break
    fi

    sleep 1
  done

  if [[ $ready -ne 1 ]]; then
    cat "$log"
    phase_status=1
    echo "[${name}] FAILED"
    echo
    cleanup
    return
  fi

  if ! curl -fsS "http://127.0.0.1:${smoke_port}/people?q=climate&circle=Climate&event=Climate%20Breakfast&sort=lastEncounterDesc&page=1&selected=person-jordan" >"$people_html"; then
    cat "$log"
    phase_status=1
    echo "[${name}] FAILED"
    echo
    cleanup
    return
  fi

  if ! curl -fsS "http://127.0.0.1:${smoke_port}/circles?q=climate&circle=Climate&event=Climate%20Breakfast&sort=lastEncounterDesc&page=1&selected=person-jordan" >"$circles_html"; then
    cat "$log"
    phase_status=1
    echo "[${name}] FAILED"
    echo
    cleanup
    return
  fi

  if ! grep -F 'data-testid="workspaceQuerySummary"' "$people_html" >/dev/null ||
     ! grep -F 'data-testid="workspaceRow-person-jordan"' "$people_html" >/dev/null ||
     ! grep -F 'data-testid="selectedPersonPanel" data-person-id="person-jordan"' "$people_html" >/dev/null ||
     ! grep -F 'data-testid="selectedPersonTimelineEntry-encounter-jordan-breakfast"' "$people_html" >/dev/null ||
     ! grep -F 'data-testid="planPanel"' "$people_html" >/dev/null ||
     ! grep -F 'data-testid="blockedCreatePanel"' "$people_html" >/dev/null ||
     ! grep -F 'data-surface="circles"' "$circles_html" >/dev/null ||
     ! grep -F 'data-testid="workspaceCircleSummary-circle-climate"' "$circles_html" >/dev/null ||
     ! grep -F 'data-testid="workspaceRow-person-jordan"' "$circles_html" >/dev/null ||
     ! grep -F 'data-testid="selectedPersonPanel" data-person-id="person-jordan"' "$circles_html" >/dev/null ||
     ! grep -F 'data-testid="featureGatesPanel"' "$circles_html" >/dev/null; then
    cat "$log"
    phase_status=1
    echo "[${name}] FAILED"
    echo
    cleanup
    return
  fi

  cat "$log"
  echo "[${name}] PASSED"
  echo
  cleanup
}

resolve_simulator

run_phase \
  "swift: RelationshipMemoryWorkspaceProjectionTests" \
  swift \
  xcodebuild test -scheme AllMyCircles -destination "$SWIFT_DESTINATION" -only-testing:AllMyCirclesTests/RelationshipMemoryWorkspaceProjectionTests

run_phase \
  "swift: WorkspaceSyncContractTests" \
  swift \
  xcodebuild test -scheme AllMyCircles -destination "$SWIFT_DESTINATION" -only-testing:AllMyCirclesTests/WorkspaceSyncContractTests

run_phase \
  "web: people-live-workspace.test.js" \
  node \
  bash -lc "cd '$ROOT_DIR/web-companion' && node scripts/run-tests.mjs people-live-workspace.test.js"

run_phase \
  "web: people-workspace-query.contract.tsx" \
  node \
  bash -lc "cd '$ROOT_DIR/web-companion' && node scripts/run-tests.mjs people-workspace-query.contract.tsx"

run_phase \
  "web: people-workspace-timeline.contract.tsx" \
  node \
  bash -lc "cd '$ROOT_DIR/web-companion' && node scripts/run-tests.mjs people-workspace-timeline.contract.tsx"

if [[ $phase_status -eq 0 ]]; then
  run_server_smoke_phase
fi

if [[ $phase_status -ne 0 ]]; then
  echo "M003/S02 workspace verifier is red. Review the failing phase logs above."
  exit 1
fi

echo "M003/S02 workspace verifier passed."
