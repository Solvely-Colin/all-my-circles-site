# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports closeout evidence for **R019**, **R020**, and **R021**. The codebase is already partway through the Bento refresh on both mobile and web: the shared token layer exists (`BentoTheme`, `BentoCard`, web `globals.css`, `bento-primitives.tsx`), and the key M002 mobile surfaces already use it (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`). That changes the slice from “invent the Bento system” to “finish, tighten, and prove the assembled M002 experience with truthful evidence.”

The main execution risk is not missing design primitives; it is **proof integrity**. S01 and S03 both record that targeted `xcodebuild -only-testing` can still return false-green `Executed 0 tests`, and S01 still carries one real red regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`. So S04 research should treat milestone-close proof as a combination of: (1) existing trustworthy executed integration proof from `scripts/verify-s01-live-continuity.sh`, (2) route/view-level design-system and cross-surface checks, and (3) truthful documentation of the remaining selector/relaunch caveat unless this slice explicitly fixes it.

## Recommendation

Take S04 as a **polish + assembled-proof slice**, not a greenfield redesign. Reuse the existing Bento primitives and focus implementation on three outcomes:

1. **Finish the visual system where M002 actually touched product surfaces**: mobile capture/review/recovery/people/detail/sync and web people/circles/detail. Tighten hierarchy, section rhythm, premium hero treatment, and consistency of pills/cards/field surfaces rather than adding one-off styles.
2. **Align proof to already-truthful seams**: use `scripts/verify-s01-live-continuity.sh` for live continuity, and use real UI verification surfaces plus explicit artifact checks for Bento token/component adoption. Do not rely on class-path `-only-testing` commands without checking executed-test counts.
3. **Decide explicitly whether S04 also retires the remaining relaunch regression**. If yes, the best candidate is the People recovery anchor used by `recoveredDraftRow`; if no, the slice closeout must state that R024 is validated while R020 is only supported, not fully retired.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already encodes the design direction palette, spacing, radii, and tones. Reusing it keeps mobile surfaces coherent. |
| Shared mobile card/section/field styling | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Prevents screen-by-screen styling drift and gives S04 a single place to refine premium surfaces. |
| Shared web Bento shell and primitives | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | The web companion already has a parallel Bento system. Extend it instead of introducing another component vocabulary. |
| Truthful live continuity proof | `scripts/verify-s01-live-continuity.sh` | S01 and S03 both identify this as the most trustworthy end-to-end verification command. |
| Persisted match/detail truth surfaces | `ContactDraft.matchCandidates` / `matchDecision` / `matchAttentionState` and `PeopleOrganizationViewModel.PersonDetailSnapshot.sourceCaptureSummaries` / `.mergeOutcomeSummary` | S03 established these as the durable inspection surfaces. S04 should style and verify them, not recreate logic in views. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual intent: warm paper light theme, graphite dark theme, deep evergreen accent, restrained warm support tone, premium and calm rather than flashy.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile palette exactly mirrors the design doc; also defines spacing/radius/tone abstractions already used throughout touched screens.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical mobile card, section, badge, and field-surface primitives; best place to improve global polish without screen churn.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — Bento-styled launcher already exists with hero card, resume-current-draft affordance, and grouped import/scan entry points; likely S04 refinement target for hierarchy and “assembled milestone” capture story.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important mobile proof surface for R021 + R024; already separates identity, encounter context, import trust, match trust, diagnostics, and finalize readiness into Bento sections.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento hero/recovery/recall/recent/results sections and contains the `recoveredDraftRow` surface tied to the unresolved relaunch proof.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory surface for merge continuity and source continuity; S03 explicitly recommends S04 use this truth surface instead of raw store state.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Bento-styled sync hero/details/failure/retry surface; directly supports milestone proof for R019/R010 and visual coherence for R024.
- `web-companion/app/(app)/people/page.tsx` — Bento web overview showing sync state, recent people, search results, and retry visibility; already aligned to M001/S04 data seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — Bento detail page for identity, encounter continuity timeline, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — Bento circles page proving shared shell/tokens across the companion workspace.
- `web-companion/lib/data/people.ts` — keep using the existing `getRecentPeople`, `getCircles`, `getSyncPanel`, `searchPeople`, and `getPersonDetail` seams; S04 should not bypass them for styling work.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — already covers imported-source review/match UI with stable identifiers; good regression surface if the Bento refresh changes layout but not semantics.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — recall/result/detail flow proof surface; currently expects `personDetailEncounterHistorySection`, so any UI refactor must preserve or restore stable identifiers used by tests.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — seeded sync-state proof surface; validates user-visible sync attention states.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still contains the known red relaunch test. If S04 attempts R020 retirement, this is the first mobile UI surface to fix.

## Constraints

- **S04 directly owns R024 only**. It supports R019, R020, and R021, but should not silently claim them unless execution proves the remaining live-proof and UI-proof caveats are actually retired.
- **Local-first must remain intact**. The design refresh cannot make backend availability a prerequisite for capture, review, or recovery flows.
- **Do not break established observability**. Failure summaries, diagnostics, match attention, source provenance, and merge outcome summaries are user trust surfaces, not decorative copy.
- **Use the existing read-model and sync seams on web**. `protectAppRoute`, `getSyncPanel`, `getRecentPeople`, `searchPeople`, `getPersonDetail`, and `getCircles` are the architectural boundary; styling should sit on top.
- **Do not trust targeted `-only-testing` output unless executed-test counts are verified**. S01 and S03 both document false-green selector behavior.
- **One real UI regression still exists**. `testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains the concrete blocker if S04 wants to fully strengthen milestone proof.
- **Keep circles as the main brand expression** per `DESIGN_DIRECTION.md`; avoid turning the refresh into generalized colored-pill noise.

## Common Pitfalls

- **Treating S04 as mostly cosmetic** — Avoid this by centering the refreshed screens on the actual M002 truth surfaces: import trust, match trust, source continuity, merge continuity, retry visibility, recovery, and live continuity state.
- **Adding screen-specific styling instead of refining primitives** — Prefer improving `BentoTheme`, `BentoCard`, or web `bento-primitives` / `globals.css`; otherwise the system will drift by milestone close.
- **Breaking UI tests by removing identifiers during visual cleanup** — Preserve existing accessibility identifiers (`draftFinalizeButton`, `recoveredDraftRow`, `syncStatusBadge`, recall rows, person detail anchors) or update tests in lockstep.
- **Using browser-style assumptions for web proof** — In this repo, truthful web proof is still node/test-render based, not a browser E2E harness. Keep verification aligned to actual executable surfaces.
- **Over-indexing on hero treatments** — The design doc says one premium hero area per screen. Too many emphasized cards will collapse hierarchy and make the app feel noisy.
- **Ignoring dark mode parity** — Both mobile and web token layers define light/dark values already. Any S04 token change should maintain the graphite + muted emerald dark-direction instead of accidentally biasing to light mode only.

## Open Risks

- The unresolved relaunch recovery regression may force S04 to choose between a design-only closeout and a broader proof-hardening closeout; this choice should be explicit early.
- Some UITests reference identifiers that are not obvious in the current view snippets (for example `personDetailEncounterHistorySection`), so refactors may reveal latent mismatch between visual hierarchy and test anchors.
- The mobile and web Bento systems are parallel, not shared; token drift between `BentoTheme.swift` and web `globals.css` is possible if S04 adjusts one without the other.
- The web companion pages are still seeded by default with optional live selection. S04 proof must distinguish “visual parity on seeded routes” from “hosted continuity exercised through the live seam.”

## Slice Requirement Targeting

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove that the touched mobile and web surfaces materially follow the Bento direction.
  - Research target: shared tokens, shared primitives, touched routes/views, and risk of visual inconsistency.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Support through assembled milestone proof, especially via `SyncStatusView`, web sync panels, and `scripts/verify-s01-live-continuity.sh`.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Support by choosing truthful proof surfaces and, optionally, repairing the remaining relaunch regression / selector caveat.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Support by preserving and elevating the review UI hierarchy already established in `DraftReviewView` and saved-detail views.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed / available in system prompt |
| Web UI design | `frontend-design` | installed / available in system prompt |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Tailwind CSS | `josiahsiegel/claude-plugin-marketplace@tailwindcss-advanced-layouts` | available via `npx skills add josiahsiegel/claude-plugin-marketplace@tailwindcss-advanced-layouts` |
| SwiftUI deeper external option | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
|
Note: No extra installation is necessary for S04 research because the repo already has directly relevant installed skills (`swiftui`, `frontend-design`). External Next.js/Tailwind skills are only worth considering if the user wants stronger web-layout guidance beyond the current component system.

## Suggested Execution Focus for S04

1. **Audit and tighten token parity**
   - Compare `BentoTheme.swift` and web `globals.css` token-by-token.
   - Keep color names and role semantics aligned for canvas/elevated/subtle/border/text/accent/support/warm/status roles.

2. **Refine shared primitives first**
   - Mobile: `BentoCard.swift` / `BentoTheme.swift`
   - Web: `bento-primitives.tsx` / `bento-shell.tsx` / `globals.css`
   - This gives broad visual uplift without fragmenting the system.

3. **Then polish the key assembled journey surfaces**
   - Mobile: `CaptureHomeView` → `DraftReviewView` → `PeopleHomeView` recovery/recall → `PersonDetailView` → `SyncStatusView`
   - Web: people overview → person detail → circles overview

4. **Keep verification truthful**
   - Use `bash scripts/verify-s01-live-continuity.sh` as the continuity backbone.
   - Use the existing UITest suites for capture/import/recall/sync, but inspect for actual execution counts.
   - If fixing the relaunch regression, validate `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` specifically.

5. **Prepare milestone proof as an assembled story**
   - Show that imported-source review, ambiguous match trust, saved merge/source continuity, sync attention state, and companion web read model all share the same Bento hierarchy and still reflect the real/live seams where supported.

## Sources

- Bento visual intent, palette, typography, and styling constraints (source: `DESIGN_DIRECTION.md`)
- Mobile Bento token and primitive implementation (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- M002 touched mobile surfaces already using Bento (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Truthful web Bento shell and companion routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Existing continuity/read-model architectural seams to preserve (source: `web-companion/lib/data/people.ts`, `web-companion/src/support/renderPeopleSyncCompanion.ts`)
- Trustworthy and fragile proof surfaces (source: `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`, `.gsd/milestones/M002/slices/S02/S02-SUMMARY.md`, `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
