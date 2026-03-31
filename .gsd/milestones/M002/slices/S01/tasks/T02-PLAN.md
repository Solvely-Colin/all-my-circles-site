---
estimated_steps: 5
estimated_files: 6
---

# T02: Wire mobile runtime selection and live sync backend diagnostics

**Slice:** S01 — Live backend continuity and proof hardening
**Milestone:** M002

## Description

Replace the hardwired fake mobile sync/auth bootstrap with runtime selection that can choose a live backend implementation while preserving local-first deterministic modes. This task also extends the existing sync diagnostics so live adapter failures stay inspectable.

## Steps

1. Add or extend app launch configuration so the app can choose fake versus live auth/session and sync backend implementations from environment/runtime settings.
2. Implement `LiveSyncBackendClient` behind `SyncBackendClient` using the hosted schema contract for the S01-supported entity set.
3. Keep `SyncCoordinator` orchestration intact while routing uploads and record sync through the selected backend client.
4. Persist and surface adapter-specific failure codes, timestamps, and retry context through existing sync metadata and status view-model surfaces.
5. Run the mobile live contract tests and sync-status UI verification until they pass against both success and failure-path expectations.

## Must-Haves

- [ ] Mobile bootstrap can select a live backend path without removing fake/test seams or blocking local-first capture.
- [ ] Existing sync diagnostics expose enough structured state to localize live auth/network/schema failures.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Sync/LiveSyncBackendClientTests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/Sync`

## Observability Impact

- Signals added/changed: Runtime backend-selection state, adapter failure codes, last attempted timestamps, retry counts, and redacted failure summaries.
- How a future agent inspects this: Sync status UI/view-model assertions plus `RelationshipMemoryStore` sync metadata queried by tests.
- Failure state exposed: Whether sync failed due to auth, transport, or backend-contract issues becomes inspectable without reproducing blind.

## Inputs

- `AllMyCircles/App/AllMyCirclesApp.swift` — current hardwired fake bootstrap to replace with runtime composition.
- `AllMyCirclesTests/Sync/LiveSyncBackendClientTests.swift` — failing proof target from T01.

## Expected Output

- `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift` — live hosted-backend implementation behind the existing sync protocol seam.
- Updated mobile bootstrap and diagnostics files — runtime-selectable live sync path with inspectable failure metadata.
