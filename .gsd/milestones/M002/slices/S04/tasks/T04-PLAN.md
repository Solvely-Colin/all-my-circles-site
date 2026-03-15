---
estimated_steps: 6
estimated_files: 5
---

# T04: Retire the proof caveat and close the assembled M002 runtime path

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

Finish the final M002 slice by making the assembled proof path truthful. This task closes the remaining relaunch/selector caveat, verifies the full mobile/web continuity path on the refreshed surfaces, and leaves one milestone-close command that future agents can trust.

## Steps

1. Reconcile the remaining capture-relaunch proof gap by fixing the relaunch recovery behavior or by routing the proof command through a stronger executed-test contract that exercises the same truth surface honestly.
2. Ensure the mobile proof script runs the real capture, recall, and sync UI surfaces that S04 refreshed and reports named phases plus executed-test counts.
3. Ensure the assembled proof script composes mobile UI proof, web companion proof, and `scripts/verify-s01-live-continuity.sh` into one milestone-close flow.
4. Run the full assembled proof and capture the exact remaining caveat only if it is still truthful and strictly narrower than the old false-green selector problem.
5. Confirm the happy path (live continuity + review/detail flow) and one attention path (sync failure or ambiguous-review attention) are both included in the assembled verification.
6. Leave the repo with the proof command and phase output as the authoritative inspection surface for future M003 planning.

## Must-Haves

- [ ] The remaining UI-proof caveat is either fixed or replaced by a narrower truthful command contract that does not allow false-green results.
- [ ] One assembled milestone-close command proves live continuity, refreshed mobile/web surfaces, and at least one attention path with named phase output.

## Verification

- `bash scripts/verify-m002-assembled.sh`
- `bash scripts/verify-s01-live-continuity.sh`

## Observability Impact

- Signals added/changed: The M002 assembled proof command becomes the durable milestone-close inspection surface with phase names and executed-test visibility.
- How a future agent inspects this: Run `bash scripts/verify-m002-assembled.sh` first; use the reported failing phase to drill into mobile UI, web companion, or hosted continuity.
- Failure state exposed: Relaunch recovery regressions, zero-executed UI runs, hosted continuity failures, and missing attention-state surfaces become explicit phase failures instead of caveated prose.

## Inputs

- `scripts/verify-m002-mobile-surfaces.sh` — the truthful mobile proof wrapper created in T01 and exercised through T02/T03.
- `scripts/verify-s01-live-continuity.sh` — authoritative hosted continuity regression surface from S01.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — relaunch recovery truth surface still carrying the known gap.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — people/recall/detail truth surface for assembled mobile proof.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — sync attention truth surface for assembled mobile proof.

## Expected Output

- `scripts/verify-m002-assembled.sh` — authoritative milestone-close proof command with named phases.
- `scripts/verify-m002-mobile-surfaces.sh` — final truthful mobile proof wrapper with no false-green selector path.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — reconciled relaunch recovery proof surface.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — final assembled recall/detail proof surface.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — final assembled sync attention proof surface.
