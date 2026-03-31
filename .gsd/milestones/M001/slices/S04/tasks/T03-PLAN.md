---
estimated_steps: 5
estimated_files: 6
---

# T03: Ship the mobile account/sync surface and app composition wiring

**Slice:** S04 — Account-backed sync and web companion integration
**Milestone:** M001

## Description

Expose sync as a real user-facing mobile capability. This task wires the new session and sync services into the app composition root and ships the account/sync UI that tells the truth about local-only mode, active sync, healthy state, and attention-needed failures.

## Steps

1. Inject the new auth/session and sync coordinator services from `AllMyCirclesApp` so they are available to the app shell without disrupting the existing capture/people/circles flows.
2. Add a dedicated sync/account view model that derives user-facing state from the durable sync diagnostics and session status.
3. Add a visible account/sync entrypoint in `RootView` or adjacent app chrome, keeping signed-out/local-only use explicit and useful.
4. Implement the sync status screen with last sync time, pending counts, failure phase, retry action, and stable accessibility identifiers for UI tests.
5. Run the sync status unit/UI tests until the mobile sync surface is green.

## Must-Haves

- [ ] The app clearly distinguishes signed-out/local-only, syncing, healthy, and attention-needed states.
- [ ] Sync/account UI is reachable from the real app shell, not only via debug entrypoints.
- [ ] Retry and diagnostics surfaces are visible without leaking secrets or raw payloads.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncStatusViewModelTests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
- Manual simulator smoke check path: open the sync/account surface from the app shell and confirm local-only plus attention-needed states are readable.

## Observability Impact

- Signals added/changed: User-facing sync summary state, pending counts, retry affordance, and last sync/failure details.
- How a future agent inspects this: Mobile sync UI plus stable accessibility identifiers provide a first-class runtime inspection surface.
- Failure state exposed: Session loss, pending work, and recoverable sync errors become visible in the app shell.

## Inputs

- `AllMyCircles/App/AllMyCirclesApp.swift` — existing composition root for store and view models.
- `AllMyCircles/App/RootView.swift` — current top-level tabs and navigation shell.
- T02 output — sync coordinator and durable diagnostics must exist before the UI can be truthful.

## Expected Output

- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — user-facing sync state derivation.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — real mobile sync/account surface.
- `AllMyCircles/App/AllMyCirclesApp.swift` and `AllMyCircles/App/RootView.swift` — app composition and navigation wiring for sync.
