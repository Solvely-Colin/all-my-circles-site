# S04 — Research

**Date:** 2026-03-11

## Summary

Slice S04 owns **R024** directly and supports **R019**, **R020**, and **R021**. In practice, that means the slice is not just a visual polish pass: it has to apply the Bento design direction across the real mobile and web surfaces touched in M002 **without breaking** the already-proven live continuity seam, imported-source review semantics, saved-detail truth surfaces, or diagnosable sync state. The strongest implementation approach is to build and reuse a small shared Bento primitive layer first, then recompose existing screens around those primitives while preserving the same view-model and data-adapter seams.

The codebase already points to the right pattern. On iOS, `BentoTheme.swift` and `BentoCard.swift` define the token system and composition primitives the touched SwiftUI screens should consume. On web, `app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` provide the matching shell/card/pill/panel layer. The safest path is to keep the existing authoritative logic where it already lives — `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and `web-companion/lib/data/people.ts` / `live-people.ts` — and only refresh the presentation composition around those seams.

The main delivery risk for S04 is **proof integrity**, not raw styling difficulty. S01 and S03 both documented that mobile targeted verification is still fragile: some `xcodebuild -only-testing` selectors can false-green with `Executed 0 tests`, and specific ambiguous-review / relaunch paths remain red. So S04 research should assume that R024 can be materially delivered while **R020 may remain partially open** unless milestone-close proof uses already-executing surfaces like `scripts/verify-s01-live-continuity.sh`, the existing imported-source/detail mobile suites, the node-based web continuity tests, and focused browser/UAT checks.

## Recommendation

Take a **shared-primitives-first, truth-surfaces-preserved** approach:

1. Build or extend Bento tokens/primitives first on both iOS and web.
2. Recompose the touched screens around those primitives instead of introducing new page-local styling systems.
3. Keep all existing accessibility identifiers, persisted diagnostics, and read-model/data seams intact.
4. Close the slice using the already-truthful proof surfaces, and document any still-red mobile regressions explicitly rather than laundering them behind a prettier UI.

Why this approach:
- It matches the design direction’s emphasis on restraint, hierarchy, and token discipline.
- It avoids ad hoc screen-by-screen restyling that would drift across platforms.
- It protects S02/S03 trust features like separate import trust vs match trust, merge outcome visibility, and sync/failure inspectability.
- It respects the known verification reality: S04 can validly prove Bento assembly and hosted continuity even if mobile full-surface proof is still not fully retired.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | They already mirror the warm-paper / graphite / evergreen / warm-support palette from `DESIGN_DIRECTION.md`. |
| Shared card/section/status composition | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` and `web-companion/components/bento-primitives.tsx` | They enforce calmer hierarchy and keep screen refreshes from degenerating into page-local styling hacks. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal executable proof for R019 that already reports mobile, web, and smoke phases separately. |
| Web continuity runtime seam | `web-companion/lib/data/people.ts` + `web-companion/lib/data/live-people.ts` | Preserves the seed/live environment seam from S01 instead of letting routes bypass the supported read-model contract. |
| Review/detail truth surfaces | `DraftReviewView.swift`, `PersonDetailView.swift`, `PeopleOrganizationViewModel`, `CaptureFlowViewModel` | These already project import trust, match trust, merge outcome, and saved source continuity; S04 should style them, not replace them. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual brief: warm editorial light theme, graphite dark theme, evergreen as the single strong accent, warm support tone, one premium hero per screen, minimal colored noise.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical SwiftUI Bento token layer. Mirrors the design doc palette almost one-to-one and defines spacing, radii, confidence tones, and semantic status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable SwiftUI `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`. This is the correct composition layer for refreshed mobile screens.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — good example of the intended mobile Bento pattern: a single hero/status card, followed by calmer launcher sections and reusable entry cards, while preserving existing navigation/accessibility hooks.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — critical trust surface. It already preserves separate sections for identity, encounter, import trust, match trust, diagnostics, and finalize. S04 must not collapse these into one blended “smart summary.”
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — important saved-memory projection surface. It already exposes merge continuity, source captures, encounter history, and memberships through stable identifiers inside Bento sections.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — demonstrates how sync attention state can be refreshed into Bento cards without hiding failure phase/code/summary or retry affordances.
- `web-companion/app/layout.tsx` — root web shell entrypoint. Global CSS is loaded here exactly once, and the app frame wraps all child routes.
- `web-companion/components/bento-shell.tsx` — shared web topbar/app frame/hero shell. This is the right place for route-level framing rather than duplicating header shells across pages.
- `web-companion/components/bento-primitives.tsx` — shared `BentoSectionHeader`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline`. Use these for route refreshes instead of new bespoke card components.
- `web-companion/app/(app)/people/page.tsx` — strong example of preserving the read-model seam while wrapping it in Bento hierarchy. Data still comes only from `getRecentPeople`, `getSyncPanel`, and `searchPeople`.
- `web-companion/lib/data/people.ts` — the authoritative server-side read-model seam. Supports seed and live runtime selection; routes should continue to consume this boundary instead of fetching directly.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — lightweight semantic contract proving the people companion still shows sync/account/failure/detail continuity after layout changes.
- `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md` — authoritative closeout boundary for this slice. Most useful research signal: S04 materially delivered Bento assembly and kept web/live continuity green, but mobile ambiguous-review proof remained red.

## Constraints

- **R024 is design work on real product surfaces, not screenshot polish.** The milestone context explicitly requires the Bento refresh to be present in touched user-facing surfaces and attached to reusable components/tokens.
- **Local-first boundaries must remain intact.** The milestone context says backend/account availability cannot become a prerequisite for useful capture. S04 must not tie presentation to hosted-only state.
- **Do not bypass proven data seams.** Web routes should stay on `web-companion/lib/data/people.ts` / `live-people.ts`; mobile screens should keep relying on existing view models and persisted draft/detail truth surfaces.
- **Preserve failure visibility.** Imported-source diagnostics, `matchAttentionState`, merge outcome summaries, sync failure codes, retry counts, and web structured continuity errors must remain visible after the refresh.
- **One hero/status moment per screen.** This comes directly from `DESIGN_DIRECTION.md` and the slice summaries: avoid flat card spam or multiple competing highlights.
- **Do not trust false-green targeted mobile selectors.** S01 and S03 both recorded that some `xcodebuild -only-testing` invocations can report success with `Executed 0 tests`.
- **Use truthful proof surfaces.** For S04, the most trustworthy ones are `scripts/verify-s01-live-continuity.sh`, the existing mobile imported-source/detail tests when they actually execute, the node-based web continuity tests, and browser assertions/UAT on the local companion.

## Common Pitfalls

- **Collapsing import trust and match trust into one review card** — Avoid this. `DraftReviewView.swift` deliberately keeps source/import confidence separate from duplicate-match confidence, and S03 made that separation a product trust requirement.
- **Re-deriving view-local state for styling convenience** — Avoid this. Use existing `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and web read-model outputs; styling layers should wrap authoritative projections, not replace them.
- **Adding page-local web styles outside the Bento shell/primitives** — Avoid this. `globals.css`, `bento-shell.tsx`, and `bento-primitives.tsx` already define the shared system; route hacks will quickly fragment the companion.
- **Letting the companion bypass `people.ts` for live data** — Avoid this. The environment seam from S01 is a milestone-level architectural decision and supports both deterministic testability and hosted continuity.
- **Treating a green `xcodebuild` line as proof without checking execution counts** — Avoid this. S01 and S03 explicitly call out the false-green selector/discovery quirk.
- **Using loud accent fills everywhere because the design is “premium”** — Avoid this. The design brief explicitly rejects flashy gradients, neon-green AI aesthetics, and too many colored pills.

## Open Risks

- **R020 may still block honest milestone-close proof.** The open ambiguous imported-draft finalize path and seeded ambiguous-review UI path can leave mobile regression proof partial even if the visual refresh is complete.
- **Mirror drift between iOS and web tokens.** If one platform extends the Bento palette or spacing rules ad hoc, cross-surface premium feel will fragment.
- **Local web browser/UAT can be misleading if the wrong server is running.** The S04 summary notes `EADDRINUSE` and reuse of an existing server. Browser checks should verify the active local server reflects the refreshed shell.
- **Design work could accidentally hide diagnostics.** The pressure to create calmer layouts can reduce the visibility of failure summaries, retry context, or merge/source continuity if sections are visually minimized too far.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `frontend-design` | installed |
| SwiftUI | `building-components` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discovered, not installed |
| Next.js App Router | `vercel-react-best-practices` | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discovered, not installed |
| Playwright / browser verification | `playwright-dev` | installed |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | discovered, not installed |

## Sources

- Slice owns **R024** and supports **R019**, **R020**, and **R021**; milestone close must keep R020 caveats explicit while proving Bento assembly and hosted continuity where truthful. (source: preloaded `M002-ROADMAP.md`, `M002-CONTEXT.md`, `REQUIREMENTS.md`)
- The design system should use warm editorial paper, graphite neutrals, evergreen primary accent, warm support tone, restrained hierarchy, and one premium hero per screen. (source: local file `DESIGN_DIRECTION.md`)
- SwiftUI already has a mirrored Bento token and primitive layer in `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift`; downstream screens should consume it instead of hand-rolling new surfaces. (source: local code inspection)
- `DraftReviewView.swift` is the critical trust-preservation surface: identity, encounter, capture source, possible matches, diagnostics, and finalize are already intentionally separated. (source: local code inspection)
- `PersonDetailView.swift` already exposes saved encounter/source/merge continuity through Bento sections and stable identifiers; this is the right saved-memory proof surface for S04. (source: local code inspection)
- Web routes should keep reading through `web-companion/lib/data/people.ts` and `live-people.ts`, which preserve seed/live continuity runtime selection and the supported read-model contract. (source: local code inspection)
- `web-companion/app/layout.tsx`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` provide the existing shared web shell and should remain the only layout primitive layer. (source: local code inspection)
- The web continuity contract is node-test-based, not browser-E2E-based, and already includes semantic guards for sync/account/detail continuity. (source: local code inspection of `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and S01/S04 summaries)
- S04 already established the truthful closeout boundary: hosted continuity and web proof stayed green after the Bento refresh, while mobile ambiguous-review proof remained red and must be documented honestly. (source: local file `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`)
- Skill discovery found strong external candidates if needed later: `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`, `npx skills add wshobson/agents@nextjs-app-router-patterns`, and `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`. (source: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Playwright"`)
