# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the final assembly work for M002: proving the milestone as one coherent product and closing the remaining premium-UI gap. From the preloaded requirements, this slice **primarily owns R024** (Bento-guided premium UI refresh for touched M002 surfaces) and **supports R019** (production-ready backend continuity) and **R020** (stable full-surface verification for capture, recall, and sync). It also supports the already-validated R021 by ensuring the richer review and saved-detail trust surfaces from S03 are expressed clearly in the final UX rather than remaining structurally correct but only partially polished.

The strongest implementation path is **not** to invent a second design layer. The repo already contains a real Bento token/component system on iOS (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`) and a parallel Bento shell/primitives layer on web (`bento-shell.tsx`, `bento-primitives.tsx`, `globals.css`). S04 should therefore focus on: (1) finishing coverage across the actual touched flows, (2) tightening cross-surface consistency, and (3) producing milestone-close proof that clearly separates **truthful executed proof** from still-fragile selector-based surfaces.

The main execution risk is that S04 could look visually complete while still leaving milestone-close proof caveated. S01 and S03 both record that the most trustworthy integration proof is still `scripts/verify-s01-live-continuity.sh`, while some `xcodebuild -only-testing` invocations can succeed with `Executed 0 tests`. So S04 research recommends treating milestone proof as a **layered evidence bundle**: use the live continuity script as authoritative integration proof, then add explicitly chosen mobile UI runs whose identifiers map to the refreshed Bento surfaces, while honestly documenting the selector/discovery limitation unless it is actually retired.

## Recommendation

Take a **finish-and-assemble** approach:

1. **Use the existing Bento systems, do not replace them.**
   - On iOS, extend the current `BentoTheme` and shared card/section primitives instead of styling screens ad hoc.
   - On web, continue composing pages through `BentoShell`, `BentoPanel`, `BentoMetricCard`, `BentoStatusCard`, and the shared CSS tokens already aligned to `DESIGN_DIRECTION.md`.

2. **Limit the refresh to real milestone-touched surfaces.**
   Highest-priority S04 surfaces from current code and prior slices:
   - iOS capture launcher: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
   - iOS draft review / match trust / finalize: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
   - iOS people home / recall / recovery: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
   - iOS person detail / merge continuity / source continuity: `AllMyCircles/Features/People/Views/PersonDetailView.swift`
   - iOS sync status: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
   - web companion people + circles routes: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`

3. **Prove assembled milestone behavior using existing durable seams.**
   - Keep `bash scripts/verify-s01-live-continuity.sh` as the first-class integration proof for R019.
   - Add/refresh milestone-close UI verification around the actual Bento identifiers already present in capture/review/detail/sync/recall surfaces.
   - If targeted Xcode selectors still false-green, do not over-claim. Use broader truthful commands or direct class invocations and state which ones executed real tests.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento styling | `AllMyCircles/Features/Shared/Bento/*` and `web-companion/components/bento-*.tsx` + `web-companion/app/globals.css` | The token systems already mirror `DESIGN_DIRECTION.md`; replacing them would create duplicate visual systems late in the milestone. |
| Mobile proof for continuity | `scripts/verify-s01-live-continuity.sh` | S01 and S03 both identify this as the most trustworthy executed integration surface. |
| Review trust presentation | `DraftReviewView` separate “Import trust” and “Match trust” sections | S03 already established this separation as a deliberate UX/testability decision; S04 should amplify it visually, not collapse it. |
| Saved merge/source continuity projection | `PeopleOrganizationViewModel.PersonDetailSnapshot` rendered by `PersonDetailView` | S03 moved truth out of UI heuristics and into durable snapshot/view-model projections; S04 should consume those projections directly. |
| Web companion shell/layout | `BentoAppFrame`, `BentoShell`, `BentoSectionHeader`, `BentoMetricCard`, `BentoStatusCard`, `BentoListCard` | These already fit the App Router composition model and preserve the current route/data seam. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento tokens; palette values match `DESIGN_DIRECTION.md` almost exactly. Reuse this for any new tones/spacing before adding screen-local colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared card, section, confidence badge, and field-surface pattern. This is the right abstraction boundary for most S04 mobile refresh refinements.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled and includes real entrypoints for quick add, email signature, LinkedIn, phone contacts, and scan flows. S04 should treat it as the launcher baseline.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — central M002 trust surface. It already separates identity, encounter context, import trust, match trust, diagnostics, and finalize state with stable accessibility identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — recall/recovery/recent people assembly surface. Important for R020 because this is where the unresolved relaunch recovery anchor and recall UI proof meet the refreshed design.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-memory truth surface for merge continuity and imported-source continuity. This is the best place to demonstrate that S03’s enrichment and matching work now feels premium and inspectable.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-aligned and exposes failure metadata, retry state, and account mode. This is the mobile proof surface for preserving R010 while refreshing UI.
- `web-companion/app/(app)/people/page.tsx` — assembled people overview using existing `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams. Keep data loading and presentation separate.
- `web-companion/app/(app)/circles/page.tsx` — circles route already aligned to Bento shell and sync context. Useful pattern for other touched web surfaces.
- `web-companion/components/bento-shell.tsx` — shared App Router shell. Fits Next.js nested layout/page composition and should remain the structural wrapper for touched routes.
- `web-companion/components/bento-primitives.tsx` — reusable card/list/metric/pill/panel primitives. S04 should extend these before route-local markup duplication.
- `web-companion/app/globals.css` — global Bento CSS token source. The CSS variables closely mirror the iOS palette, which is a good cross-surface consistency anchor.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — currently the highest-signal executed mobile UI proof for M002 capture/review quality and ambiguous matching behavior.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the unresolved relaunch regression (`testFixtureScanReviewRecoversDraftStateAfterRelaunch`) that still matters for milestone-close proof.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — valid proof surface for recall behavior and detail navigation, with stable identifiers already in use.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — good proof surface for sync status, retry visibility, and failure metadata.

## Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the owning slice.
  - Research implication: success depends on proving the refresh is present on the real M002 flows, not just on shared tokens or design notes.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports by assembling milestone-close proof around the already-shipped live mobile/backend/web seam.
  - Constraint: do not expand the proven runtime boundary beyond the supported contact/source-capture continuity seam unless implementation truly extends it.

- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports by closing or truthfully replacing the remaining verification caveat at milestone level.
  - Constraint: S04 must distinguish real test execution from `Executed 0 tests` false-green runs.

- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 is the slice that should make those review states feel premium and coherent instead of merely functional.

## Constraints

- **Do not create a second design language.** `DESIGN_DIRECTION.md`, `BentoTheme.swift`, and web CSS tokens already define the palette and tone. S04 should refine and spread that system, not replace it.
- **The milestone must remain local-first.** Any assembled proof or UI polish cannot imply backend dependence for first useful capture.
- **The truthful live continuity boundary is still narrow.** S01 explicitly proved hosted continuity for contact/source-capture seams, not a broad set of independent entity sync guarantees.
- **Do not rely on broken Xcode class-path selectors as proof.** S01 and S03 both document that some `-only-testing` shapes return success with `Executed 0 tests`.
- **Trust cues must stay separated.** S03 explicitly decided to keep import/extraction trust and match/merge trust in separate review cards; S04 should not visually collapse them into a single generic “confidence” blob.
- **Failure visibility is a product requirement, not debug chrome.** Sync failure phase/code/summary and draft diagnostics should remain legible after design polish.

## Common Pitfalls

- **Cosmetic refresh without proof hardening** — Avoid closing S04 based only on screenshots or subjective premium feel. Pair UI refresh work with explicit milestone-close verification commands and artifacts.
- **Ad hoc per-screen styling** — Avoid introducing one-off colors, radii, shadows, or layouts in screen files. Extend Bento primitives/tokens instead.
- **Over-claiming UI verification** — A green `xcodebuild` line is not enough if it executed 0 tests. Check actual execution counts or prefer broader direct test invocations.
- **Breaking stable accessibility identifiers** — Current UI tests depend on identifiers like `draftFinalizeButton`, `draftMatchSectionTitle`, `personDetailMergeOutcome`, `syncStatusBadge`, etc. S04 styling must preserve or deliberately migrate these hooks.
- **Collapsing saved-memory detail back into summary-only UI** — S03 deliberately added `mergeOutcomeSummary` and `sourceCaptureSummaries`; simplifying these away would weaken trust and regress proof surfaces.
- **Diverging mobile and web design tokens** — The current iOS and web palettes already align closely. New token additions should be mirrored intentionally across both surfaces.

## Verification Implications for S04

### Most trustworthy proof surfaces already available
- `bash scripts/verify-s01-live-continuity.sh`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`

### Known weak/fragile proof surfaces
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`
- Xcode class-path `-only-testing:AllMyCirclesUITests/Capture/...` selector shape in this generated project configuration

### Practical S04 proof recommendation
Use a milestone-close verification stack like:
1. hosted continuity script
2. direct mobile UI suites for additional-ingestion, recall, and sync
3. explicit relaunch-recovery test run or truthful replacement if that proof surface remains red
4. web companion route verification on the real node-based test surface already used in S01

If the relaunch test is still unresolved, S04 must state whether R020 is retired, partially retired, or replaced by a stronger truthful proof boundary.

## Web Architecture Notes

The web companion is already following a good App Router-compatible pattern:
- route pages fetch data through seam-preserving functions (`getRecentPeople`, `getCircles`, `getSyncPanel`, `searchPeople`)
- UI composition sits in reusable shell/primitives components
- data/runtime selection stays in `lib/data/people.ts` and `lib/data/live-people.ts`

This matches current Next.js App Router guidance to keep structural layout in shared layout/page components and isolate interactive/runtime-specific logic rather than mixing everything into one page component. S04 should preserve this split. If more touched web routes are added, they should compose into the existing shell rather than introducing a parallel route-local layout pattern.

## Skill Discovery

Installed skills directly relevant to this slice:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend UI/design systems | `frontend-design` | installed |
| React / Next.js performance & patterns | `vercel-react-best-practices` | installed |
| Motion review | `design-motion-principles` | installed |
| Playwright / browser tooling | `playwright-dev` | installed |

Promising not-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available — install with `npx skills add microsoft/playwright-cli@playwright-cli` |

## Open Risks

- **R020 may still be only partially retired** if the relaunch recovery proof remains red and no stronger truthful replacement is established.
- **Design coverage may be uneven** because several touched iOS screens are Bento-styled already, but final consistency across recovery, recall, detail, and sync still depends on careful review of hierarchy, density, and emphasis.
- **Cross-surface token drift** could appear if iOS token changes are not mirrored in web CSS variables or vice versa.
- **Milestone proof could overstate backend scope** if S04 language implies full-entity hosted sync instead of the supported contact/source-capture continuity seam.
- **UI polish could damage testability** if accessibility identifiers or section boundaries are removed during visual refinement.

## Sources

- Bento palette, hierarchy, and restraint guidance came from `DESIGN_DIRECTION.md`.
- Current iOS token system and palette mapping came from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and shared Bento views.
- Touched M002 mobile surfaces and their stable identifiers came from `CaptureHomeView.swift`, `DraftReviewView.swift`, `PersonDetailView.swift`, `PeopleHomeView.swift`, and `SyncStatusView.swift`.
- Truthful milestone verification risks came from the preloaded S01/S02/S03 summaries plus direct reading of `CaptureReviewFlowUITests.swift`, `ContextualRecallUITests.swift`, `AccountSyncStatusUITests.swift`, `AdditionalIngestionSourcesUITests.swift`, and `scripts/verify-s01-live-continuity.sh`.
- Web companion design/runtime seams came from `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/lib/data/people.ts`, and `web-companion/lib/data/live-people.ts`.
- Next.js App Router composition guidance was checked via Context7 docs for `/vercel/next.js` using the query: `App Router page composition, server components, route segment structure, styling and accessibility guidance relevant to shared layout/design system pages`.
