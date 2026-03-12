---
estimated_steps: 5
estimated_files: 6
---

# T05: Run milestone-close assembled proof and document the truthful closeout boundary

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

Close the slice and milestone honestly. This task reruns the assembled hosted continuity, mobile regression, and web continuity commands after the refresh, performs focused human/UAT review of the premium Bento result, and updates the milestone artifacts so the product’s proven state and the remaining R020 caveat are explicit.

## Steps

1. Run the hosted continuity script to confirm the refreshed milestone still passes the trusted mobile-to-backend-to-web proof boundary from S01.
2. Run the targeted mobile regression command that covers imported-source review, saved-detail projection, and persistence after the UI refresh.
3. Run the targeted web contract/integration/live-continuity/lint commands after the companion refresh.
4. Perform focused human/UAT review of the refreshed mobile and web flows, checking Bento consistency, calm hierarchy, preserved trust separation, and premium cross-surface feel.
5. Update slice and milestone artifacts with the exact proof results, what requirements were advanced/validated, and the remaining unresolved relaunch/selector caveat.

## Must-Haves

- [ ] The closeout explicitly separates what S04 proves for R019, R021 support, and R024 from what remains open under R020.
- [ ] The summary and state artifacts describe the final assembled product truthfully enough that a future agent can continue without re-discovering the verification boundary.

## Verification

- `bash scripts/verify-s01-live-continuity.sh`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx && npm run test:e2e -- live-continuity && npm run lint`
- Human/UAT notes recorded in the slice summary or UAT artifact.

## Observability Impact

- Signals added/changed: None new at runtime; this task hardens future-agent observability by recording the final proof boundary and remaining caveats in durable artifacts.
- How a future agent inspects this: Read `S04-SUMMARY.md`, `.gsd/STATE.md`, and any UAT notes, then rerun the exact commands captured there.
- Failure state exposed: Final closeout artifacts will record which phase failed if a verification command regresses and will preserve the unresolved relaunch/selector caveat if it still exists.

## Inputs

- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — source of truth for the final assembled verification list.
- `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md` — authoritative wording for the unresolved relaunch/selector caveat that must not be hidden.
- T03 and T04 outputs — refreshed mobile and web product surfaces to verify and summarize.

## Expected Output

- `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md` — truthful slice closeout with executed verification and explicit caveats.
- `.gsd/PROJECT.md`, `.gsd/STATE.md`, and `.gsd/DECISIONS.md` — updated durable project state and any structural verification/design decisions introduced by S04.
- Optional `S04-UAT.md` if a separate UAT artifact is needed for visual review notes.
