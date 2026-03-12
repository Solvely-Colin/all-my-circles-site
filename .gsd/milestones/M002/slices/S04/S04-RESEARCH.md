# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the assembled milestone proof and the Bento-guided premium refresh requirement, while also supporting the still-active continuity and verification hardening work inherited from S01. Based on the shipped code, the strongest implementation path is not a broad visual rewrite. Instead, S04 should finish the milestone by tightening the existing shared Bento system across the already-touched mobile and web flows, then proving those flows with the most truthful verification surfaces already established in S01–S03.

The codebase is already partway there. iOS has a real shared Bento token/component layer in `AllMyCircles/Features/Shared/Bento/`, and the key M002 mobile surfaces already consume it: capture home, draft review, people detail, people home, circles, and sync. The web companion also already has a parallel Bento shell and primitive layer in `web-companion/components/` plus tokenized CSS in `web-companion/app/globals.css`. The remaining S04 risk is therefore less about inventing design language and more about: (1) making the touched mobile and web surfaces feel intentionally assembled rather than merely “using Bento components,” and (2) producing milestone-close proof that is truthful about the still-fragile mobile UI selector/discovery surface.

## Slice-owned / supported Active requirements

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owning slice.
  - Research target: identify the exact mobile and web surfaces already touched by S01–S03, what Bento infrastructure exists today, and what gaps would make the refresh feel cosmetic instead of cohesive.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports this by assembling end-to-end milestone proof on the real hosted continuity seam already established in S01.
  - Research target: identify which continuity surfaces are actually proven versus only assumed, so S04 does not overclaim live coverage.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports this by retiring or truthfully replacing the remaining UI-proof caveat at milestone-close.
  - Research target: identify which tests are trustworthy, which are false-green, and what proof package can close the milestone honestly.

## Recommendation

Take an **assembly-and-proof** approach, not a net-new redesign.

1. **Use the existing shared Bento primitives as the required foundation** on both iOS and web.
   - On iOS, reuse `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoConfidenceBadge`.
   - On web, reuse `BentoAppFrame`, `BentoShell`, `BentoSectionHeader`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPanel`, `BentoPill`, and `BentoTimeline`.
2. **Constrain the refresh to the real M002 flows** already changed by S01–S03:
   - mobile: capture home, draft review, people/recovery/recall, person detail, sync
   - web: people overview, person detail, circles, top-level shell/status framing
3. **Close proof with truthful surfaces only**:
   - use `scripts/verify-s01-live-continuity.sh` as the highest-signal live continuity proof
   - use targeted UI tests that actually execute for the touched M002 flows
   - explicitly document that some `xcodebuild -only-testing` invocations can still return `Executed 0 tests`
   - either fix the relaunch recovery regression or replace that exact proof gap with a stronger truthful milestone proof narrative that does not pretend the selector issue is solved

The key implementation constraint is that S04 should improve hierarchy, composition, and consistency without bypassing the store/view-model/read-model seams established in S01–S03. Any design work that introduces view-local logic, duplicate status derivation, or test-hostile copy/identifier churn would reduce trust instead of improving it.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | These already encode the approved palette, spacing, radii, and semantic tone system for M002 surfaces. |
| Shared web Bento styling | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | These already implement the warm paper / deep evergreen / restrained companion shell and should remain the web source of truth. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the most truthful existing assembled proof because it reports mobile, web, and smoke phases separately and actually executes real tests. |
| Match / merge truth surfaces | `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState`, and `PeopleOrganizationViewModel.PersonDetailSnapshot` projections | S03 deliberately moved matching truth into persistence and projected saved-detail snapshots. S04 should style and verify those, not recreate logic in views. |
| Sync diagnostics surfaces | `SyncStatusViewModel` + `SyncStatusView` and web `getSyncPanel` rendering | Failure visibility is already a validated contract; S04 should refine presentation, not invent a second diagnostics model. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm editorial light theme, graphite dark theme, restrained evergreen accent, one premium hero area per screen, and explicit guidance to avoid neon/AI-startup visuals.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento palette/tokens. Notable constraint: status tone colors are semantically mapped and should remain the only source for success/warning/danger styling.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS primitives for cards, sections, confidence badges, and field surfaces. This is the right place for any reusable elevation, border, or section refinements.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already refreshed with Bento hero + launcher cards. Likely S04 opportunity is stronger composition and premium hierarchy, not structural rework.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most important M002 mobile proof surface. It already separates import trust, match trust, diagnostics, and finalize readiness. S04 should preserve those separations and identifiers while improving visual hierarchy.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — reusable validation/trust surface. Good target for premium styling improvements that benefit multiple review states without changing behavior.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — shared editable field row with confidence badges. Changes here will ripple across identity and encounter sections.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — includes the recovery row (`recoveredDraftRow`) and recall surfaces. This is an important S04 assembly surface because it connects M001 recovery, S01 relaunch proof, and S03 recall/detail continuity.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merge outcome, encounter continuity, and source continuity. This is a prime S04 target for making the “assembled milestone proof” visible in-product.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync health/attention/retry surface with stable identifiers. Keep identifiers stable if styling changes.
- `AllMyCircles/App/RootView.swift` — still includes a plain bootstrap wrapper above `CaptureHomeView`. This is a likely visual debt area because the app shell itself is less premium than the child Bento screens.
- `web-companion/components/bento-shell.tsx` — shared web companion frame, topbar, halo, and hero shell. This is the right place for consistent cross-route framing improvements.
- `web-companion/components/bento-primitives.tsx` — shared companion primitives used by people and circles pages.
- `web-companion/app/globals.css` — canonical web tokens and component classes. It already mirrors the design-direction palette closely; S04 should evolve here rather than adding route-local styles.
- `web-companion/app/(app)/people/page.tsx` — assembled web overview surface showing recent people, search hits, and sync state on the existing read-model seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — assembled web person-detail surface for merged profile, encounter continuity, source continuity, and circles.
- `web-companion/app/(app)/circles/page.tsx` — already on the Bento shell; can help prove shared companion design coherence for M002 web surfaces.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest current UI proof for S02/S03 touched flows because it clearly exercises real identifiers and real execution.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — useful targeted sync proof surface with stable identifiers and seeded states.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still contains the unresolved relaunch recovery test and is the main remaining truthful-red UI proof surface from S01.

## Constraints

- **S04 must stay tied to touched M002 surfaces.** The roadmap and context explicitly reject screenshot-only or cosmetic Bento work; the refresh must land on real product flows updated by S01–S03.
- **Do not bypass shared truth boundaries.** Matching authority remains store-owned (`RelationshipMemoryStore`), and web/mobile continuity must continue using existing data/read-model seams.
- **Local-first remains non-negotiable.** Any visual assembly around sync/account state cannot make backend connectivity feel like a prerequisite for useful capture.
- **Failure visibility must remain inspectable.** R010 is already validated; premium styling cannot hide sync failures, import diagnostics, or ambiguous match requirements.
- **Stable accessibility identifiers matter.** Mobile UI tests rely heavily on identifiers like `draftFinalizeButton`, `draftMatchKeepSeparateAction`, `syncStatusBadge`, and `recoveredDraftRow`. Styling work must preserve or intentionally extend them.
- **The broad targeted-selector issue is still real.** Some `xcodebuild -only-testing` invocations may report success with `Executed 0 tests`; S04 proof cannot treat those as sufficient evidence.
- **The live backend proof boundary is intentionally narrow.** S01 proved contact/source-capture continuity, not full independent hosted write/read coverage for circles, events, and encounters.
- **Web companion should remain App Router + server-rendered seam driven.** Pages already rely on shared helpers like `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles`. Avoid route-local data drift.

## Common Pitfalls

- **Treating “already uses Bento components” as the same thing as a premium assembled experience** — The current code has primitives in place, but `RootView` still wraps them in a plainer shell and some screens may feel component-consistent without feeling milestone-cohesive. Focus on shell, spacing rhythm, hero hierarchy, and continuity between screens.
- **Collapsing trust surfaces for aesthetic simplicity** — `DraftReviewView` intentionally separates import trust from match trust. Do not merge these cards or reduce their semantics just to make the screen look cleaner.
- **Breaking UI tests while polishing copy or labels** — Mobile verification depends on stable identifiers and sometimes exact visible strings. Any Bento refresh should preserve identifiers and verify text-dependent tests deliberately.
- **Overclaiming live continuity** — The supported S01 live seam is real but narrow. S04 proof should say “assembled milestone proof across the supported hosted continuity boundary,” not imply all entities are fully live-end-to-end if they are not.
- **Using false-green `xcodebuild` results as milestone proof** — The S01/S03 summaries explicitly warn that some targeted commands still report `Executed 0 tests`. Prefer executed tests plus the continuity script.
- **Adding route-local web styles** — `globals.css` plus shared Bento web components already provide a system. Per-page one-off styling risks design drift and weakens the premium feel.

## Open Risks

- The unresolved `testFixtureScanReviewRecoversDraftStateAfterRelaunch` failure may block any claim that R020 is fully retired unless S04 fixes the People recovery / relaunch surface or truthfully replaces it with stronger integrated proof.
- The iOS app shell in `RootView` may undermine the perceived Bento refresh even if individual screens look polished, because the first capture tab still shows plain bootstrap text before the Bento content.
- Web and iOS Bento systems are parallel, not shared from one source. Token drift between `BentoTheme.swift` and `globals.css` is a real maintenance risk for future milestones.
- Copy refinements on draft review, sync, or people detail could accidentally reduce testability if exact visible strings or identifiers change without coordinated verification updates.

## Directly relevant technology / skill discovery

### Installed / already available in system prompt
- **SwiftUI** — installed skill available: `swiftui` (`/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md`)
- **Frontend/web UI design** — installed skill available: `frontend-design`
- **Component systems / design tokens** — installed skill available: `building-components`
- **Next.js / React performance guidance** — installed skill available: `vercel-react-best-practices`
- **Playwright / browser-tooling development** — installed skill available: `playwright-dev`

### Promising external skills discovered (not installed)

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | found via `npx skills find`; not installed |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | found via `npx skills find`; not installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | found via `npx skills find`; not installed |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | found via `npx skills find`; not installed |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | found via `npx skills find`; not installed |
| Playwright | `microsoft/playwright-cli@playwright-cli` | found via `npx skills find`; not installed |

Suggested install commands if the user wants them later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Suggested S04 execution focus

1. **Finish the mobile shell assembly**
   - Review whether `RootView.swift` should move from plain bootstrap framing to a Bento-aligned top-level presentation so the first screen impression matches the refreshed child views.
   - Preserve the useful diagnostic labels needed in test mode.

2. **Refine the highest-value mobile M002 proof surfaces**
   - `CaptureHomeView.swift`
   - `DraftReviewView.swift`
   - `PeopleHomeView.swift`
   - `PersonDetailView.swift`
   - `SyncStatusView.swift`
   Focus on consistent hero treatment, section rhythm, action hierarchy, and calm/quiet status presentation.

3. **Tighten the web shell and companion route consistency**
   - Keep improvements centralized in `bento-shell.tsx`, `bento-primitives.tsx`, and `globals.css` where possible.
   - Use the people overview/detail and circles pages as the assembled web proof surfaces rather than introducing new routes.

4. **Assemble milestone-close proof truthfully**
   - Re-run `scripts/verify-s01-live-continuity.sh`
   - Re-run the executing mobile UI suites for additional ingestion and sync states
   - Re-run any web tests already covering the Bento routes / continuity seams
   - Explicitly call out whether the relaunch recovery test is fixed or remains an honest caveat

## Sources

- M002 roadmap, context, decisions register, requirements, and S01–S03 slice summaries (preloaded in execution context)
- `DESIGN_DIRECTION.md` — visual direction and palette guidance for M002
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift`
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCircles/App/RootView.swift`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/globals.css`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
- `scripts/verify-s01-live-continuity.sh`
- Skill discovery output from:
  - `npx skills find "SwiftUI"`
  - `npx skills find "Next.js"`
  - `npx skills find "Playwright"`
