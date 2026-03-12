---
estimated_steps: 5
estimated_files: 8
---

# T03: Refresh the touched mobile flows with Bento composition while preserving truth surfaces

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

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
