# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for the Bento refresh and truthful integrated proof. From the preloaded roadmap and requirements, this slice directly owns **R024** and materially supports **R019**, **R020**, and **R021**. The codebase is already partially refreshed: iOS capture, people, circles, sync, and web companion routes are using a shared Bento vocabulary instead of generic defaults. That means S04 should not start by inventing a design system from scratch. It should instead finish the refresh coherently across the touched flows, tighten cross-surface consistency, and produce milestone-close evidence that the assembled product works as one real system.

The main execution risk is not “missing Bento code.” The real risk is that the repo currently has **partial Bento implementation plus uneven proof quality**. iOS already has reusable `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` primitives, and web already has matching shell/primitives and global tokens. But the integrated proof story is still fragile because S01’s known relaunch UI regression remains red and some targeted `xcodebuild -only-testing` selectors can still false-green with `Executed 0 tests`. S04 therefore needs a two-part closeout strategy: (1) complete the premium refresh on the specific assembled flows the milestone touched, and (2) use **truthful proof surfaces** that explicitly distinguish real executed tests from selector-only success.

## Recommendation

Take an **assembly-first** approach rather than a broad redesign:

1. **Use the existing Bento primitives as the only styling substrate** on both iOS and web.
2. **Concentrate on the actual M002 flows**: capture launcher/imports/review, people recall/recovery/detail, sync status, and web people/circles/detail companion routes.
3. **Close visual inconsistency gaps instead of adding more one-off components**.
4. **Define milestone proof around the already trustworthy seams**:
   - `scripts/verify-s01-live-continuity.sh` for real executed continuity proof
   - iOS UI suites that are known to execute real tests
   - existing node-based web continuity tests rather than inventing browser-only proof
5. **Call out the remaining UI selector/relaunch caveat explicitly if not fixed in-slice**. S04 can still produce stronger assembled proof, but only if the write-up is honest about which verification surfaces are authoritative.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS Bento tokens and surface styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the design direction palette, tone model, spacing, radius, and shared card/field patterns; adding ad hoc colors or cards would fragment the refresh. |
| Web Bento shell and primitives | `web-companion/components/bento-shell.tsx` + `web-companion/components/bento-primitives.tsx` + `web-companion/app/globals.css` | Already provides the shared frame, hero, cards, pills, panels, timeline, and tokens needed for people/circles/detail routes. |
| Integrated continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the highest-signal executed integration proof in M002 and already reports mobile/web/smoke phases separately. |
| Seeded mobile proof scenarios | `AllMyCircles/App/UITestSeeder.swift` | Existing deterministic scenarios already cover recall, sync states, circles/history, and ambiguous review; reuse them for milestone-close proof instead of creating brittle one-off manual setups. |
| Web continuity verification | `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `web-companion/src/__tests__/people-live-continuity.test.js` | Repo truth is node-based route/data seam testing, not a missing browser E2E harness. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial light theme, graphite dark theme, restrained evergreen accent, limited warm support, premium restraint over flashy gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS token source matching the design doc palette almost exactly; this should remain the source of truth for colors/spacing/radii.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS primitive layer for emphasized hero cards, sections, confidence badges, and field surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already structured as Bento hero + launcher cards; likely an assembly anchor for the mobile refresh.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — strongest M002 mobile trust surface; already separates import trust, match trust, diagnostics, and finalize readiness. S04 should refine visual hierarchy here, not alter the underlying decision model.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — reusable save-readiness / failure visibility card; aligns directly with R010/R021 and should remain visually prominent.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — existing editable field pattern with confidence badge support; use this to keep review editing consistent.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already combines recovery, recall, recent people, and empty-state logic in a Bento shell. S04 should inspect whether hierarchy and density feel consistent with capture/sync.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merged history, encounter timeline, source captures, and memberships through Bento sections. This is the correct truth surface for assembled milestone proof because it exposes S03 merge/source outcomes clearly.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — already Bento-aligned but lighter than detail/review screens; check whether this screen needs hierarchy strengthening to avoid feeling flatter than adjacent flows.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already uses Bento cards and fields for healthy vs attention-needed states, directly supporting the milestone’s failure-visibility proof.
- `web-companion/app/globals.css` — canonical web token layer; palette, typography, card surfaces, pills, panels, shell, and timelines already encode the Bento direction.
- `web-companion/components/bento-shell.tsx` — shared app frame/topbar/hero shell for web routes; should remain the only outer chrome for touched companion pages.
- `web-companion/components/bento-primitives.tsx` — shared web card/pill/panel/timeline components; use instead of route-local bespoke markup where possible.
- `web-companion/app/(app)/people/page.tsx` — good example of route assembly: recent people, sync panel, search, companion surfaces, and continuity messaging all ride existing seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — strong detail route pattern using timeline grouping and source continuity panels without bypassing `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — already stylistically aligned with people routes; useful for cross-route consistency checks.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — authoritative evidence that quick-add review/save path is real, but also documents the still-failing relaunch recovery proof.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — strongest executed mobile proof for people/recall/detail continuity.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — strongest executed mobile proof for sync-state presentation and failure visibility.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — proves the seeded companion still renders recent people/circles/search/person detail/failure diagnostics coherently.
- `web-companion/src/__tests__/people-live-continuity.test.js` — proves the hosted runtime path and structured live errors on web are real.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research implication: focus on touched mobile and web surfaces only; proof must show an actual reusable visual system, not screenshot polish.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports milestone-close assembly proof by showing refreshed surfaces still read/write through the live continuity seams rather than reverting to fake-only assumptions.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports milestone-close proof and must be careful not to overclaim green status where selectors still return 0 executed tests.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 supports this by visually clarifying the existing trust surfaces rather than collapsing import trust, match trust, and validation into one generic card.

## Constraints

- The design refresh must stay attached to real product surfaces and reusable components; `DESIGN_DIRECTION.md` and M002 context explicitly reject screenshot-only polish.
- Local-first behavior remains non-negotiable. S04 can refresh sync and continuity surfaces, but cannot make account/backend availability a prerequisite for useful capture.
- `RelationshipMemoryStore` remains the truth boundary for matching/finalize outcomes; S04 should not move trust logic into view-local styling conditions.
- Web routes must stay on existing session/data seams (`protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `getPersonDetail`, `getCircles`) rather than bypassing them for easier rendering.
- The repo’s truthful web proof surface is node tests via `web-companion/scripts/run-tests.mjs`, not browser E2E. `package.json` intentionally maps both `test` and `test:e2e` there.
- Targeted Xcode selector commands are still fragile. S01 and S03 both recorded that `-only-testing` can false-green with `Executed 0 tests`; any S04 proof plan must specify which commands actually executed tests.
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains a known failing regression and directly affects milestone-close proof honesty.
- Existing UI identifiers are already embedded in the proof story (`draftFinalizeButton`, `recoveredDraftRow`, `peopleRecallQueryField`, `syncStatusBadge`, etc.); S04 styling should preserve them.

## Common Pitfalls

- **Treating S04 as a greenfield redesign** — avoid replacing the established Bento primitives; finish the system already in code so mobile and web remain aligned.
- **Over-styling the review flow** — import trust, match trust, validation blockers, and finalize readiness are intentionally separate from S03. Do not visually collapse them into a single generic “AI confidence” surface.
- **Using unsupported proof surfaces** — avoid relying on class-path targeted `xcodebuild` selectors that can report 0 executed tests.
- **Inventing browser-only web verification** — this repo’s web truth is route/data seam tests in node. Keep that contract unless the codebase actually adds a browser harness.
- **Breaking accessibility/test hooks during polish** — many milestone proofs depend on stable accessibility identifiers in the refreshed views.
- **Letting circles or sync screens lag behind capture/detail** — the premium feel will read as inconsistent if hero density, card emphasis, and typography hierarchy diverge too much across touched screens.
- **Duplicating tokens across Swift and CSS without discipline** — both platforms already implement the design palette; S04 should align and refine, not fork tone names or introduce conflicting accent logic.

## Open Risks

- The unresolved relaunch recovery UI regression may still prevent a fully clean milestone-close “all touched mobile proof is green” claim.
- The selector/discovery quirk could still make otherwise green targeted UI commands look more trustworthy than they are.
- The current Bento work is substantial but still somewhat screen-local; if S04 introduces one-off refinements instead of extending the shared primitives, the premium refresh may feel inconsistent.
- Web and iOS are directionally aligned, but typography and hierarchy are not guaranteed to be perfectly parallel yet; the shell/cards are shared conceptually, but route-by-route density may still drift.
- If S04 over-focuses on visuals and under-documents proof boundaries, the milestone could repeat M001’s “looks done but caveated proof” problem.

## Skill Discovery

Directly relevant technologies in this slice are **SwiftUI**, **Next.js App Router / React**, and **Playwright/test automation patterns**.

### Installed / available from system prompt
- **frontend-design** — installed at `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`
  - Directly relevant to finishing the premium Bento refresh.
- **swiftui** — installed at `/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md`
  - Directly relevant to polishing and verifying the iOS SwiftUI surfaces.
- **playwright-dev** — installed at `/Users/solvely/.agents/skills/playwright-dev/SKILL.md`
  - Only tangential here because the repo’s web proof is node-based rather than Playwright-driven, but still relevant if browser-proof work expands.
- **vercel-react-best-practices** — listed in available skills, but its local skill file was not present at the expected user path during research. Treat as available-in-system-context, not locally readable.

### Promising external skills found via `npx skills find`

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | found via `npx skills find`, not installed |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | found via `npx skills find`, not installed |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | found via `npx skills find`, not installed |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | found via `npx skills find`, not installed |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | found via `npx skills find`, not installed |
| Playwright | `microsoft/playwright-cli@playwright-cli` | found via `npx skills find`, not installed |

Install commands if the user wants them later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`
- `npx skills add microsoft/playwright-cli@playwright-cli`

## Relevant Library Notes

### Next.js App Router
Context7 docs for `/vercel/next.js` reaffirm that route-segment `layout.tsx` components are the intended way to share structure/styling across pages, and that server layouts can compose shared UI while keeping route rendering server-first. This fits the current companion approach: shared shell/primitives plus route-level data rendering. No evidence suggests S04 should switch away from the current shared shell pattern.

## Execution Implications for S04

- The iOS side is already much farther along than a typical “research-first” slice: shared palette, spacing, cards, sections, field surfaces, confidence badges, and multiple touched screens are in place. S04 work should likely be **consistency tuning and proof assembly**, not foundational token creation.
- The web side also already has a coherent shell and primitives. The likely remaining work is ensuring all touched routes fully use them and that copy/hierarchy reflect milestone proof surfaces rather than marketing filler.
- The strongest milestone-close mobile truth surfaces are:
  - `DraftReviewView`
  - `PeopleHomeView`
  - `PersonDetailView`
  - `SyncStatusView`
- The strongest milestone-close web truth surfaces are:
  - `/people`
  - `/people/[id]`
  - `/circles`
- The strongest milestone-close proof surfaces are:
  - `bash scripts/verify-s01-live-continuity.sh`
  - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - `web-companion/src/__tests__/people-live-continuity.test.js`
- If the relaunch regression remains unresolved, S04 should explicitly position milestone proof around the above executed surfaces and describe the remaining gap truthfully rather than claiming a fully retired R020 caveat.

## Sources

- Bento visual direction, palette, constraints, and premium-feel rules (source: `DESIGN_DIRECTION.md`)
- Shared iOS Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched-flow implementations for capture/review, recall/detail, circles, and sync (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web Bento shell, primitives, tokens, and touched routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Real mobile UI-proof surfaces and known relaunch gap (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Deterministic seed scenarios for milestone-close proof (source: `AllMyCircles/App/UITestSeeder.swift`)
- Truthful web proof contract and live continuity path (source: `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`, `web-companion/package.json`)
- Next.js App Router shared layout guidance (source: Context7 `/vercel/next.js`, query: `App Router server components route rendering shared layout styling composition patterns for pages and components`)
