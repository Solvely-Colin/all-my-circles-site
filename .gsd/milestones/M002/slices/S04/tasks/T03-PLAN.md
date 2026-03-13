---
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
estimated_steps: 5
estimated_files: 8
---

# T03: Refresh the touched mobile flows with Bento composition while preserving truth surfaces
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

# T03: Refresh people/detail and web companion surfaces on the same Bento system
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
Apply the Bento system to the real M002 mobile flows: capture launcher, draft review, people home, person detail, circles, and sync. The work must improve hierarchy and feel while preserving the persisted trust/diagnostic surfaces and stable accessibility hooks that S02/S03 proof already depends on.

## Steps

1. Rework `CaptureHomeView` into a premium launcher with one hero/status moment and calmer entry cards for quick add, imports, and scans.
2. Recompose `DraftReviewView` around elevated Bento sections for identity, encounter, source trust, match trust, diagnostics, and finalize, keeping the import-vs-match separation and action-aware CTA intact.
3. Refresh `PeopleHomeView` and `CirclesHomeView` with Bento list/detail cards, recall controls, recovery status treatment, and clearer recent/result groupings.
4. Refresh `PersonDetailView` and `SyncStatusView` into premium detail/status dashboards that surface merge/source continuity and sync attention state without flattening the underlying truth surfaces.
5. Run the executing mobile regression suites to confirm the refreshed UI preserved functionality, identifiers, and durable diagnostics.

## Must-Haves

- [ ] All six touched mobile screens visibly use the shared Bento system and preserve one deliberate hero/status moment per screen instead of uniform card spam.
- [ ] S02/S03 truth surfaces stay intact: import trust remains separate from match trust, projected person-detail source/merge data remains authoritative, and existing accessibility/test identifiers continue to work.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`

## Observability Impact

- Signals added/changed: None new; this task must preserve existing diagnostics surfaces and visual prominence for blockers, ambiguous decisions, and sync attention.
- How a future agent inspects this: Use the existing UI tests plus the stable identifiers in `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView` to confirm the refreshed UI still exposes the same underlying state.
- Failure state exposed: Validation blockers, ambiguous-match review requirements, merge outcome summaries, and sync failure summaries remain visible in the refreshed UI.

## Inputs

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared visual primitives from T02.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — source of truth for draft review and trust state.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — source of truth for recent people, circles, and person detail snapshots.
- `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md` — reminds this task to style projected truth surfaces, not replace them.

## Expected Output

- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `PersonDetailView.swift`, `CirclesHomeView.swift`, and `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — refreshed real mobile surfaces using shared Bento composition.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` and `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — still passing and, if needed, lightly tightened for preserved semantics.
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
Carry the same design language into the people/recall/detail flows and the web companion so M002 reads as one assembled product rather than a refreshed capture flow bolted onto older shells.

## Steps

1. Refresh `PeopleHomeView` so recovery, recall, circle filters, recent people, and recall results use the new Bento hierarchy while preserving current behavior and identifiers.
2. Refresh `PersonDetailView` so identity, memberships, encounter history, merge outcomes, and source captures feel composed and easier to scan without hiding continuity details.
3. Add a minimal web styling seam through `app/layout.tsx` and `app/globals.css` for neutral surfaces, accent usage, typography, and card/list treatments aligned to the design direction.
4. Rework the web people and circles pages onto that styling seam so sync state, recent people, search results, and circles feel like real product surfaces instead of bare lists.
5. Preserve the current data contracts and test entrypoints; do not replace the seeded/live adapters or weaken continuity diagnostics to make the UI prettier.
6. Re-run the mobile/web proof surfaces and tighten anything that regresses continuity visibility or stable hooks.

## Must-Haves

- [ ] People/detail mobile surfaces and the web companion share the same Bento visual system as capture/review/sync.
- [ ] The refreshed web and people/detail surfaces preserve the existing continuity, search, merge/source, and sync diagnostics used by tests and future agents.

## Verification

- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.test.js`
- `bash scripts/verify-m002-mobile-surfaces.sh`

## Observability Impact

- Signals added/changed: None at the underlying data layer; this task keeps existing person-detail and web continuity outputs while making them visually structured.
- How a future agent inspects this: Use the same `peopleRecall*`, `personDetail*`, and web companion render/test contracts after the refresh.
- Failure state exposed: Sync failure text, merge outcome summaries, source diagnostics, and recall-empty guidance remain visible on the refreshed surfaces.

## Inputs

- `DESIGN_DIRECTION.md` — the locked Bento direction for hierarchy, palette restraint, and premium surface treatment.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — current recall/recovery/recent/results shell.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — current saved-detail continuity and merge/source surface.
- `web-companion/app/layout.tsx` — current empty shell for web pages.
- `web-companion/app/(app)/people/page.tsx` — current bare people page.
- `web-companion/app/(app)/circles/page.tsx` — current bare circles page.

## Expected Output

- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — refreshed recall/recovery/recent/results surface using Bento hierarchy.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — refreshed detail surface with better continuity and merge/source scanability.
- `web-companion/app/layout.tsx` — shared web shell that imports the new styling seam.
- `web-companion/app/globals.css` — restrained Bento-aligned web tokens and component styles.
- `web-companion/app/(app)/people/page.tsx` — real people workspace surface on the new web system.
- `web-companion/app/(app)/circles/page.tsx` — real circles workspace surface on the new web system.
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
