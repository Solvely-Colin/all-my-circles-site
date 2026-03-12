# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone assembly time. The codebase is already partway through the Bento refresh: iOS has a shared `BentoTheme` plus `BentoCard`/`BentoSection`/`BentoFieldSurface`, and the web companion already has matching Bento shell/primitives and shared CSS tokens. That means S04 should not invent a new design system. The highest-leverage path is to finish the refresh by tightening the touched M002 flows around those existing primitives, then prove the assembled milestone with truthful cross-surface evidence built on the already-established S01 continuity script and the stable identifiers added in S02/S03.

The main risk is not lack of styling infrastructure; it is **incomplete assembly proof** and **false confidence from fragile UI verification**. S01 and S03 both record that some targeted `xcodebuild -only-testing` invocations can report success with `Executed 0 tests`, and S01 still carries the unresolved relaunch regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`. S04 therefore needs a proof plan that distinguishes between: (1) truly executed integration evidence, (2) targeted UI evidence that is still selector-discovery fragile, and (3) human-visible Bento quality proof across mobile and web touched surfaces.

## Recommendation

Use the existing Bento token/component layer as the single visual contract for S04 and focus implementation on the milestone’s real touched flows:

1. **iOS touched flows**: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`.
2. **Web touched flows**: companion shell, `/people`, `/people/[id]`, and `/circles`.
3. **Assembly proof**: pair the already-authoritative `bash scripts/verify-s01-live-continuity.sh` with truthful targeted UI checks and visual/browser verification of the Bento surfaces.

S04 should be framed as a **finish-and-prove** slice, not a greenfield design exercise. The design direction file, current token values, and already-shipped Bento primitives strongly suggest the right work is consistency, hierarchy, motion restraint, and proof packaging—not palette churn or new component architecture.

## Owned / Supported Active Requirements

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owning slice: **M002/S04**
  - S04 must prove the refreshed mobile and web surfaces materially follow the Bento direction.

### Supported by this slice
- **R019 — Production-ready backend continuity**
  - S04 must include final integrated milestone proof against the real hosted continuity path from S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must retire or truthfully replace the remaining caveat around selector/discovery-based mobile UI proof.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and visibly reinforce the separate trust surfaces added in S03 rather than flattening them during the refresh.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento styling | `AllMyCircles/Features/Shared/Bento/*` and `web-companion/components/bento-*.tsx` + `web-companion/app/globals.css` | Tokens, card hierarchy, shell structure, and confidence/status patterns already exist and align with `DESIGN_DIRECTION.md`. |
| Live continuity milestone proof | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy executed integration proof surface recorded by S01/S03. |
| Match/review trust presentation | `DraftReviewView` match/source sections and persisted draft diagnostics from S03 | S03 already separated import trust from match trust with stable IDs and persisted state. |
| Saved-memory continuity projection | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView` + web `getPersonDetail` seam | These are the current authoritative read surfaces for source continuity and merge outcomes. |

## Existing Code and Patterns

### iOS Bento system
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative light/dark palette, spacing, radius, and semantic confidence/status tones; values mirror `DESIGN_DIRECTION.md` closely.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared card, section, confidence badge, and field-surface primitives; use these before adding one-off backgrounds or borders.

### iOS touched milestone surfaces
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — Bento launcher/hero already exists; likely needs hierarchy refinement and consistency tuning, not structural replacement.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — key M002 trust surface. Already separates **Identity**, **Encounter context**, **Capture source**, **Possible existing matches**, **Diagnostics**, and **Finalize**. S04 should preserve this separation while improving premium feel and scan flow continuity.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already includes recovery, recall, recent people, and recall results in Bento sections, with `recoveredDraftRow` as the relaunch anchor.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects merged history and source continuity via Bento sections; this is the primary mobile saved-memory proof surface for S03→S04 assembly.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — part of the touched verification surface for R020 and should visually align with the rest of the Bento system.

### Web Bento system
- `web-companion/components/bento-shell.tsx` — shared app frame, top bar, hero shell, and halo/background composition.
- `web-companion/components/bento-primitives.tsx` — shared section headers, status cards, metric cards, panels, pills, and timeline primitives; should remain the only route-level composition layer for S04 web work.
- `web-companion/app/globals.css` — canonical web Bento tokens and structure. Already includes warm paper/dark graphite palette, controlled shadows, rounded cards, and light interaction transitions.

### Web touched milestone surfaces
- `web-companion/app/(app)/people/page.tsx` — assembled overview page for recency, search, sync retry visibility, and route affordances.
- `web-companion/app/(app)/people/[id]/page.tsx` — saved detail continuity page for merged profile, timeline, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — supporting companion route sharing the Bento shell and sync context.
- `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` — existing live/seed runtime seam; S04 should not bypass it for styling work or proof.

### Verification surfaces to build on
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the unresolved relaunch test and a passing quick-add review/finalize path.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest current UI proof for imported-source review and ambiguous match behavior; it asserts stable identifiers already aligned with S03.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — mobile recall/result/detail proof surface.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — mobile sync attention-state proof surface.

## Constraints

- **Do not replace the Bento system**: S04 is constrained by D032 and the existing code. The slice should deepen and standardize the already-shipped Bento direction, not introduce a second token/component stack.
- **Local-first behavior must remain intact**: visual refresh cannot make hosted connectivity a prerequisite for first-use capture or saved-detail inspection.
- **Real proof must stay truthful about executable surfaces**: S01 established that some planned web “e2e” commands are actually node test surfaces, and some iOS targeted selectors can still produce 0-run false greens.
- **Trust-surface separation is a hard S03 contract**: source uncertainty and match uncertainty must remain visually distinct (`DraftReviewView` already encodes this).
- **Web work must stay on existing data seams**: `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and live/seed runtime selection should remain intact.

## Common Pitfalls

- **Treating S04 as cosmetic-only restyling** — Avoid changes that only repaint cards. The slice must prove assembled milestone behavior across capture, review, recall, sync, and continuity surfaces.
- **Flattening trust cues for the sake of visual simplicity** — `DraftReviewView` intentionally separates “Import trust” and “Match trust.” Merging them into one generic panel would regress S03’s validated trust model.
- **Using fragile targeted UI selectors as the only proof** — S01 and S03 document that some `xcodebuild -only-testing` invocations can return success with `Executed 0 tests`. Proof must call this out explicitly and rely on executed surfaces like the continuity script plus known-good UI test commands.
- **Bypassing existing web Bento primitives** — Adding route-local card/pill styles instead of extending `bento-primitives.tsx` and `globals.css` will fragment the visual system and make cross-route consistency harder.
- **Over-animating the Bento refresh** — `DESIGN_DIRECTION.md` emphasizes restraint. Web already uses minimal hover transitions; motion should remain subtle and purposeful.

## Open Risks

- **R020 may still not be fully retired** if S04 cannot either fix `testFixtureScanReviewRecoversDraftStateAfterRelaunch` or replace that caveat with stronger truthful milestone-close evidence.
- **Mobile proof may remain asymmetric with web proof** because web has clearer route-level structure and existing Bento primitives, while iOS still depends on simulator/UI-test behavior that has known fragility.
- **Cross-surface drift is still possible** because the token names align conceptually but the implementations are separate (`BentoTheme.swift` vs CSS variables). Manual divergence could creep in if S04 tweaks only one side.
- **Bento quality could plateau at “nice cards”** if the slice doesn’t also improve hierarchy, emphasis, and density on key screens like Draft Review and People overview.

## Slice-Specific Research Findings

### 1. The Bento direction is already implemented enough to finish, not invent
`DESIGN_DIRECTION.md` recommends warm editorial light theme + graphite dark theme + restrained evergreen accent + warm support color. Both platforms already use that palette almost verbatim:
- iOS: `BentoTheme.Palette.canvas/elevated/subtle/evergreen/support/warm/...`
- Web: `--bg-canvas/--bg-elevated/--accent-primary/--accent-support/--accent-warm/...`

Implication: S04 should prioritize **component consistency, hierarchy, spacing, and evidence**, not palette discovery.

### 2. Draft Review is the most important iOS assembly surface
`DraftReviewView.swift` now concentrates nearly all M002 value:
- imported-source provenance and diagnostics (S02)
- match confidence, ambiguous decision, and keep-separate (S03)
- workflow diagnostics and finalize readiness

If S04 materially improves only one iOS surface, it should be this one. It is the clearest place to prove R021 + R024 together.

### 3. People detail is the best “saved truth” surface for assembly proof
Both mobile `PersonDetailView.swift` and web `/people/[id]` already expose:
- merged identity
- encounter continuity/timeline
- source continuity
- circle presence

This makes person detail the strongest cross-surface milestone-close proof target after capture/review/save.

### 4. The relaunch regression is still real and central to milestone proof
`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch()` still expects:
- launch capture
- create scanned draft
- terminate app
- relaunch app
- find `recoveredDraftRow` in People
- re-enter Review Draft

The identifier exists in `PeopleHomeView.swift`, which means the failure likely lives in persisted recovery state surfacing, timing, or launch-state composition—not merely missing accessibility hooks. S04 should account for this as a real risk to R020 closure.

### 5. Web already has light motion polish, but almost no explicit reduced-motion treatment
`web-companion/app/globals.css` has subtle hover transitions and transforms, but research did not find explicit `prefers-reduced-motion` handling. If S04 touches motion or interaction polish, adding minimal reduced-motion support would improve production quality without expanding scope.

## Implementation Constraints to Watch During Execution

- Any new iOS shared visual primitive should live under `AllMyCircles/Features/Shared/Bento/` rather than inside individual feature views.
- Any new web shared presentational abstraction should extend `web-companion/components/bento-primitives.tsx` or `bento-shell.tsx`, with tokens in `app/globals.css`.
- Preserve current accessibility identifiers on iOS views unless you intentionally add new ones for stronger proof; existing UI tests already depend on them.
- Preserve `data-testid` hooks on the web people page for continuity/sync proof.
- Keep person detail and sync surfaces tied to existing view-model/data seams; styling must not short-circuit the read model.

## Suggested Proof Strategy for S04

1. **Executable integration truth**
   - Continue using `bash scripts/verify-s01-live-continuity.sh` as the primary live continuity signal.

2. **Targeted mobile UI truth**
   - Re-run the strongest already-executing mobile suites:
     - `AdditionalIngestionSourcesUITests`
     - `ContextualRecallUITests`
     - `AccountSyncStatusUITests`
   - Treat the relaunch test separately and truthfully document pass/fail.

3. **Visual Bento proof**
   - Use browser verification on local web routes after running the web app.
   - Capture screenshots / assertions for `/people`, `/people/[id]`, and `/circles`.
   - For iOS, rely on simulator/UI screenshots or deterministic view assertions only if the execution environment allows; otherwise record truthful code-level proof plus web visual proof.

4. **Milestone-close narrative**
   - Explicitly connect: import source → review trust → match decision → save → person detail continuity → live web read model continuity.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available (8K installs) |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available (2.7K installs) |
| Next.js / App Router | `vercel-react-best-practices` | installed |
| Next.js / App Router | `wshobson/agents@nextjs-app-router-patterns` | available (7.8K installs) |
| Next.js / App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available (2.9K installs) |
| Motion / interaction polish | `design-motion-principles` | installed |
| Playwright / browser verification | `playwright-dev` | installed |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available (7.8K installs) |

### Promising non-installed skills
- SwiftUI expert: `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- Next.js App Router patterns: `npx skills add wshobson/agents@nextjs-app-router-patterns`
- Playwright best practices: `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Sources

- Existing M002 S04 ownership and dependency context (source: preloaded milestone roadmap/context/requirements)
- Bento palette and premium-direction constraints (source: `DESIGN_DIRECTION.md`)
- iOS Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- iOS touched M002 surfaces and stable review/detail identifiers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web Bento shell/primitives and CSS tokens (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web touched routes for companion proof (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Known UI-proof fragility and relaunch regression (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, plus preloaded S01/S03 summaries)
