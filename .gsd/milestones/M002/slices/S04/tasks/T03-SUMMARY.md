---
id: T03
parent: S04
milestone: M002
provides:
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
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
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
  - A real Bento-styled web companion shell plus fuller People/Detail mobile surfaces that preserve the existing continuity/search/detail contracts while matching the refreshed mobile visual system
key_files:
  - AllMyCircles/Features/People/Views/PeopleHomeView.swift
  - AllMyCircles/Features/People/Views/PersonDetailView.swift
  - web-companion/app/globals.css
  - web-companion/app/layout.tsx
  - web-companion/app/(app)/people/page.tsx
  - web-companion/app/(app)/circles/page.tsx
  - web-companion/app/(app)/people/[id]/page.tsx
  - web-companion/src/support/renderPeopleSyncCompanion.js
  - web-companion/src/support/renderPeopleSyncCompanion.ts
  - web-companion/server.mjs
key_decisions:
  - The web shell contract lives in `shell`, `sections`, and `detailPanels` on the render helper so tests can verify premium presentation without mutating the underlying people/sync data adapters.
patterns_established:
  - Keep the Bento shell vocabulary consistent across mobile and web: hero, supporting cards, restrained pills, and explicit continuity panels.
  - For the local companion server, inject the same CSS token file into the raw HTTP layout so the browser preview and page components do not drift visually.
observability_surfaces:
  - `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.test.js`
  - `bash scripts/verify-m002-mobile-surfaces.sh`
  - browser assertions on `http://127.0.0.1:3001/people` and `/people/person-jordan`
duration: 1h 10m
verification_result: passed
completed_at: 2026-03-12T19:05:21Z
blocker_discovered: false
---

# T03: Refresh people/detail and web companion surfaces on the same Bento system

**Carried the Bento system into People/Detail and turned the web companion from bare scaffolding into a real premium shell with stable presentation contracts.**

## What Happened

On mobile, this task finished the job that T02 only partially pulled forward. `PeopleHomeView` now hides the stock list chrome, uses the Bento canvas, and presents recovery, recall, result, and empty states inside the same restrained card language as capture and sync. `PersonDetailView` now uses Bento cards for memberships, encounter history, merge outcome, and source captures so the detail screen reads as one composed memory surface instead of an identity card plus plain list rows.

On the web side, I added a real styling seam through `web-companion/app/globals.css` and imported it from `app/layout.tsx`. The people, circles, and person-detail routes now render against the same warm-paper / restrained-accent vocabulary instead of bare headings and bullets. The local companion server was updated to inject that same CSS file into its raw HTTP layout, so the live browser preview reflects the same shell as the app route files instead of diverging into a second unstyled implementation.

To keep the proof contract honest, I updated `renderPeopleSyncCompanion.{js,ts}` to expose a stable shell/section/detail-panel structure on top of the existing sync and people data. That satisfies the T01 failing contract without polluting the underlying data adapters with UI-only concerns.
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

## Verification

Ran:

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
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
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.test.js`
- `bash scripts/verify-m002-mobile-surfaces.sh`
- Browser verification on `http://127.0.0.1:3001/people`
- Browser verification on `http://127.0.0.1:3001/people/person-jordan`

Observed results:

- Web companion tests passed (3/3) with the new shell/section/detail-panel contract.
- `bash scripts/verify-m002-mobile-surfaces.sh` passed with real executed tests across capture premium surface proof, people/detail proof, and sync attention proof.
- Browser assertions passed on the people shell route for the new hero and companion sections.
- Browser assertions passed on the Jordan Lee detail route for identity, timeline, and preserved encounter content.

## Diagnostics

- Use `renderPeopleSyncCompanion.{js,ts}` when you need the stable presentation contract the tests assert against (`shell`, `sections`, `detailPanels`).
- Use `web-companion/app/globals.css` as the source of truth for the current web Bento shell styling.
- For live preview of this branch’s web companion, use the local server on `PORT=3001` rather than port 3000 if another stale process is already occupying the default port.

## Deviations

- Updated `web-companion/server.mjs` in addition to the page files so the local browser preview reflects the same styling seam as the route components.
- Deepened the People/Detail mobile refresh beyond the hero hooks added in T02 so the surfaces actually share the Bento system instead of only satisfying the test identifiers.

## Known Issues

- The broader assembled proof still remains: scan-import relaunch recovery and final milestone-close orchestration are not closed by T03.
- The existing process on port 3000 was serving stale UI from outside this branch’s current server implementation; the verified T03 preview used `PORT=3001` instead.

## Files Created/Modified

- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — fuller Bento treatment for recovery, recall, results, and empty states
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — fuller Bento treatment for memberships, encounter history, merge outcome, and source captures
- `web-companion/app/globals.css` — shared web Bento tokens and layout/card styling
- `web-companion/app/layout.tsx` — imported the shared global styling seam
- `web-companion/app/(app)/people/page.tsx` — real people workspace shell on the Bento system
- `web-companion/app/(app)/circles/page.tsx` — real circles shell on the Bento system
- `web-companion/app/(app)/people/[id]/page.tsx` — real person detail shell on the Bento system
- `web-companion/src/support/renderPeopleSyncCompanion.js` — stable shell/section/detail-panel contract for executable web proof
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — TypeScript companion of the same render contract
- `web-companion/server.mjs` — local browser server now injects the shared CSS and renders the refreshed shell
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
