# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021**. The slice is not just a polish pass. It needs to prove that the already-shipped M002 continuity, ingestion, and conservative matching flows now read as one coherent Bento-guided product across the touched mobile and web surfaces, while also closing the milestone with truthful integrated proof. The research target is therefore twofold: identify the actual shared design system/runtime seams that already exist, and identify the remaining proof gaps that could undermine milestone-close claims if left implicit.

The good news is that a substantial Bento foundation already exists in both runtimes. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoConfidenceBadge` are already live and have been applied to `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `CirclesHomeView`. On web, `BentoAppFrame`, `BentoShell`, and `bento-primitives.tsx` already provide a corresponding shell and card/pill/panel system, and the people/circles/detail routes already consume them. That means S04 should focus on **tightening consistency, filling the remaining untouched M002 surfaces, and producing integrated proof**, not inventing a second design system.

The primary execution risk is not missing tokens or components — it is making a shallow visual pass while leaving milestone proof caveated. S01 and S03 both explicitly warn that targeted `xcodebuild -only-testing` can still succeed with `Executed 0 tests`, and S01 still records the capture relaunch regression as unresolved. S04 research therefore should treat the trustworthy proof boundary as: existing real executed suites (`AdditionalIngestionSourcesUITests`, node-based web continuity tests, and `scripts/verify-s01-live-continuity.sh`) plus any newly-added truthful proof that validates Bento-touched surfaces without leaning on false-green selector commands.

## Recommendation

Take S04 as a **design-system consolidation plus milestone-proof assembly** slice.

Recommended approach:
1. **Do not create a new visual language.** Reuse the existing Bento tokens and primitives on both iOS and web.
2. **Audit all M002-touched surfaces** against the intended Bento hierarchy: one premium hero, quiet neutral surfaces, evergreen primary accent, restrained support/warm tones, and clear separation between trust states.
3. **Close obvious consistency gaps at the component/token layer first** so Capture, Review, People, Sync, and web companion pages align without repeated ad hoc styling.
4. **Treat proof as a first-class deliverable.** S04 should assemble one milestone-close verification surface that explicitly combines live continuity proof with visual/UI-flow proof on the actual touched surfaces.
5. **Do not claim R020 is solved by selector-only commands.** If targeted class-path selectors still false-green, S04 should use broader truthful commands or replace those proof surfaces with commands that clearly execute real tests.

In practice, the best path is to extend the existing Bento primitives only where the currently touched flows need reusable structure — especially sync/status surfaces, hero/stat cards, and repeated detail/review blocks — then verify the assembled milestone through the already-trustworthy live continuity script plus real mobile/web UI tests that hit the Bento-refreshed flows.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS visual system for refreshed M002 screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` primitives | Already matches `DESIGN_DIRECTION.md`, supports light/dark tokens, and is already adopted by key screens. |
| Shared web shell and card primitives | `web-companion/components/bento-shell.tsx` + `web-companion/components/bento-primitives.tsx` | Keeps web routes on one design contract instead of restyling each page independently. |
| Truthful hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal integrated regression surface; already reports mobile/web/smoke phases separately. |
| Persisted trust and match state for review/detail UI | `ContactDraft`/`CaptureFlowViewModel`/`PeopleOrganizationViewModel` projections established by S03 | S04 should style and verify these persisted truth surfaces, not invent view-local state. |
| Web people/circles/detail read-model seams | `web-companion/lib/data/people.ts` + live adapter selection in S01 | S04 can refresh presentation without bypassing the seeded/live runtime seam. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm editorial light theme, graphite dark theme, deep evergreen accent, limited warm/support accents, and “one premium hero per screen.”
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — current mobile token source; directly mirrors the palette guidance from `DESIGN_DIRECTION.md`.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable mobile primitives for hero cards, sections, confidence badges, and field surfaces; this is the right extension point for any new shared Bento structure.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher with hero + launcher cards; likely baseline pattern for other touched mobile entry surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important M002 mobile review surface; already separates import trust, match trust, diagnostics, and finalize sections and should remain the structural source of truth.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento hero, recovery, recall, recent/results sections; likely needs consistency pass rather than structural rewrite.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders saved detail, encounter timeline, merge continuity, and source captures with Bento sections and identifiers; ideal proof surface for S03→S04 continuity.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — authoritative mobile sync copy/state contract; if Sync screen visual refresh is in scope, presentation should consume this view model directly.
- `web-companion/components/bento-shell.tsx` — shared web frame/topbar/hero shell; should remain the only outer layout seam for companion pages.
- `web-companion/components/bento-primitives.tsx` — existing web shared primitives; extend here instead of route-local card markup.
- `web-companion/app/(app)/people/page.tsx` — current overview route already expresses sync state, metrics, recent people, search results, and route links through Bento primitives.
- `web-companion/app/(app)/people/[id]/page.tsx` — person-detail route already proves merged profile, timeline, and source continuity through the read-model seam.
- `web-companion/app/(app)/circles/page.tsx` — circles route already shares the Bento shell and sync context, making it part of the assembled cross-surface proof set.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — currently the strongest truthful mobile UI proof for M002 ingestion + review + ambiguous matching.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the still-relevant relaunch regression and is the main reminder not to over-claim proof.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — real people/recall/detail navigation proof for the Bento-touched People surfaces.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — current sync-state UI contract; useful if S04 visually refreshes Sync but keeps the same state model.

## Constraints

- S04 directly owns **R024** and must visibly ship a Bento-guided premium refresh on the actual M002-touched mobile and web surfaces, not just in documentation or mockups.
- S04 supports **R019**, so it cannot refresh web/mobile continuity surfaces in a way that bypasses the hosted-vs-seeded runtime seams from S01.
- S04 supports **R020**, but targeted `xcodebuild -only-testing` remains fragile and can report success with `Executed 0 tests`; verification must avoid false-green commands.
- S04 supports **R021**, so the visual refresh must preserve the explicit separation between import trust, match trust, diagnostics, and finalize readiness already established in `DraftReviewView`.
- The product remains local-first; the refresh cannot make account-backed continuity feel like a prerequisite for capture.
- `DESIGN_DIRECTION.md` explicitly rejects neon-heavy/generic AI aesthetics; the existing Bento token set already encodes this and should stay canonical.
- Web pages must stay on the existing `protectAppRoute` / `getRecentPeople` / `getCircles` / `getPersonDetail` / `getSyncPanel` seams rather than creating presentation-only data paths.

## Common Pitfalls

- **Treating S04 as cosmetic restyling only** — avoid this by defining proof surfaces alongside the design pass and tying each refreshed surface to an existing milestone requirement or observability seam.
- **Forking the design system** — avoid route/screen-local colors, spacing, or card patterns when `BentoTheme` and web Bento primitives already exist.
- **Collapsing trust surfaces together for visual simplicity** — avoid merging import trust, match trust, and diagnostics into one generic card; S03 made this separation part of the product trust contract.
- **Over-claiming UI verification** — avoid using selector commands that return `Executed 0 tests` as milestone-close evidence.
- **Refreshing shell chrome while leaving the key product seams inconsistent** — prioritize the actual M002 flows: capture launcher, draft review, people recall/detail, sync/status, and web companion continuity routes.
- **Bypassing real state models for prettier mocks** — use `SyncStatusViewModel`, persisted draft match state, and companion read-model data directly.

## Open Risks

- The unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` failure may still block any attempt to claim fully retired M001/S01 UI caveats if S04 does not either fix it or truthfully replace it with stronger proof.
- The current Bento foundation may be visually consistent in broad strokes but still lack enough shared primitives for repeated patterns like hero stats, sync/status callouts, and detail row groupings; if not consolidated, S04 could devolve into repeated small tweaks.
- Web and iOS Bento systems are parallel, not formally token-shared. S04 must align them conceptually through deliberate mapping, since there is no automatic cross-platform token source.
- The web companion uses server-rendered seeded/live data seams rather than browser-E2E app flows; milestone proof should reflect that truth rather than inventing a browser narrative.
- If S04 touches Sync UI heavily, it needs to preserve the inspectable failure surfaces (`badgeText`, `lastFailureCode`, `lastFailurePhaseLabel`, `retryCount`, `lastAttemptedAt`) instead of making them visually secondary to the point of being hard to inspect.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed at `~/.gsd/agent/skills/swiftui/SKILL.md`) | available locally |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discovered; install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js App Router | `vercel-react-best-practices` (installed, relevant for React/Next performance and patterns) | available locally |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discovered; install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright / UI proof | `playwright-dev` (installed, more for Playwright development internals) | available locally but only partially relevant |
| Playwright / UI proof | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | discovered; install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Bento palette, tone, and restraint rules for S04 should follow the existing warm-editorial + evergreen direction rather than inventing a new style. (source: `DESIGN_DIRECTION.md`)
- Mobile already has a real Bento token and primitive layer, so S04 should consolidate on it instead of hand-rolling per-screen styling. (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- The most important M002 review surface already separates identity, encounter context, source trust, match trust, diagnostics, and finalize readiness; S04 should preserve that information architecture. (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`)
- Saved-person detail already exposes merge continuity and source continuity through structured snapshots, making it a strong S04 proof surface. (source: `AllMyCircles/Features/People/Views/PersonDetailView.swift`)
- Sync status semantics are already centralized in `SyncStatusViewModel`; presentation changes should consume, not replace, this contract. (source: `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`)
- Web already has a shared Bento shell/primitives and Bento-styled people/circles/detail routes; S04 should refine these shared components first. (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful M002 mobile UI proof currently comes from executed ingestion/review/match, recall, and sync UI tests, while one scan-relaunch test remains a known caveat. (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- The companion routes must stay on the existing read-model/live seam, not bypass it for presentation. (source: `web-companion/lib/data/people.ts`)
