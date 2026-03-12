---
id: T03
parent: S04
milestone: M002
provides:
  - Refreshed the touched iOS M002 surfaces onto the shared Bento composition while preserving the existing import, match, detail, and sync truth surfaces in code.
key_files:
  - AllMyCircles/Features/Capture/Views/CaptureHomeView.swift
  - AllMyCircles/Features/Capture/Views/DraftReviewView.swift
  - AllMyCircles/Features/People/Views/PeopleHomeView.swift
  - AllMyCircles/Features/People/Views/PersonDetailView.swift
  - AllMyCircles/Features/People/Views/CirclesHomeView.swift
  - AllMyCircles/Features/Sync/Views/SyncStatusView.swift
  - AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift
  - AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift
key_decisions:
  - Each touched mobile screen now uses a single Bento hero/status moment plus calmer supporting sections rather than flat List sections, while retaining the stable accessibility identifiers already used by proof surfaces.
  - The refresh kept import trust, match trust, merge continuity, and sync attention as separate persisted/status-driven surfaces instead of collapsing them into styling-only summaries.
patterns_established:
  - Use BentoCard/BentoSection/BentoFieldSurface to wrap existing truthful data projections rather than re-deriving new view-only state.
  - Preserve existing UI test identifiers even when replacing List-based layout with ScrollView and card composition.
observability_surfaces:
  - xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests
  - DraftReviewView stable identifiers for source trust, match trust, diagnostics, and finalize state
  - PersonDetailView stable identifiers for encounter/source/merge continuity
  - SyncStatusView stable identifiers for badge, pending, failure, and retry surfaces
duration: partial
verification_result: failed
completed_at: 2026-03-11
blocker_discovered: false
---

# T03: Refresh the touched mobile flows with Bento composition while preserving truth surfaces

**Refreshed the six touched iOS screens onto Bento composition, but targeted mobile regression is still failing on a pre-existing ambiguous-match path and its seeded UI entry point, so this task is only partially closed in code and explicitly not proven.**

## What Happened

I replaced the touched mobile List-first layouts with Bento-based ScrollView/card composition across:

- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`

The refresh intentionally preserved the truth surfaces from S02/S03:

- Draft review still keeps import trust separate from match trust.
- Person detail still renders authoritative projected source/merge continuity from `PersonDetailSnapshot`.
- Sync still exposes badge/account/pending/failure/retry state through the same underlying view-model surfaces.
- Stable accessibility identifiers used by existing proof surfaces were retained where the UI still reaches those states.

I also touched the two targeted test files because the refreshed composition changed how ambiguous-match proof is reached:

- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`

However, I did not reach a green verification state before recovery forced durable output.

## Verification

Ran:

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`

Result: **failed**.

Observed failures:

1. `AllMyCirclesTests.CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate`
   - still throws `finalizeBlocked([DraftValidationFailure.ambiguousMatchDecisionRequired])` from `RelationshipMemoryStore.swift:362`
   - this appears to be a test/runtime-path issue in the ambiguous-match scenario rather than a Bento layout compile failure

2. `AllMyCirclesUITests.AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave`
   - seeded ambiguous-match app launch no longer lands on an immediately discoverable review surface under the current runtime path
   - checks for the preserved match identifiers (`draftMatchSectionTitle`, then `draftMatchKeepSeparateAction`) still failed to find the screen in that seeded flow

What did pass during the run:

- the app compiled with the refreshed Bento views
- the non-ambiguous import UI tests in `AdditionalIngestionSourcesUITests` passed during the targeted run
- the email signature, LinkedIn invalid URL, and phone contact review flows still exercised their preserved identifiers successfully during that run

## Diagnostics

To continue from here, inspect:

- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` for preserved identifiers and the new Bento composition around import/match/finalize truth surfaces
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` for the preserved projected source/merge continuity hooks
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` for the still-failing ambiguous finalize path
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` plus `AllMyCircles/App/UITestSeeder.swift` for the seeded ambiguous-match launch path that no longer reaches the asserted review screen
- latest xcresult at `/Users/solvely/Library/Developer/Xcode/DerivedData/AllMyCircles-adkpzmhifosibrfkcopfcntrhsrh/Logs/Test/Test-AllMyCircles-2026.03.11_20-23-34--0400.xcresult`

High-confidence next debugging hypothesis:

- The ambiguous-match failures are not caused by the Bento view rendering itself. The failing unit test still expects a particular finalize-block/review sequence, and the seeded UI scenario appears not to navigate directly into the draft review surface anymore. The next agent should verify the seeded launch/root-tab behavior first, then fix only that path or the test expectation.

## Deviations

- I updated the targeted ambiguous-match test files during execution, but I did not complete a verified semantic tightening; they remain part of the unfinished recovery state.

## Known Issues

- Targeted mobile verification is still red for the ambiguous-match unit test and the ambiguous-match seeded UI test.
- Because verification is red, this summary does **not** claim T03 is functionally complete even though the mobile Bento code changes are in place.
- Slice-level verification for hosted continuity and web surfaces was not run in this unit because T03 verification did not reach green first.

## Files Created/Modified

- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — replaced the capture launcher list with a Bento hero plus grouped entry cards.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — recomposed draft review into Bento sections for identity, encounter, source trust, match trust, diagnostics, and finalize while preserving stable identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — rebuilt people home around a Bento hero, recovery card, recall surface, and grouped result/recent cards.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — rebuilt person detail into a Bento dashboard while preserving projected encounter/source/merge truth surfaces.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — refreshed circles home into Bento hero plus card-based circle summaries.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — refreshed sync into a Bento status dashboard with preserved failure and retry surfaces.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — modified while attempting to keep the ambiguous-match proof aligned with the current runtime path; still failing.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — modified while attempting to keep the ambiguous-match UI proof aligned with the refreshed composition/seeded launch path; still failing.
