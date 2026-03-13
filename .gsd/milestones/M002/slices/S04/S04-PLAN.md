# S04: Bento refresh and assembled milestone proof

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
**Goal:** Apply a shared Bento-guided design system across the touched M002 mobile and web surfaces, then close the milestone with truthful assembled proof for live continuity, additional ingestion, review quality, and conservative matching.
**Demo:** A user can move through the refreshed capture, review, people, person detail, circles, sync, and companion web flows and experience one coherent premium Bento system while the milestone-close proof exercises the real hosted continuity seam plus the executing import/match review surfaces without hiding the remaining relaunch selector caveat.

## Must-Haves

- Shared Bento tokens and reusable UI primitives exist for both SwiftUI and the Next.js companion so the refreshed surfaces read as one system instead of ad hoc per-screen restyles.
- The M002-touched mobile surfaces are materially refreshed: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, and `SyncStatusView`.
- The relevant web companion surfaces are materially refreshed: `app/layout.tsx`, `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, and `app/(app)/circles/page.tsx`.
- The refresh preserves existing accessibility identifiers and persisted trust/diagnostic surfaces from S01-S03 so executing UI proof remains truthful.
- Slice-close verification includes the trustworthy hosted continuity command plus actually executing mobile/web regression coverage for the refreshed ingestion/review/detail surfaces.
- Milestone-close proof language remains honest about the unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` regression and the `-only-testing` selector quirk where commands can report `Executed 0 tests`.
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
**Goal:** Apply a coherent Bento-guided visual system across the mobile and web surfaces touched in M002, while closing the milestone with one truthful assembled proof path for live continuity, imported-source review, conservative matching, and visible sync attention.
**Demo:** A user can move through refreshed capture, review, people, detail, sync, and web companion flows that feel materially more premium and calm than M001, then run one milestone proof command that exercises the assembled M002 system and fails honestly if relaunch recovery, executed-test coverage, live continuity, or attention-state surfaces regress.

## Must-Haves

- Shared Bento-aligned styling primitives exist for the M002-touched mobile and web surfaces instead of ad hoc per-screen tint overrides.
- Capture, review, sync, recall, and saved-detail flows preserve the trust and diagnostic surfaces from S01–S03 while presenting them through a calmer premium hierarchy.
- The web companion surfaces touched by M002 use the same product language and visibly reflect sync state, recent people, circles, and saved detail continuity rather than remaining bare scaffolding.
- Milestone-close proof covers one happy path and one attention/failure path across live continuity, additional ingestion, conservative matching, and sync diagnostics.
- The known targeted `xcodebuild -only-testing` false-green caveat is retired or truthfully replaced by a stronger executable proof contract that fails on `Executed 0 tests`.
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

## Proof Level

- This slice proves: final-assembly
- Real runtime required: yes
- Human/UAT required: yes

## Verification

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
- `bash scripts/verify-s01-live-continuity.sh`
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
- `cd web-companion && npm run test:e2e -- live-continuity`
- `cd web-companion && npm run lint`
- Human/UAT: run the refreshed mobile app and local web companion, then visually confirm the touched flows use one restrained Bento hierarchy with a single hero/status moment per screen, preserved trust separation, and premium consistency across light/dark variants.

## S04 Proof Boundary

- Authoritative executing proof surfaces for this slice are limited to `scripts/verify-s01-live-continuity.sh`, `AllMyCirclesUITests/AdditionalIngestionSourcesUITests`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, and the existing hosted web continuity test that the runner maps from `src/__tests__/people-live-continuity.integration.tsx` to `src/__tests__/people-live-continuity.test.js`.
- S04 visual work must preserve the stable accessibility identifiers already exercised by those surfaces, especially the draft source/match/finalize hooks in `DraftReviewView` and the saved-detail encounter/source/merge hooks in `PersonDetailView`.
- New verification added during S04 must stay lightweight and semantic: shell/layout assertions, status/detail contract checks, and preserved IDs are acceptable; screenshot baselines, fake Bento preview harnesses, or selector-only proof replacements are not.
- The known relaunch regression at `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains open until directly retired by execution. S04 must continue to state that caveat plainly.
- The generated-project `xcodebuild -only-testing` selector quirk remains open. Any green result that reports `Executed 0 tests` is not sufficient proof on its own; when that happens, the slice must lean on the hosted continuity script and explicitly note the caveat instead of overstating confidence.

## Observability / Diagnostics

- Runtime signals: existing persisted sync metadata, `ContactDraft.matchCandidates` / `matchDecision` / `matchAttentionState`, imported-source diagnostics, and structured live-continuity web error codes remain the primary signals; S04 must not replace them with styling-only cues.
- Inspection surfaces: `scripts/verify-s01-live-continuity.sh`, `AdditionalIngestionSourcesUITests`, `PeopleOrganizationViewModel.PersonDetailSnapshot`, `DraftReviewView` stable identifiers, `SyncStatusView`, and `web-companion/lib/data/live-people.ts` structured failures.
- Failure visibility: preserved review blockers, ambiguous-match messaging, sync failure summaries, retry counts, and web live-continuity failure codes; milestone-close proof must explicitly note the still-red relaunch recovery test and any 0-executed selector output.
- Redaction constraints: do not add logs or UI copy that expose tokens, raw hosted payloads, or private imported source material beyond the already persisted user-facing review/source surfaces.

## Integration Closure

- Upstream surfaces consumed: `CaptureFlowViewModel`, `PeopleOrganizationViewModel.PersonDetailSnapshot`, `RelationshipMemoryStore` persisted diagnostics, `scripts/verify-s01-live-continuity.sh`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, and the S02/S03 executing UI and persistence tests.
- New wiring introduced in this slice: shared Bento token/primitives on iOS and web, a root-level web global CSS/layout shell, refreshed composition on the touched mobile and web screens, and milestone-close proof documentation that ties the visual assembly back to the already-proven runtime seams.
- What remains before the milestone is truly usable end-to-end: only the previously documented unresolved relaunch recovery regression and selector-discovery quirk under R020; this slice must not claim those are retired unless execution proves it.

## Tasks

- [x] **T01: Lock the assembled proof boundary and Bento system contract** `est:1h`
  - Why: S04 needs truthful finishing criteria before visual work starts so the slice closes on real assembled proof instead of subjective styling claims.
  - Files: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`, `.gsd/milestones/M002/slices/S04/tasks/T01-PLAN.md`, `web-companion/package.json`, `web-companion/src/__tests__/people-live-continuity.integration.tsx`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
  - Do: Confirm and, where needed, tighten the verification targets around the already-executing import/match/detail/web continuity surfaces; add any missing lightweight assertions for refreshed semantics/design-shell hooks without creating a fake proof harness; codify the Bento-system contract and milestone-close caveat language in the slice/task plans so later tasks preserve honest verification boundaries.
  - Verify: `bash scripts/verify-s01-live-continuity.sh`, `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`, and `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
  - Done when: The slice has an explicit executable proof boundary for hosted continuity, refreshed mobile review/detail flows, and companion continuity, and the plan documents the remaining R020 caveat instead of implying it is gone.
- [x] **T02: Build shared Bento tokens and premium primitives across iOS and web** `est:1h30m`
  - Why: The refresh will sprawl and look inconsistent unless both platforms start from one shared visual contract.
  - Files: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift`, `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift`, `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`
  - Do: Add SwiftUI Bento tokens for paper/elevated/ink/accent/warm/status surfaces plus shared card/section/button/field wrappers; centralize the existing validation/confidence component styling onto those tokens; add root global CSS and small web shell/primitives that mirror the same palette, spacing, and hero/card hierarchy; preserve existing IDs and semantic content.
  - Verify: `cd web-companion && npm run lint` and targeted app/build verification after the token layer compiles cleanly on both platforms.
  - Done when: Both platforms have reusable Bento theme primitives in place and existing status/field components render through the shared system instead of local one-off colors and fills.
- [x] **T03: Refresh the touched mobile flows with Bento composition while preserving truth surfaces** `est:2h`
  - Why: R024 is not met until the user-facing M002 mobile flows visibly embody the Bento direction without breaking S02/S03 review and diagnostic proof.
  - Files: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Do: Recompose each touched SwiftUI screen around one hero/status moment, elevated Bento cards, calmer grouped sections, clearer trust separation, and improved spacing/typography; keep all persisted diagnostics, trust-state messaging, and accessibility hooks stable; use projected detail/draft surfaces from S03 rather than re-deriving data in the views.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
  - Done when: The touched mobile screens visibly share the Bento hierarchy, all executing review/detail/import proofs stay green, and no existing proof surface was lost to styling churn.
- [x] **T04: Refresh the companion web routes and shell to match the Bento system** `est:1h30m`
  - Why: S04 is an assembled milestone slice, so the web companion must feel like the same product rather than a skeletal sidecar.
  - Files: `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - Do: Add the warm-shell Bento app frame through the App Router root layout, then refresh the people overview, person detail, and circles routes with premium cards, sync/status panels, richer list/detail hierarchy, and consistent tokens shared from the new global CSS; keep all pages on the existing live/seed data seam and preserve semantic markup needed for contract tests.
  - Verify: `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx && npm run test:e2e -- live-continuity && npm run lint`
  - Done when: The web companion routes visibly align with the Bento system, still read from the established continuity seam, and all targeted web proof surfaces pass.
- [x] **T05: Run milestone-close assembled proof and document the truthful closeout boundary** `est:1h`
  - Why: The slice only closes honestly when the refreshed system is exercised end-to-end and the remaining verification caveat is stated plainly.
  - Files: `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`, `.gsd/PROJECT.md`, `.gsd/STATE.md`, `.gsd/DECISIONS.md`, `.gsd/milestones/M002/M002-ROADMAP.md`, `scripts/verify-s01-live-continuity.sh`, `web-companion/src/__tests__/people-live-continuity.integration.tsx`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Do: Run the assembled hosted continuity, mobile import/match/detail, and web continuity verification commands; perform focused human/UAT review of the refreshed mobile and web flows; record what is truly proven for R019/R021/R024 support and what still remains open under R020; update milestone-close artifacts without overstating selector-based UI proof.
  - Verify: `bash scripts/verify-s01-live-continuity.sh`, the full targeted mobile verification command from this slice, and the full targeted web verification/lint command from this slice all pass; visual review notes explicitly confirm Bento consistency and explicitly retain the unresolved relaunch/selector caveat.
  - Done when: The slice has truthful assembled proof, milestone artifacts reflect the real verification boundary, and no open caveat is hidden behind green visual work.

## Files Likely Touched

- `.gsd/milestones/M002/slices/S04/S04-PLAN.md`
- `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`
- `.gsd/PROJECT.md`
- `.gsd/STATE.md`
- `.gsd/DECISIONS.md`
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift`
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `web-companion/app/layout.tsx`
- `web-companion/app/globals.css`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
- `web-companion/src/__tests__/people-live-continuity.integration.tsx`
- `web-companion/package.json`
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
- `bash scripts/verify-m002-mobile-surfaces.sh`
- `bash scripts/verify-m002-assembled.sh`
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.test.js`
- `bash scripts/verify-s01-live-continuity.sh`

## Observability / Diagnostics

- Runtime signals: existing sync failure metadata, draft import/match diagnostics, and saved merge/source continuity remain authoritative; new proof scripts must emit per-phase executed-test counts and name the failing phase directly.
- Inspection surfaces: `draftReview*`, `sync*`, `peopleRecall*`, `personDetail*`, and web companion sync/detail render contracts remain the stable inspection surfaces for design and proof work.
- Failure visibility: proof scripts must fail on zero-executed UI runs, relaunch-recovery regressions, hosted continuity failures, or missing premium-state surfaces instead of treating partial success as green.
- Redaction constraints: no secrets in scripts or UI diagnostics; imported raw material stays inside already-approved draft/source reference surfaces only.

## Integration Closure

- Upstream surfaces consumed: `CaptureHomeView`, `DraftReviewView`, `ConfidenceFieldRow`, `ValidationStatusCard`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, `RelationshipMemoryStore`, `SyncStatusViewModel`, `renderPeopleSyncCompanion`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, and `scripts/verify-s01-live-continuity.sh`.
- New wiring introduced in this slice: shared Bento token/component seams for SwiftUI and web, milestone-close proof scripts that enforce truthful executed-test coverage, and final assembled verification across the touched mobile/web surfaces.
- What remains before the milestone is truly usable end-to-end: nothing outside slice completion; this is the milestone-close assembly slice.

## Tasks

- [x] **T01: Add failing assembled-proof coverage and truthful verification scripts** `est:1h`
  - Why: S04 is the milestone-close slice, so it needs an honest stopping condition before styling work starts; the existing selector caveat means raw `xcodebuild` output cannot be trusted unless a proof wrapper rejects `Executed 0 tests`.
  - Files: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `scripts/verify-m002-mobile-surfaces.sh`, `scripts/verify-m002-assembled.sh`
  - Do: Extend the mobile and web proof surfaces so they assert the refreshed premium hierarchy plus the existing trust/attention state, add milestone-close verification scripts that run truthful commands and parse executed-test counts, and ensure the new scripts fail hard on relaunch-recovery regressions, zero-executed test runs, or missing assembled-flow proof.
  - Verify: `bash scripts/verify-m002-mobile-surfaces.sh` and `bash scripts/verify-m002-assembled.sh` should exist and fail for the right reasons before implementation closes them.
  - Done when: The slice demo is encoded in real failing tests/scripts, and the proof wrappers explicitly reject false-green UI runs.
- [x] **T02: Introduce shared Bento styling primitives and refresh capture/review/sync mobile surfaces** `est:2h`
  - Why: The current mobile screens are mostly stock lists and one-off card styling; S04 needs a reusable visual seam or the refresh will become cosmetic churn.
  - Files: `AllMyCircles/Design/BentoTheme.swift`, `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift`, `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
  - Do: Add shared semantic tokens/helpers for surface, accent, warm-support, and status presentation; refresh capture home, review, and sync screens with premium hero/section/card/button treatments; keep existing accessibility identifiers and trust/failure copy intact while improving hierarchy and calm.
  - Verify: `bash scripts/verify-m002-mobile-surfaces.sh`
  - Done when: The touched capture/review/sync screens use shared Bento primitives, preserve diagnostics, and the mobile proof script passes those flows with executed tests.
- [x] **T03: Refresh people/detail and web companion surfaces on the same Bento system** `est:2h`
  - Why: M002 is not assembled if only capture screens look intentional; recall, saved detail, circles, and web continuity surfaces also need the same product language.
  - Files: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `web-companion/app/layout.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/globals.css`
  - Do: Apply the Bento hierarchy to recall filters, recent/result rows, saved-detail sections, and the web companion shell; preserve sync and merge/source visibility while giving the web people/circles views real product structure instead of bare lists.
  - Verify: `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.test.js` and `bash scripts/verify-m002-mobile-surfaces.sh`
  - Done when: Mobile people/detail and web companion surfaces share the same visual language, still expose the required continuity/diagnostic content, and the mobile/web proof surfaces remain green.
- [x] **T04: Retire the proof caveat and close the assembled M002 runtime path** `est:90m`
  - Why: The milestone only closes if the assembled product is truthfully provable; S04 has to either fix the relaunch/executed-test gap or replace it with a stronger honest proof contract.
  - Files: `scripts/verify-m002-mobile-surfaces.sh`, `scripts/verify-m002-assembled.sh`, `AllMyCirclesUITests/Support/UITestSupport.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - Do: Repair or truthfully route around the remaining UI-proof caveat, ensure the relaunch-recovery, recall, and sync surfaces execute under the milestone-close command, and assemble one end-to-end proof path that exercises live continuity, import review, conservative matching, and sync attention without relying on seed-only shortcuts.
  - Verify: `bash scripts/verify-m002-assembled.sh && bash scripts/verify-s01-live-continuity.sh`
  - Done when: The milestone-close proof runs real executed tests, captures both happy-path and attention-path coverage, and no longer depends on a false-green selector contract.

## Files Likely Touched

- `AllMyCircles/Design/BentoTheme.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift`
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `web-companion/app/layout.tsx`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/app/globals.css`
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
- `web-companion/src/__tests__/people-live-continuity.test.js`
- `scripts/verify-m002-mobile-surfaces.sh`
- `scripts/verify-m002-assembled.sh`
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
- `scripts/verify-s01-live-continuity.sh`
