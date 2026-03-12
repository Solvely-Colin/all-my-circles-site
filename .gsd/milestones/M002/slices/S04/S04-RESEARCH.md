# M002/S04 — Research

**Date:** 2026-03-11

## Summary

Slice S04 owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and supports **R019 — production-ready backend continuity**, **R020 — stable full-surface verification for capture/recall/sync**, and **R021 — higher-quality capture review, enrichment, and draft confidence handling**. Based on the shipped S01–S03 state, S04 should not invent new product behavior. Its job is to assemble the already-proven continuity, ingestion, matching, and detail flows into a coherent premium system across the specific touched mobile and web surfaces, while also producing milestone-close proof that is truthful about the still-fragile verification seams.

The good news is the codebase already has a substantial Bento foundation on both platforms. On iOS, `BentoTheme.swift`, `BentoCard.swift`, `CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, and `SyncStatusView.swift` already share palette, spacing, radii, and section/card primitives. On web, `globals.css`, `bento-shell.tsx`, `bento-primitives.tsx`, and the `/people`, `/people/[id]`, and `/circles` routes already use the same visual vocabulary. That means S04 is primarily a **coverage, consistency, and proof** slice: identify remaining touched surfaces that are still visually or structurally behind, tighten token/component reuse instead of screen-local styling, and verify the assembled mobile/web story with real seams.

The highest execution risk is not visual design invention; it is proof quality. S01 and S03 both explicitly document that targeted `xcodebuild -only-testing` commands can still false-green with `Executed 0 tests`, while `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains a real red regression tied to recovery discoverability after relaunch. Therefore S04 research strongly recommends that milestone-close proof treat `scripts/verify-s01-live-continuity.sh` as the most trustworthy integration spine, and that any mobile UI proof explicitly prefer commands that are known to execute tests for real, plus clear written accounting for any selectors that remain untrustworthy.

## Recommendation

Take an **assembly-first Bento completion approach**:

1. **Audit the touched M002 surfaces as one flow**, not as isolated screens:
   - mobile: `CaptureHomeView` → import/scan/quick add entrypoints → `DraftReviewView` → `PeopleHomeView` recovery/recall → `PersonDetailView` → `SyncStatusView`
   - web: `/people` → `/people/[id]` → `/circles`
2. **Use the existing Bento primitives and tokens as the only styling extension point**. If a surface needs refinement, add or adjust shared Bento primitives/tokens rather than layering one-off styling into individual screens.
3. **Preserve observability as a first-class part of the Bento refresh**. The premium direction here is not cosmetic simplification that hides diagnostics; it is calm hierarchy that still keeps import trust, match trust, merge continuity, and sync failure state visible.
4. **Build milestone proof around truthful runtime seams**:
   - keep `scripts/verify-s01-live-continuity.sh` as the continuity backbone for R019
   - run UI proof only through commands known to execute real tests
   - if selector/discovery remains flaky, document the exact replacement proof boundary instead of claiming the caveat is retired when it is not

In practice, S04 should behave like a finishing-and-proof slice, not a feature-expansion slice.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS Bento colors, spacing, radii, and tone semantics | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already implements the palette from `DESIGN_DIRECTION.md`; extending this keeps screens visually coherent and prevents ad hoc values. |
| Shared iOS card/section/field surfaces | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Gives one consistent shell for hero, section, and field surfaces across capture, people, and sync. |
| Shared web Bento shell and page frame | `web-companion/components/bento-shell.tsx` | Already defines the premium app frame, hero layout, and top navigation; do not duplicate hero composition route-by-route. |
| Shared web Bento UI primitives | `web-companion/components/bento-primitives.tsx` + `web-companion/app/globals.css` | Keeps pills, metric cards, status cards, list cards, panels, and timelines on the same token system. |
| Hosted continuity verification spine | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy cross-surface proof surface currently documented by earlier slices. |
| Deterministic mobile UI seeding | `AllMyCirclesUITests/Support/UITestSupport.swift` and `AllMyCircles/App/UITestSeeder.swift` | Reuse seeded scenarios rather than inventing manual setup flows for milestone verification. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual intent: restrained neutrals, evergreen accent, warm support color, calm hierarchy, one hero area per screen, and avoiding loud gradient-heavy AI aesthetics.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mirrors the design-direction palette in code and defines the semantic tone system (`neutral`, `active`, `success`, `warning`, `danger`) reused across screens.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — establishes reusable `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface` primitives; S04 should extend this layer instead of styling individual `VStack`s directly.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero and launcher cards for the M002 entrypoints; likely a primary surface for consistency pass and assembled flow screenshots/proof.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important trust surface in the milestone; already separates identity, encounter context, import trust, match trust, diagnostics, and finalize state. Any refresh must preserve that separation established in S03.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — current recovery and recall hub, including `recoveredDraftRow`, recall filters, recent people, and recall results. This is also the surface implicated in the remaining relaunch recovery proof gap.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory truth surface for merge history, source continuity, encounter timeline, and memberships. S04 should treat this as the mobile detail proof target.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and surfaces account mode, pending state, failure summary/code/phase, and retry action. This directly supports R019 and R010 while contributing to R024.
- `web-companion/components/bento-shell.tsx` — shared web shell with hero area and topbar.
- `web-companion/components/bento-primitives.tsx` — shared web metric/status/list/timeline components that should absorb any further route-level polish.
- `web-companion/app/globals.css` — shared web tokens; already aligned to the same palette as iOS. Use this for refinements rather than page-local CSS.
- `web-companion/app/(app)/people/page.tsx` — web companion overview that already reads from existing seams (`getRecentPeople`, `getSyncPanel`, `searchPeople`) while presenting Bento hierarchy.
- `web-companion/app/(app)/people/[id]/page.tsx` — web detail page that proves merged identity, encounter continuity, and source continuity stay visible via `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — companion circles route on the same Bento shell and data seam.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still contains the known relaunch regression; use this as the authoritative description of what proof is actually missing.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — current recall truth surface for recent people, recall search, filter chips, empty-state diagnostics, and detail navigation.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — current sync truth surface for local-only, healthy, and attention-needed seeded states.

## Constraints

- **S04 owns R024 but only supports R019/R020/R021**. It should not reopen backend architecture, import normalization, or matching logic unless visual assembly reveals a real gap in touched-flow usability.
- **Local-first remains non-negotiable.** The Bento refresh cannot make account-backed continuity look like a prerequisite for capture; this is anchored by earlier decisions and requirements.
- **Observability must remain visible.** S01, S02, and S03 all invested in durable diagnostics; a premium refresh cannot hide failure summaries, confidence, match attention state, provenance, or merge outcome under cleaner visuals.
- **The proven hosted boundary is still intentionally narrow.** S01 only claims real continuity on the supported contact/source-capture seam; S04 proof must not over-claim live hosted circles/events/encounters as independent write boundaries.
- **UI-test selector reliability is still compromised in targeted `xcodebuild -only-testing` usage.** S01 and S03 both document successful invocations that report `Executed 0 tests`; milestone-close proof must explicitly avoid relying on those alone.
- **The relaunch recovery bug is real.** `testFixtureScanReviewRecoversDraftStateAfterRelaunch` still fails because the People recovery surface does not reliably expose the unfinished scan draft after restart.
- **Web routes should stay on existing data/session seams.** Current pages intentionally keep using `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getCircles`, and `getPersonDetail`; S04 should not bypass them for easier styling.

## Common Pitfalls

- **Treating Bento as screen-local cosmetics** — Avoid adding one-off colors, gradients, spacing constants, or custom card shapes inside individual views/pages. Extend `BentoTheme`, `BentoCard`, `bento-primitives.tsx`, or `globals.css` instead.
- **Collapsing trust surfaces together** — S03 deliberately separated import trust from match trust in `DraftReviewView`. Do not merge these into one generic "status" section just to simplify the screen.
- **Hiding diagnostics to look premium** — The product promise depends on visible failure/attention state. Premium here means hierarchy and restraint, not suppression.
- **Using false-green targeted UI commands as milestone proof** — Earlier slices already proved these can report success with 0 tests. Use commands with observed execution, and state the truth if any selector quirk remains unresolved.
- **Over-claiming full live continuity** — The live continuity seam is real, but narrow. Phrase assembled proof around the supported contact/source-capture path.
- **Restyling web and mobile separately** — Both platforms already share the same palette and semantics. If they drift, S04 will miss the “assembled milestone proof” goal even if each surface looks good alone.

## Open Risks

- The unresolved People recovery / relaunch anchor issue could block any claim that R020 is fully retired at milestone close, even if the Bento refresh ships cleanly.
- The mobile app may already look Bento-consistent enough that S04 risks becoming subjective unless it defines a concrete touched-surface checklist and artifact/proof standard.
- Web and iOS currently share palette intent but not a formally shared token source; parallel refinements could drift in tone or hierarchy if not managed carefully.
- Broadening proof beyond the currently supported live continuity seam could accidentally create milestone-close claims that exceed what S01 actually validated.

## Active Requirement Targeting

### Owned by this slice
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Research focus: identify all touched M002 surfaces already on Bento primitives, remaining inconsistencies, and where component extraction beats per-screen polish.

### Supported by this slice
- **R019 — Production-ready backend continuity**
  - S04 should visually and operationally prove the live continuity path across the refreshed mobile/web surfaces without claiming new backend scope.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Research implication: milestone-close proof must explicitly distinguish real executed tests from selector/discovery false-greens, and account for the still-red relaunch recovery case.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and clarify the S03 review/detail truth surfaces rather than simplifying them away.

## Skill Discovery

Directly relevant core technologies for this slice are **SwiftUI** and **Next.js App Router / React server-rendered web UI**.

Installed / available from system prompt:
- **Installed:** `frontend-design` — broadly relevant for premium UI work and appropriate for Bento refresh execution.
- **Installed:** `vercel-react-best-practices` — relevant for the web companion’s React/Next.js code.
- **Installed:** `swiftui` — directly relevant for the iOS surfaces.
- **Installed:** `design-motion-principles` — potentially useful if S04 adds or audits motion, hover, or transitions, but secondary unless animation work is in scope.

Promising not-yet-installed skills found with `npx skills find`:
- **SwiftUI:** `avdlee/swiftui-agent-skill@swiftui-expert-skill` — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- **SwiftUI:** `twostraws/swiftui-agent-skill@swiftui-pro` — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- **Next.js:** `wshobson/agents@nextjs-app-router-patterns` — install with `npx skills add wshobson/agents@nextjs-app-router-patterns`
- **Next.js:** `sickn33/antigravity-awesome-skills@nextjs-best-practices` — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| UI / visual polish | `frontend-design` | installed |
| Next.js / React | `vercel-react-best-practices` | installed |
| Motion / interaction review | `design-motion-principles` | installed but likely secondary |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available |

## Documentation Notes

Using current SwiftUI docs confirms that:
- `accessibilityIdentifier(_:)` remains the right mechanism for deterministic UI test hooks.
- `navigationTitle(_:)` is the correct semantic title surface for these navigation-based screens.

This supports the current codebase pattern of explicit accessibility identifiers on key review, recovery, recall, detail, and sync elements. S04 should continue that pattern for any newly extracted shared components so proof hooks do not regress during visual consolidation.

## Suggested S04 Execution Checklist

1. Enumerate final touched mobile screens and confirm all are on shared Bento primitives/tokens.
2. Enumerate final touched web routes and confirm all are on `BentoShell` + shared web primitives.
3. Identify any remaining non-Bento or screen-local styling in touched M002 flows and lift it into shared primitives.
4. Verify that import trust, match trust, merge continuity, and sync attention states remain explicitly visible after any polish.
5. Define milestone-close proof around:
   - `scripts/verify-s01-live-continuity.sh`
   - real-executing mobile UI tests for capture/recall/sync where possible
   - explicit written truth about selector/discovery limitations and the relaunch recovery regression if still present
6. Capture artifact evidence across both platforms that demonstrates one coherent Bento system, not just individually restyled screens.

## Sources

- Bento visual direction, palette, and component guidance (source: `DESIGN_DIRECTION.md`)
- Existing shared iOS Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing shared web Bento shell, primitives, and tokens (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Touched mobile M002 surfaces for capture, review, people, detail, and sync (source: `CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`)
- Touched web M002 surfaces for people overview, detail, and circles (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful hosted continuity verification spine (source: `scripts/verify-s01-live-continuity.sh`)
- Current mobile UI verification seams and remaining red regression (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, plus S01/S03 slice summaries)
- SwiftUI accessibility and navigation-title API confirmation (source: Apple SwiftUI docs via Context7, library `/websites/developer_apple_swiftui`)
