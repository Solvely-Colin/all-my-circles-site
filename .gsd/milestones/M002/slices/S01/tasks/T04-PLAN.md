---
estimated_steps: 5
estimated_files: 6
---

# T04: Fix capture review regressions and lock stable UI verification execution

**Slice:** S01 — Live backend continuity and proof hardening
**Milestone:** M002

## Description

Remove the remaining UI-proof caveat by fixing the failing capture review tests and locking the exact targeted and broader UI verification commands that truthfully execute the intended suites. This turns R020 from partially improved into actually delivered for S01.

## Steps

1. Reproduce the failing capture review assertions and inspect whether the regression is in UI identifiers, seed timing, persistence recovery, or saved-person rendering.
2. Repair the app or UI-test harness so recovered-draft and saved-person expectations are stable on the intended simulator destination.
3. Tighten any identifiers, seeded fixtures, or test waits needed for truthful capture/recall/sync execution without masking real regressions.
4. Re-run the targeted capture, recall, and sync suites until green.
5. Run the broader `AllMyCirclesUITests` command and confirm it executes real tests instead of returning a 0-executed false green.

## Must-Haves

- [ ] `CaptureReviewFlowUITests` passes truthfully on the supported simulator destination.
- [ ] The targeted and broader UI commands execute intended suites and retire the old selector/execution caveat for S01 proof.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests`

## Observability Impact

- Signals added/changed: More reliable UI identifiers/seed behavior and truthful xcodebuild execution coverage for capture, recall, and sync suites.
- How a future agent inspects this: The targeted and broad xcodebuild commands named in the slice plan.
- Failure state exposed: If capture recovery or saved-person rendering regresses again, the targeted UI suite fails with specific assertions rather than being hidden by 0-executed selector behavior.

## Inputs

- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — current red proof surface called out in slice research.
- Existing recall and sync UI test suites — already-green comparators that must stay truthful while capture is repaired.

## Expected Output

- Updated UI tests and touched app views — stable capture review proof.
- Green targeted and broad UI verification commands — durable R020 evidence for this slice.
