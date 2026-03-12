# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. Based on the current codebase, the Bento refresh is already partially established as a shared design system on both surfaces: iOS has `BentoTheme`, `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`, while the web companion has `BentoShell`, `bento-primitives.tsx`, and a tokenized `app/globals.css`. The design tokens closely match `DESIGN_DIRECTION.md`, which means S04 should **finish and prove consistency**, not invent a second styling layer.

The main slice risk is not raw UI implementation anymore; it is **assembled proof quality**. S01-S03 already produced real continuity, import, matching, and saved-detail truth surfaces, but milestone-close proof is still exposed to two gaps: (1) mobile targeted UI execution can false-green with `Executed 0 tests`, and (2) the older capture relaunch proof remains fragile around `recoveredDraftRow`. S04 research therefore points to a two-track execution plan: **tighten the Bento system across the touched mobile and web flows**, then **prove milestone behavior using the most truthful already-running surfaces** rather than relying on brittle selector-only proof.

## Recommendation

Take a **finish-the-shared-system + assembled-proof** approach:

1. **Do not hand-roll new visual directions.** Reuse and extend the existing Bento tokens/components on both iOS and web.
2. **Concentrate S04 styling on the milestone-touched flows only:** capture launcher/import/review, people recall/results/detail, sync status, and web people/detail/circles continuity surfaces.
3. **Treat the existing persisted truth surfaces as the verification anchors:** `DraftReviewView` match/import/finalize cards, `PeopleOrganizationViewModel.PersonDetailSnapshot`, `SyncStatusViewModel`-projected diagnostics, and the web `getRecentPeople` / `getPersonDetail` / `getSyncPanel` seams.
4. **Close the milestone with truthful proof commands**, favoring `scripts/verify-s01-live-continuity.sh` plus broad/mobile UI runs that actually execute tests, and explicit web assertions or test runs over any targeted selector shape known to report 0 executed tests.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | They already encode the palette and hierarchy from `DESIGN_DIRECTION.md`; inventing new tokens would fragment the milestone refresh. |
| Reusable iOS card/section surfaces | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Existing views already depend on these primitives; extending them is cheaper and safer than screen-local ad hoc modifiers. |
| Web shell and page primitives | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | The web companion already has a coherent shell/card/pill language. S04 should widen usage and refine consistency, not replace it. |
| Capture/review trust presentation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust, match trust, diagnostics, and finalize readiness into inspectable sections; S04 should style and prove those sections, not re-derive the model. |
| Saved detail continuity projection | `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` + `PersonDetailView.swift` | The durable source of truth for merged history and source continuity already exists here; milestone proof should read from this projection instead of store internals. |
| Web companion data seams | `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` | These keep the visual refresh attached to the existing read-model/live continuity boundary and preserve S01’s real/seeded runtime split. |

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research target: ensure the touched M002 flows visibly share one calm, premium Bento system across iOS and web rather than a collection of isolated restyles.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must not break the live contact/source-capture continuity seam proven in S01.
  - Research target: keep the refresh attached to `scripts/verify-s01-live-continuity.sh` and the existing live/seed runtime seams.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must truthfully close the milestone despite the known targeted-selector / relaunch-test fragility.
  - Research target: identify which proof surfaces actually execute and which are still false-green.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 should preserve and better present those trust surfaces.
  - Research target: ensure styling does not collapse separate import-vs-match trust cues or hide diagnostics.

## Relevant Skills

Installed and directly relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI / iOS UI | `swiftui` | installed |
| Frontend / visual system work | `frontend-design` | installed |
| Playwright / browser verification tooling | `playwright-dev` | available in installed skills list |

Promising uninstalled skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available — install with `npx skills add microsoft/playwright-cli@playwright-cli` |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — canonical visual direction. The shipped Bento palette in code already matches the documented warm editorial light theme and graphite/emerald dark theme closely.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative iOS design tokens:
  - light/dark palette values align closely with `DESIGN_DIRECTION.md`
  - spacing/radius are standardized
  - semantic tones exist for status and confidence
  - implication: S04 should extend this token set, not bypass it with ad hoc colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — core iOS reusable surfaces:
  - `BentoCard` supports neutral and emphasized hero treatments
  - `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface` already implement the premium-card hierarchy
  - implication: if S04 needs new premium surfaces, add them beside these primitives.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher with hero card and import entrypoints. Good anchor for S04 capture-side premium consistency.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — strongest milestone iOS proof surface:
  - separate sections for identity, encounter context, import trust, match trust, diagnostics, and finalize readiness
  - stable accessibility identifiers for proof
  - implication: styling must preserve section boundaries and test identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — recall/recovery/recent/results screen already on Bento primitives, including `recoveredDraftRow` and recall filter/result identifiers.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved detail view for merged continuity, source continuity, and circle membership. This is the milestone’s strongest “assembled truth” mobile surface.
- `web-companion/app/globals.css` — authoritative web token/style layer:
  - matches Bento palette direction
  - includes shell, hero, card, pill, grid, and topbar primitives
  - uses editorial display typography (`Iowan Old Style`) with SF/body stack
  - implication: S04 should continue using CSS variables and shared class-based primitives.
- `web-companion/components/bento-shell.tsx` — reusable app frame and hero shell for desktop routes.
- `web-companion/components/bento-primitives.tsx` — reusable status, metric, list, pill, panel, timeline components. Primary web extension seam for S04.
- `web-companion/app/(app)/people/page.tsx` — overview route already styled around sync state, recent people, search, and companion surfaces.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route already presents merged profile, grouped timeline, and source continuity using Bento primitives.
- `web-companion/app/(app)/circles/page.tsx` — circles route already shares the Bento shell and sync panel language.
- `web-companion/lib/data/people.ts` — seed/live selection seam. Important because visual changes must not bypass it.
- `web-companion/lib/data/live-people.ts` — live continuity error surface (`sync.live.*` codes). S04 proof should keep these failures visible in UI and tests.

## Constraints

- **Do not create a second design system.** iOS and web already have Bento token layers; S04 should unify/refine them.
- **Do not weaken existing accessibility identifiers.** UI proof depends on stable IDs like `recoveredDraftRow`, `draftFinalizeButton`, `peopleRecallQueryField`, `syncStatusBadge`, and person-detail identifiers.
- **Do not collapse trust surfaces.** S03 explicitly separated import trust and match trust in `DraftReviewView`; that separation is part of validated R021 and should remain visually distinct.
- **Stay on the supported live continuity boundary.** S01 only proves hosted contact/source-capture continuity, not full live circles/events/encounters as independent write paths.
- **Web proof is node-runner based in this repo.** `web-companion/package.json` maps both `test` and `test:e2e` to `node scripts/run-tests.mjs`; do not plan around a nonexistent browser-only E2E harness.
- **Mobile UI proof still has a known selector discovery quirk.** Some `xcodebuild -only-testing` commands can return success with `Executed 0 tests`.
- **Recovery proof is still fragile.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains the known unresolved red path from S01 summary, even though the current file shows the intended `recoveredDraftRow` contract.

## Common Pitfalls

- **Using targeted `-only-testing` output as truth when it executed 0 tests** — always check executed test counts or prefer broader commands/known-good scripts.
- **Restyling by adding local view modifiers everywhere** — extend `BentoTheme` / `BentoCard` / web primitives instead, or the system will drift.
- **Making hero treatments too loud** — `DESIGN_DIRECTION.md` explicitly rejects flashy/neon/gradient-heavy AI styling. One hero surface per screen is the intended pattern.
- **Overusing pills and warm/accent color** — the direction warns against too many colored pills; keep circles prominent but supporting metadata quieter.
- **Breaking proof hooks while polishing copy/layout** — many milestone surfaces are verified through specific accessibility identifiers and labels.
- **Assuming web continuity proof is browser-driven** — the truthful proof surface is still node tests and the continuity script.
- **Flattening saved merge/source continuity into “pretty” summary copy** — S03 made merged source/encounter continuity inspectable; S04 must preserve that inspectability.

## Open Risks

- The biggest milestone-close risk is **proof credibility**, not UI coding difficulty: S04 could visually ship but still fail to retire the M001/M002 verification caveat if it leans on false-green selector commands.
- The unresolved relaunch/recovery path around unfinished scan drafts could still block “assembled proof” if S04 chooses it as a primary acceptance scenario without first confirming the real execution state.
- The web companion currently uses a coherent Bento shell for people/detail/circles, but there may still be unrefreshed routes or inconsistent primitives outside these touched pages.
- Because the iOS app already mixes design primitives with screen-local compositions, S04 could accidentally duplicate component logic unless new needs are promoted back into shared Bento primitives.
- Live continuity error visibility on web is structurally present through `sync.live.*` errors, but S04 should verify the refreshed UI still renders these in a user-legible way instead of hiding them behind styling abstraction.

## Implementation Constraints and Suggestions for S04 Execution

### 1. Mobile surface priorities
Prioritize these views for final Bento consistency and milestone proof:
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- sync status screen/view-model projection surface used by `AccountSyncStatusUITests`

Suggested execution pattern:
- add any missing shared Bento primitives first
- keep hero card + section card + field surface hierarchy consistent
- preserve stable IDs
- visually emphasize one premium card per screen, with the rest calmer.

### 2. Web surface priorities
Prioritize:
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/globals.css`

Suggested execution pattern:
- keep all route-level composition on the current data seams
- prefer adding one or two missing primitives over route-local class sprawl
- ensure responsive behavior keeps the calm hierarchy at narrow widths.

### 3. Proof strategy recommendations
Use the most truthful proof surfaces already established:
- **First-line integration proof:** `bash scripts/verify-s01-live-continuity.sh`
- **Mobile UI proof:** broad iOS UI runs or direct class-name commands that actually execute tests; avoid any selector shape previously known to false-green.
- **High-value mobile proof targets:**
  - `AdditionalIngestionSourcesUITests`
  - `ContextualRecallUITests`
  - `AccountSyncStatusUITests`
  - `CaptureReviewFlowUITests` only after confirming whether relaunch recovery is genuinely fixed or still red
- **Web proof:** existing node-runner tests plus local browser verification against the dev server if visual confirmation is needed.

### 4. What “assembled milestone proof” should demonstrate
A strong S04 closeout should combine:
- a real continuity regression pass on the hosted seam
- one import/review/match/save mobile path using the refreshed review surfaces
- one recall/detail mobile path showing saved merge/source continuity
- one sync-status attention-state mobile proof
- web overview/detail/circles proof that the same Bento system is visibly present and continuity/failure context remains legible.

## Sources

- Bento palette, restraint rules, and premium calm direction (source: `DESIGN_DIRECTION.md`)
- iOS Bento tokens and reusable card primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile review, recall, and detail truth surfaces with stable identifiers (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`)
- Current iOS UI proof entrypoints and fragility (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`)
- Web Bento shell/primitives and tokenized styling (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web companion route composition on existing data seams (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Web live continuity/runtime seam and structured error codes (source: `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`)
- Skill discovery results gathered via:
  - `npx skills find "SwiftUI"`
  - `npx skills find "Next.js"`
  - `npx skills find "Playwright"`
