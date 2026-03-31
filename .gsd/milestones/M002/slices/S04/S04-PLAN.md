# S04: Bento refresh and assembled milestone proof

**Goal:** Apply a coherent Bento-guided visual system across the mobile and web surfaces touched in M002, while closing the milestone with one truthful assembled proof path for live continuity, imported-source review, conservative matching, and visible sync attention.
**Demo:** A user can move through refreshed capture, review, people, detail, sync, and web companion flows that feel materially more premium and calm than M001, then run one milestone proof command that exercises the assembled M002 system and fails honestly if relaunch recovery, executed-test coverage, live continuity, or attention-state surfaces regress.

## Must-Haves

- Shared Bento-aligned styling primitives exist for the M002-touched mobile and web surfaces instead of ad hoc per-screen tint overrides.
- Capture, review, sync, recall, and saved-detail flows preserve the trust and diagnostic surfaces from S01–S03 while presenting them through a calmer premium hierarchy.
- The web companion surfaces touched by M002 use the same product language and visibly reflect sync state, recent people, circles, and saved detail continuity rather than remaining bare scaffolding.
- Milestone-close proof covers one happy path and one attention/failure path across live continuity, additional ingestion, conservative matching, and sync diagnostics.
- The known targeted `xcodebuild -only-testing` false-green caveat is retired or truthfully replaced by a stronger executable proof contract that fails on `Executed 0 tests`.

## Proof Level

- This slice proves: final-assembly
- Real runtime required: yes
- Human/UAT required: yes

## Verification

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
- `scripts/verify-s01-live-continuity.sh`
