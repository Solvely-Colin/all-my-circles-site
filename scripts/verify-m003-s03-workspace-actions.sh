#!/usr/bin/env bash
set -u -o pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIMULATOR_NAME="iPhone 17"
SIMULATOR_UDID=""
SWIFT_DESTINATION=""
phase_status=0
ARTIFACT_DIR="$ROOT_DIR/.gsd/artifacts/m003-s03-workspace-actions"
mkdir -p "$ARTIFACT_DIR"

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
  local requested_smoke_port="${AMC_WEB_COMPANION_SMOKE_PORT:-3311}"
  local log
  local action_html="$ARTIFACT_DIR/workspace-bulk-action-smoke.html"
  local action_headers="$ARTIFACT_DIR/workspace-bulk-action-smoke.headers"
  local export_csv="$ARTIFACT_DIR/workspace-export-smoke.csv"
  local export_headers="$ARTIFACT_DIR/workspace-export-smoke.headers"
  local server_pid=""
  local ready=0
  local action_status=""
  local export_status=""

  smoke_port="$(pick_available_port "$requested_smoke_port")"
  log="$(mktemp)"
  : >"$action_html"
  : >"$action_headers"
  : >"$export_csv"
  : >"$export_headers"

  cleanup() {
    if [[ -n "$server_pid" ]]; then
      kill "$server_pid" >/dev/null 2>&1 || true
      wait "$server_pid" >/dev/null 2>&1 || true
    fi
    rm -f "$log"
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

  action_status="$(curl -sS -D "$action_headers" -o "$action_html" -w '%{http_code}' \
    -X POST "http://127.0.0.1:${smoke_port}/people/actions/bulk-circle-membership" \
    -H 'content-type: application/x-www-form-urlencoded' \
    --data 'q=builders&circle=circle-builders&sort=lastEncounterDesc&page=1&selected=person-jordan&selection=person-morgan,person-jordan&operation=add&circleId=circle-climate' || true)"

  export_status="$(curl -sS -D "$export_headers" -o "$export_csv" -w '%{http_code}' \
    "http://127.0.0.1:${smoke_port}/people/export.csv?q=builders&circle=circle-builders&sort=lastEncounterDesc&page=1&selected=person-jordan&selection=person-morgan,person-jordan" || true)"

  if [[ "$action_status" != "200" ]] || [[ "$export_status" != "200" ]]; then
    cat "$log"
    [[ -s "$action_headers" ]] && cat "$action_headers"
    [[ -s "$action_html" ]] && cat "$action_html"
    [[ -s "$export_headers" ]] && cat "$export_headers"
    [[ -s "$export_csv" ]] && cat "$export_csv"
    phase_status=1
    echo "[${name}] FAILED"
    echo
    cleanup
    return
  fi

  if ! grep -F 'data-testid="workspaceActionResult"' "$action_html" >/dev/null || \
     ! grep -F 'data-updated-count="1"' "$action_html" >/dev/null || \
     ! grep -F 'data-skipped-count="1"' "$action_html" >/dev/null || \
     ! grep -Fi 'content-type: text/csv' "$export_headers" >/dev/null || \
     ! grep -Fi 'content-disposition: attachment; filename="' "$export_headers" >/dev/null || \
     ! grep -F 'Full Name,Organization,Role Title,Circles,Last Encounter Date,Last Encounter Event,Last Encounter Location,Notes' "$export_csv" >/dev/null || \
     ! grep -F 'Morgan Diaz' "$export_csv" >/dev/null || \
     ! grep -F 'Jordan Lee' "$export_csv" >/dev/null || \
     grep -Eq 'remoteAssetID|asset-jordan-001|asset-morgan|sourceCaptures|syncRecencyLabel' "$export_csv"; then
    cat "$log"
    cat "$action_headers"
    cat "$action_html"
    cat "$export_headers"
    cat "$export_csv"
    phase_status=1
    echo "[${name}] FAILED"
    echo
    cleanup
    return
  fi

  cat "$log"
  echo "[${name}] PASSED"
  echo "CSV artifact: $export_csv"
  echo
  cleanup
}

resolve_simulator

run_phase \
  "swift: RelationshipMemoryWorkspaceActionTests" \
  swift \
  xcodebuild test -scheme AllMyCircles -destination "$SWIFT_DESTINATION" -only-testing:AllMyCirclesTests/RelationshipMemoryWorkspaceActionTests

run_phase \
  "web: people-live-workspace-actions.test.js" \
  node \
  bash -lc "cd '$ROOT_DIR/web-companion' && node scripts/run-tests.mjs people-live-workspace-actions.test.js"

run_phase \
  "web: people-workspace-actions.contract.tsx" \
  node \
  bash -lc "cd '$ROOT_DIR/web-companion' && node scripts/run-tests.mjs people-workspace-actions.contract.tsx"

run_phase \
  "web: people-workspace-export.contract.tsx" \
  node \
  bash -lc "cd '$ROOT_DIR/web-companion' && node scripts/run-tests.mjs people-workspace-export.contract.tsx"

run_server_smoke_phase

if [[ $phase_status -ne 0 ]]; then
  echo "M003/S03 workspace action verifier is red. Review the failing phase logs above."
  exit 1
fi

echo "M003/S03 workspace action verifier passed."
