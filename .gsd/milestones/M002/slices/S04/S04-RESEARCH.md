# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close visual and proof assembly work for **R024** and directly supports milestone-close evidence for **R019** and **R020**. Based on the current codebase, the Bento visual foundation is already substantially present across both SwiftUI and the web companion: shared iOS tokens/primitives exist in `AllMyCircles/Features/Shared/Bento/`, the touched iOS surfaces have been recomposed around those primitives, and the web companion now has a coherent Bento shell, route composition, and shared CSS/primitive layer. The main remaining research risk is therefore not “how to invent the design system,” but how to **truthfully close the milestone** without overstating proof where targeted iOS UI verification is still fragile.

The highest-value slice focus is to treat S04 as an **assembled-proof and truth-surface hardening slice**: preserve the Bento system already in place, repair or replace the remaining ambiguous-match/relaunch mobile proof caveats with truthful executable verification, and package the cross-surface evidence so M002 can claim one coherent product. The strongest existing proof surface is still `scripts/verify-s01-live-continuity.sh`; on the web side, the Bento refresh is already backed by real route files plus node-based continuity tests. On iOS, the key risk remains the seeded ambiguous-match/relaunch path and the broader `xcodebuild -only-testing` discovery quirk that can return false-green `Executed 0 tests` output.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research target: ensure the touched mobile and web surfaces use one coherent Bento system rather than ad hoc styling, and that proof can point to real product surfaces and reusable primitives.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports milestone-close proof, not primary implementation.
  - Research target: final assembled proof must continue using the real hosted continuity seam established in S01 rather than seeded-only stand-ins.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports truthful closeout proof.
  - Research target: identify where current targeted/full-surface UI proof is still unreliable and what replacement or repair path is acceptable for milestone-close evidence.

## Recommendation

Take a **truthful proof-first closeout approach**:

1. Keep the existing Bento foundation as the canonical design system on both iOS and web.
2. Do not re-style more surfaces unless needed to unify obvious gaps; the current work already covers the milestone-touched flows.
3. Spend S04 execution energy on the remaining proof defects:
   - ambiguous-match seeded mobile path
   - relaunch/recovery proof gap inherited from S01
   - false-green `-only-testing` selector/discovery behavior
4. Close the milestone with **explicit assembled evidence** across:
   - iOS touched flows using preserved identifiers and persisted truth surfaces
   - web Bento routes using the existing route/data seam
   - hosted continuity using `scripts/verify-s01-live-continuity.sh`
   - explicit written caveat only if a proof surface remains genuinely unrepaired and has been replaced by stronger truthful evidence

In short: **do not hand-roll a new visual direction and do not invent a new proof harness unless the current one is irreparably misleading.** Reuse the Bento primitives and existing continuity contracts, then concentrate on truthful milestone-close verification.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface visual language | `BentoTheme.swift`, `BentoCard.swift`, `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx` | These already encode the project’s approved Bento palette, spacing, hierarchy, and shell composition. |
| Mobile trust-surface composition | `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView` | These already preserve the persisted diagnostics, match trust, source trust, merge continuity, and sync attention seams that S02/S03 established. |
| Hosted continuity regression proof | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy integrated proof surface because it executes real mobile/web continuity checks and reports phases separately. |
| Web companion route composition | `renderPeoplePage`, `renderPersonDetailPage`, `renderCirclesPage` on top of `lib/data/people.ts` / `live-people.ts` | Keeps the Bento refresh on the same read-model and live continuity seam instead of creating a web-only data path. |
| Web verification | existing node tests in `web-companion/src/__tests__/` plus `npm run test:e2e -- live-continuity` | In this repo these are the truthful executable proof surfaces; browser-style assumptions are misleading here. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual brief: warm editorial paper in light mode, graphite in dark mode, deep evergreen accent, restrained support/warm colors, one hero moment per screen, and an explicit ban on generic neon-AI aesthetics.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical SwiftUI Bento token set. It directly mirrors the design-direction palette and provides status/confidence tones used by screen-level UI.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable SwiftUI visual primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`). This is the correct compositional layer for further iOS refinement.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already rebuilt into a Bento launcher with one hero card, grouped entry cards, and preserved accessibility identifiers for quick add/import/scan routes.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — key milestone touchpoint; already separates import trust, match trust, diagnostics, and finalize state into separate Bento sections while preserving stable identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento hero/recovery/recall/recent/result sections and preserves `recoveredDraftRow`, recall identifiers, and recent/result hooks.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects saved truth surfaces from `PersonDetailSnapshot` into Bento cards without flattening merge/source continuity.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already renders sync badge/account/pending/failure/retry through Bento composition while preserving identifiers used by proof surfaces.
- `web-companion/app/globals.css` — canonical web token layer. Important details: warm-paper canvas, display/body font pairing, restrained shadows, hero shell, metric/list/timeline/panel primitives, and responsive layout rules.
- `web-companion/components/bento-shell.tsx` — shared web topbar/app frame and hero-shell composition. This is the correct shell to extend, not individual pages.
- `web-companion/components/bento-primitives.tsx` — shared web primitives for section headers, status cards, metric cards, list cards, pills, panels, and timeline.
- `web-companion/app/(app)/people/page.tsx` — companion overview preserved on `getRecentPeople`, `getSyncPanel`, and `searchPeople`; uses `Promise.all`, which aligns with Vercel guidance to avoid unnecessary waterfalls.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail preserved on `getPersonDetail`; grouped timeline composition is page-local presentation, not a new data contract.
- `web-companion/app/(app)/circles/page.tsx` — circles overview preserved on `getCircles` + `getSyncPanel`.
- `web-companion/lib/data/people.ts` — source-of-truth seed/live seam for companion read-model data. Any additional S04 web work should stay here rather than duplicating data shaping inside routes.
- `web-companion/lib/data/live-people.ts` — authoritative live continuity adapter and structured error surface for hosted web reads.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — the strongest existing mobile UI test surface for S02/S03/S04 touched capture flows, but the ambiguous-match seeded path is still failing.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — authoritative unit-level proof for imported-source and ambiguous-match behavior. Current failing expectation shows where milestone proof is still incomplete.
- `AllMyCircles/App/UITestSeeder.swift` — seed entrypoint for deterministic UI scenarios. The ambiguous-match scenario currently seeds the store but may not navigate the app into a stable review surface anymore.
- `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md` — authoritative record that mobile Bento code landed but proof remained red, especially on the ambiguous-match seeded path.
- `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md` — authoritative record that the web Bento refresh is already functionally and visually proven on the existing route/data seam.

## Constraints

- **Local-first must remain intact.** S04 cannot make account/backend availability a prerequisite for useful capture; this rules out visual or proof changes that assume live backend presence for baseline mobile flows.
- **Use real touched surfaces, not screenshot-only polish.** R024 is satisfied only if the refreshed UI exists in shipped screens/components, not in separate mock artifacts.
- **Truth surfaces must stay preserved.** The S03 pattern is explicit: import trust, match trust, merge continuity, and sync attention are separate, persisted/status-driven surfaces and should not be collapsed into pretty summaries.
- **Hosted continuity proof must keep using the real seam.** For assembled proof supporting R019, S04 should continue to use `scripts/verify-s01-live-continuity.sh` and `live-people.ts` error codes rather than seeded-only smoke tests.
- **Targeted `xcodebuild -only-testing` is currently unreliable in this generated project.** Some invocations can report `Executed 0 tests`; this is a hard verification constraint, not merely cosmetic output.
- **The current ambiguous-match UI seed does not reliably land on the asserted review surface.** Any milestone-close mobile UI proof must either repair this seed/navigation path or replace it with a stronger truthful proof route.
- **Web local browser verification uses `server.mjs`, not a full Next runtime.** Browser/UAT proof is valid only because `server.mjs` was updated to mirror the same Bento shell and route render helpers; avoid treating it as a separate app.

## Common Pitfalls

- **Mistaking visual completion for milestone completion** — The Bento surfaces are largely in place already; the bigger risk is shipping S04 with unresolved proof caveats and then overstating closure. Treat verification as first-class work.
- **Adding page-local styling instead of extending shared primitives** — New styling work should go through `BentoTheme`, `BentoCard`, `globals.css`, `bento-shell.tsx`, or `bento-primitives.tsx`, otherwise the “one product” goal weakens.
- **Flattening trust cues into hero copy** — `DraftReviewView` and `PersonDetailView` intentionally keep source trust, match trust, diagnostics, and merge continuity distinct. Do not simplify these into generic premium copy or badge soup.
- **Relying on class-path `-only-testing` output without checking executed counts** — On this repo/Xcode setup, green output can be false reassurance. Prefer proof surfaces known to execute real tests.
- **Assuming the web proof surface is browser E2E** — The truthful executable companion proof in this repo is node-based route/data testing plus the light local server for browser/UAT.
- **Changing the seed data without changing the navigation contract** — `UITestSeeder` can create correct persisted state while the app still fails to arrive at the expected surface. Seed correctness alone does not prove UI reachability.

## Open Risks

- **R020 may remain only partially retired** if S04 does not either fix or truthfully replace the remaining mobile ambiguous-match/relaunch proof gaps.
- **The ambiguous-match issue may be split across two causes**: store/test expectation drift in `CaptureFlowAdditionalSourcesTests` and seeded navigation/root-state drift in `AdditionalIngestionSourcesUITests`.
- **The People recovery/relaunch anchor from S01 remains fragile** and can still block a clean milestone-close statement for “full-surface verification.”
- **Cross-surface design proof could still feel under-assembled** if milestone artifacts do not explicitly connect iOS Bento tokens/primitives, web Bento shell/primitives, and hosted continuity proof into one integrated acceptance narrative.

## Skill Discovery

Directly relevant technologies for this slice are SwiftUI, Next.js/App Router-style React composition, and Playwright/browser verification patterns.

### Installed / available skills from system prompt
- **`frontend-design`** — installed; directly relevant for premium Bento execution and avoiding generic styling.
- **`swiftui`** — installed; directly relevant for the iOS Bento surface and verification-sensitive SwiftUI work.
- **`vercel-react-best-practices`** — installed; directly relevant for route composition and React/Next.js performance/pattern quality in the web companion.
- **`design-motion-principles`** — installed; potentially useful if S04 execution expands into motion polish, but secondary to proof closeout.
- **`playwright-dev`** — installed; useful only if browser verification tooling itself needs adjustment.

### Skills discovered via `npx skills find`

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available (8K installs) |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available (2.8K installs) |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available (7.9K installs) |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available (2.9K installs) |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available (7.8K installs) |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available (5.9K installs) |

Suggested install commands for the user if needed later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Relevant Library / Framework Guidance

### SwiftUI / Bento mobile implementation
The repo already follows the right pattern for this slice: shared tokenized theme, shared card/section/field primitives, and screen composition that wraps existing model truth. The main implementation constraint is not SwiftUI capability but maintaining accessibility identifiers and persisted-state projections while reworking layout.

### React / Next-style companion composition
The companion route modules already use a good pattern for S04:
- route-level `render*Page` helpers use `Promise.all` for independent data fetches on overview routes
- route modules remain thin composition layers over the read-model seam
- shared primitives keep the Bento language consistent

This aligns with the installed `vercel-react-best-practices` guidance to avoid waterfalls and unnecessary page-local duplication.

## Primary Research Conclusions for Execution

1. **S04 does not need a new design system.** The Bento system is already implemented on both platforms and is close to satisfying R024 visually.
2. **The critical remaining work is truthful proof assembly.** The remaining milestone risk is verification integrity, not color/spacing choice.
3. **Repair the ambiguous-match proof path before adding polish.** Investigate:
   - whether `CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate` now needs an updated expectation after explicit user choice, versus a deeper store regression
   - whether `UITestSeeder.seedAmbiguousMatchReview` must do more than seed data so the app opens directly into a discoverable draft-review state
   - whether root-tab navigation or app launch state changed in a way that the existing seeded UI test no longer reflects
4. **Use stronger, explicit milestone-close evidence.** The best final S04 artifact should connect:
   - iOS Bento tokens/primitives and touched-screen composition
   - web Bento shell/routes/primitives
   - live continuity proof via `scripts/verify-s01-live-continuity.sh`
   - explicit note on what verification surfaces truly executed versus what remains known-fragile

## Sources

- Design direction, palette, typography, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- SwiftUI Bento token layer (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- Web Bento token/system CSS (source: `web-companion/app/globals.css`)
- Mobile touched-surface composition and preserved identifiers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`)
- Web companion route/shell/primitives composition (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/lib/data/people.ts`)
- Current S04 mobile proof gap (source: `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md`)
- Current S04 web proof state (source: `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md`)
- Ambiguous-match UI/unit proof surfaces and seed path (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`, `AllMyCircles/App/UITestSeeder.swift`)
- Installed React/Next guidance summary (source: `/Users/solvely/.agents/skills/vercel-react-best-practices/SKILL.md`)
- Skill discovery for SwiftUI / Next.js / Playwright (source queries: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Playwright"`)
