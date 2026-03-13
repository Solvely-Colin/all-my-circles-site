---
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
estimated_steps: 5
estimated_files: 8
---

# T04: Refresh the companion web routes and shell to match the Bento system
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
estimated_steps: 6
estimated_files: 5
---

# T04: Retire the proof caveat and close the assembled M002 runtime path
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
Bring the web companion up to the same product quality level as the refreshed mobile flows. This task adds the warm Bento shell at the root layout and reworks the people overview, person detail, and circles pages into premium list/detail/status compositions while staying on the existing live/seed continuity seam.

## Steps

1. Wire the new Bento shell into the App Router root layout and ensure global CSS is loaded exactly once from `app/layout.tsx`.
2. Refresh the people overview route with a premium sync panel, recent people list, and search/results sections using the new Bento primitives.
3. Refresh the person detail route with a stronger identity hero, circle chips, merged-history/source continuity cards, and clearer timeline grouping from the existing read-model contract.
4. Refresh the circles route with the same shell, hierarchy, and status treatment so it reads as the same product surface.
5. Run the existing web continuity tests, live-continuity command, and lint to confirm the companion still reads from the established data seam and remains executable.

## Must-Haves

- [ ] The web companion uses the shared Bento token hierarchy and warm shell rather than page-local styling hacks.
- [ ] All refreshed web routes stay on `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` through the existing session/read-model seams; no page bypasses those contracts.

## Verification

- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
- `cd web-companion && npm run test:e2e -- live-continuity`
- `cd web-companion && npm run lint`

## Observability Impact

- Signals added/changed: None new; web pages continue surfacing existing sync recency and live continuity errors from the established data seam.
- How a future agent inspects this: Review the root layout/global CSS plus the refreshed route components, then rerun the named continuity tests and live-continuity command.
- Failure state exposed: Structured live-continuity web error codes and visible sync panel state remain the primary diagnostics for companion failures.

## Inputs

- `web-companion/app/layout.tsx` — required App Router root for global CSS and shared shell composition.
- `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` — existing data seam that must remain authoritative.
- `web-companion/app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, and `app/(app)/circles/page.tsx` — current skeletal pages to recompose.
- T02 Bento web primitives and globals — shared visual system foundation.

## Expected Output

- `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx` — root Bento shell and reusable presentation layer.
- `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx` — refreshed real companion routes that still sit on the established continuity seam.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `web-companion/src/__tests__/people-live-continuity.integration.tsx` — passing after the route refresh, with any necessary low-cost semantic assertions updated.
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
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
