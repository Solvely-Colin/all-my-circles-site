---
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
estimated_steps: 4
estimated_files: 7
---

# T01: Lock the assembled proof boundary and Bento system contract
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
estimated_steps: 6
estimated_files: 6
---

# T01: Add failing assembled-proof coverage and truthful verification scripts
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
Define the truthful finishing boundary for S04 before visual work expands. This task confirms the executing regression surfaces that S04 can rely on, tightens any missing low-cost assertions for refreshed shells/semantics, and records the verification honesty rules that the rest of the slice must preserve.

## Steps

1. Review the existing executing mobile and web proof surfaces from S01-S03 and confirm which tests/commands already execute truthfully for imported-source review, person-detail projection, and hosted continuity.
2. Add any lightweight assertions needed to protect refreshed semantics or Bento shell hooks without creating a new fake proof harness or depending on the broken selector pattern.
3. Update the slice/task planning artifacts so the Bento-system contract, preserved accessibility hooks, and unresolved relaunch/selector caveat are explicit.
4. Run the selected proof commands to confirm the slice starts from a truthful executable verification baseline.

## Must-Haves

- [ ] The task keeps verification anchored to real executing proof surfaces: `scripts/verify-s01-live-continuity.sh`, `AdditionalIngestionSourcesUITests`, `PeopleOrganizationViewModelTests`, and the existing web continuity tests.
- [ ] Any new assertions added here are lightweight guards on refreshed semantics or shell composition, not a replacement runtime or speculative visual snapshot suite.

## Verification

- `bash scripts/verify-s01-live-continuity.sh`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`

## Observability Impact

- Signals added/changed: None beyond preserving the existing structured continuity, review, and detail truth surfaces as the authoritative proof boundary.
- How a future agent inspects this: Run the hosted continuity script plus the targeted mobile/web test commands named above.
- Failure state exposed: The existing hosted continuity failure phase, imported-source UI regression output, person-detail projection failures, and structured web continuity errors remain the primary localized failure signals.

## Inputs

- `.gsd/milestones/M002/slices/S04/S04-RESEARCH.md` — defines the truthful S04 recommendation and warns against selector-only proof.
- `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md` — names the still-red relaunch regression and broken selector shape that must remain explicit.
- `.gsd/milestones/M002/slices/S02/S02-SUMMARY.md` — identifies the executing imported-source UI proof surface.
- `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md` — identifies the projected person-detail and match-state truth surfaces.

## Expected Output

- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — explicit assembled proof boundary and verification honesty rules for S04.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` and/or `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — only if lightweight semantic guards are needed for the refresh.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and/or `web-companion/src/__tests__/people-live-continuity.integration.tsx` — only if the refreshed shell needs an extra low-cost contract assertion.
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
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
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
