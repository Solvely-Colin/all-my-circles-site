---
estimated_steps: 6
estimated_files: 6
---

# T01: Add failing assembled-proof coverage and truthful verification scripts

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

Define the real stopping condition for the final M002 slice before visual work starts. This task encodes the assembled mobile/web demo in tests and verification scripts, and makes false-green UI runs impossible by treating `Executed 0 tests` as failure.

## Steps

1. Extend the existing capture, recall, and sync UI tests to assert the refreshed hierarchy and preserved trust/attention surfaces that S04 will ship.
2. Extend the web companion contract/live-continuity tests so they cover the richer page shell and visible sync/detail continuity, not just bare data lists.
3. Create `scripts/verify-m002-mobile-surfaces.sh` to run the intended mobile proof commands and fail if any command reports `Executed 0 tests`.
4. Create `scripts/verify-m002-assembled.sh` to orchestrate the mobile proof script, the web companion verification, and the hosted S01 continuity regression with named phases.
5. Run the new scripts before implementation finishes and confirm they fail for real missing work instead of passing on selector quirks.
6. Record any command-shape constraints discovered here so later tasks style the surfaces that the proof scripts actually exercise.

## Must-Haves

- [ ] The milestone-close demo is represented in real failing mobile/web tests and two executable proof scripts.
- [ ] The new proof scripts reject false-green UI output by failing on `Executed 0 tests` and naming the bad phase directly.

## Verification

- `bash scripts/verify-m002-mobile-surfaces.sh`
- `bash scripts/verify-m002-assembled.sh`

## Observability Impact

- Signals added/changed: Per-phase executed-test counts and explicit failure phase labels in the new M002 proof scripts.
- How a future agent inspects this: Run `bash scripts/verify-m002-mobile-surfaces.sh` or `bash scripts/verify-m002-assembled.sh` and read the named failing phase.
- Failure state exposed: Zero-executed UI runs, relaunch-recovery regressions, web shell regressions, and hosted continuity failures become explicit script failures.

## Inputs

- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — existing relaunch and finalize proof surfaces, including the known remaining regression.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — current recall/search/detail navigation proof surface.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — current sync attention-state proof surface.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — current web continuity render contract.
- `scripts/verify-s01-live-continuity.sh` — truthful hosted continuity regression script to compose into milestone-close proof.

## Expected Output

- `scripts/verify-m002-mobile-surfaces.sh` — truthful mobile proof wrapper that rejects zero-executed UI runs.
- `scripts/verify-m002-assembled.sh` — milestone-close orchestrator for mobile, web, and hosted-continuity phases.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — extended assembled-flow assertions for refreshed capture/review/relaunch behavior.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — extended assertions for refreshed recall/detail hierarchy.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — extended assertions for refreshed sync hierarchy and attention surfaces.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — richer shell/detail continuity assertions for the refreshed web companion.
