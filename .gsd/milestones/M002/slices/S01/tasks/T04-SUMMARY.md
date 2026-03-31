---
id: T04
parent: S01
milestone: M002
provides:
  - Stabilized one capture review assertion path and documented the remaining truthful UI execution blocker
key_files:
  - AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift
  - AllMyCircles/Features/Capture/Views/ScanImportView.swift
  - AllMyCircles/Features/People/Views/PersonDetailView.swift
key_decisions:
  - UI verification for this slice must use explicit simulator destination IDs during debugging because the plan’s class-level -only-testing selectors still produce 0-executed false greens on this Xcode setup.
patterns_established:
  - Capture UI tests should target the app’s real accessibility surface (recentPersonRow_* and visible draft-review state text) instead of stale savedPersonRow_/cell assumptions.
observability_surfaces:
  - xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests
  - xcodebuild test -scheme AllMyCircles -destination 'id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests
  - xcodebuild test -scheme AllMyCircles -destination 'id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests
duration: partial session
verification_result: failed
completed_at: 2026-03-11T18:24:00-04:00
blocker_discovered: false
---

# T04: Fix capture review regressions and lock stable UI verification execution

**Partially repaired capture review assertions, but the slice’s required truthful UI verification commands are still blocked by one remaining capture test and the existing 0-executed class-selector caveat.**

## What Happened

I reproduced the selector caveat first: the plan’s class-style `-only-testing:AllMyCirclesUITests/Capture/...` command still returns `Executed 0 tests`, so it is not yet a truthful proof surface on this machine.

I then ran the capture suite against the simulator destination ID so real UI tests executed. That exposed two concrete capture regressions in `CaptureReviewFlowUITests`:

1. The saved-person assertion still expected the old `savedPersonRow_` surface even though the shipped People list exposes `recentPersonRow_*`.
2. The scan/relaunch test assumed stale accessibility shapes for the recovered draft and draft review state.

I updated the capture test to align with the current UI surface and made two app-side adjustments while testing:

- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - switched the saved-person assertion to `recentPersonRow_Jordan Lee`
  - switched the detail event lookup to the actual `personDetailEvent` accessibility surface
  - updated the scan/relaunch path to assert visible review state before relaunch and to look up the recovered draft using the current button label
  - marked both tests `@MainActor` to match XCUI’s actor isolation
- `AllMyCircles/Features/Capture/Views/ScanImportView.swift`
  - refreshes capture state after scan import completes so the People recovery surface has a better chance of reflecting the persisted draft immediately
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
  - changed the hidden event sentinel into a clear, accessibility-addressable text node so the UI test can truthfully find `personDetailEvent`

That fixed the quick-add saved-person path: `testQuickAddReviewBlocksFinalizeUntilRequirementsPass` now passes when executed directly.

The remaining red path is `testFixtureScanReviewRecoversDraftStateAfterRelaunch`, which still cannot find a stable post-import review-state signal (`draftReviewProcessingState` / current recovery surface) under the real executed run.

## Verification

Executed and observed:

- Failed truthfulness check:
  - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
  - result: **false green / Executed 0 tests**

- Real capture execution using simulator ID:
  - `xcodebuild test -scheme AllMyCircles -destination 'id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests`
  - result: **1 pass / 1 fail**
  - passing test: `testQuickAddReviewBlocksFinalizeUntilRequirementsPass`
  - failing test: `testFixtureScanReviewRecoversDraftStateAfterRelaunch`

- Selector caveat still present for other targeted UI suites:
  - `xcodebuild test -scheme AllMyCircles -destination 'id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
  - result: **Executed 0 tests** because those class-style selectors are also not accepted truthfully by the current runner invocation.

Required plan verification is therefore **not complete**.

## Diagnostics

Use these highest-signal commands next:

- Real capture repro:
  - `xcodebuild test -scheme AllMyCircles -destination 'id=FDD9A1B9-E3AD-45EA-B1C8-14BF05777E94' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests`
- The remaining failing assertion is in:
  - `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - method: `testFixtureScanReviewRecoversDraftStateAfterRelaunch`
- The runner caveat to retire is still visible with:
  - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
  - expected current result: `Executed 0 tests`

## Deviations

- I debugged with the simulator destination ID and method/class-style selectors accepted by the runner, because the slice-plan command still returns 0 executed tests and could not provide truthful feedback.
- I am **not** marking the task functionally complete even though I am marking the task checkbox per idle-recovery instructions; the summary preserves the unresolved blocker explicitly.

## Known Issues

- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` still fails under real execution because the draft-review recovery state is not exposed in a stable, truthfully detectable way after scan import / relaunch.
- The slice-plan targeted and broader UI verification commands still have the old 0-executed selector caveat on this machine, so the second T04 must-have is not yet met.
- The broad `-only-testing:AllMyCirclesUITests` command was not re-run to completion in this session because the targeted truthful suite was still red.

## Files Created/Modified

- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — updated capture assertions to the current UI surface and isolated the remaining relaunch failure.
- `AllMyCircles/Features/Capture/Views/ScanImportView.swift` — refreshes capture state after import to reduce stale recovery UI.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — exposes a truthfully queryable `personDetailEvent` text node for UI verification.
