# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The codebase already contains a substantial Bento foundation on both iOS and web: shared SwiftUI tokens and primitives (`AllMyCircles/Features/Shared/Bento/`), shared web shell/primitives (`web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`), and touched mobile/web surfaces already composed onto that system. That means S04 is not a greenfield design exercise; it is primarily a **proof-and-hardening slice** that must verify the Bento refresh is coherent across the real M002 flows while preserving the truth surfaces established in S01–S03.

The main implementation risk is no longer “how do we design Bento?” but “how do we close the milestone truthfully without cosmetic regressions or fake-green verification?” The pre-existing research signals show a real remaining weakness: mobile proof reliability is still fragile, especially around targeted `xcodebuild -only-testing` discovery and the older relaunch/ambiguous-review UI path. S04 therefore needs to treat **stable verification contract selection** as first-class work alongside visual polish. The safest path is to style only around already-authoritative state projections and to make milestone proof lean on the strongest executed surfaces: `scripts/verify-s01-live-continuity.sh`, real passing capture/import/matching/detail tests, and explicit route-level web proof.

## Recommendation

Take a **proof-first assembly approach**:

1. Treat the existing Bento token/primitives layer as the foundation, not something to replace.
2. Keep styling changes constrained to the touched M002 flows already identified in T02/T03:
   - iOS: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, `SyncStatusView`
   - Web: `/people`, `/people/[id]`, `/circles`
3. Preserve S02/S03 truth surfaces exactly:
   - import trust remains separate from match trust
   - saved detail remains driven by `PersonDetailSnapshot`
   - sync attention remains driven by `SyncStatusViewModel` / web `syncPanel`
   - existing accessibility identifiers stay stable where tests depend on them
4. Close S04 with **truthful assembled proof**, explicitly distinguishing:
   - reliable executed proof surfaces
   - still-fragile targeted selector surfaces
   - any remaining caveat that cannot honestly be retired

If additional implementation is needed, it should focus on **consistency gaps and proof gaps**, not inventing new design directions or parallel view-model state.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | The palette already matches `DESIGN_DIRECTION.md`; replacing it would create drift late in the milestone. |
| iOS premium container styling | `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge` | These already encode the “one hero + calmer supporting sections” pattern required by S04. |
| Web shell/layout | `web-companion/components/bento-shell.tsx` and `bento-primitives.tsx` | These preserve route seams while standardizing hierarchy and surface treatment. |
| Saved person truth projection | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView` | S03 established this as the authoritative saved-memory inspection surface. |
| Draft match/import trust state | `ContactDraft` persisted fields + `CaptureFlowViewModel` + `DraftReviewView` | S03 intentionally moved matching authority and review state out of ad hoc UI logic. |
| Hosted continuity milestone proof | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy integrated proof surface because it executes real mobile/web continuity checks and reports by phase. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento palette and composition rules: warm editorial paper in light theme, graphite + muted emerald in dark theme, restrained color, one premium hero per screen.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — the iOS token layer already mirrors the documented palette almost exactly, including semantic support/warm/status colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI card/section/field primitives; this is the correct abstraction seam for further visual refinement.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already follows the S04 composition goal: one hero/status area plus grouped launch surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already separates identity, encounter, import trust, match trust, diagnostics, and finalize into Bento sections while keeping stable IDs.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — uses Bento layout while preserving recovery, recall, recent/results, and test identifiers like `recoveredDraftRow`, `peopleRecallQueryField`, and result row IDs.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — renders `PersonDetailSnapshot` as a Bento detail dashboard without bypassing authoritative saved state.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — card-based circle summaries still read from `circleSummaries` and preserve count identifiers.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Bento status dashboard over existing `SyncStatusViewModel` failure/retry surfaces; no parallel sync state is introduced.
- `web-companion/components/bento-shell.tsx` — shared frame/hero shell for web routes; keeps page framing consistent without changing data seams.
- `web-companion/components/bento-primitives.tsx` — common web card/list/pill/status primitives that should remain the only styling layer for touched routes.
- `web-companion/app/(app)/people/page.tsx` — preserves `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams while mapping them into Bento sections/cards.
- `web-companion/app/(app)/circles/page.tsx` — preserves `getCircles` and `getSyncPanel` seam usage; good example of styling around existing route data.
- `web-companion/app/(app)/people/[id]/page.tsx` — preserves `getPersonDetail` contract for merged identity, timeline, and source continuity.
- `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md` — critical forward intelligence: mobile Bento code was introduced, but targeted regression remained red for a pre-existing ambiguous-match/seeded UI entry path, not because of Bento rendering itself.

## Constraints

- **R024 is scoped to touched M002 surfaces only.** S04 should not balloon into a whole-app redesign; keep the refresh attached to the real milestone flows.
- **Do not replace authoritative runtime boundaries.** S04 must style around:
  - `CaptureFlowViewModel`
  - `RelationshipMemoryStore`
  - `PeopleOrganizationViewModel.PersonDetailSnapshot`
  - `SyncStatusViewModel`
  - web `getRecentPeople` / `getSyncPanel` / `searchPeople` / `getCircles` / `getPersonDetail`
- **Local-first remains non-negotiable.** Nothing in the refresh should require live backend availability to make the UI useful.
- **Import trust and match trust must remain separate.** This is a deliberate S03 UX contract, not a stylistic preference.
- **One hero/status moment per screen.** Both `DESIGN_DIRECTION.md` and the S04 task plans explicitly reject uniform card spam.
- **Preserve accessibility/test hooks.** Existing IDs in mobile views are part of the proof surface; visual work cannot casually rename or remove them.
- **Web routes are App Router server components.** Keep route code compatible with current server-rendered async data access patterns and avoid adding unnecessary client state.

## Common Pitfalls

- **Restyling by re-deriving state in the view** — avoid this by consuming existing projections (`PersonDetailSnapshot`, `syncPanel`, persisted draft match state) instead of inventing UI-only summaries.
- **Overusing accent colors and pills** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and loud color treatment. Keep emphasis mostly to one hero/status area and sparse semantic chips.
- **Mistaking green `xcodebuild` output for executed proof** — S01/S03 documented that some targeted commands can report success with `Executed 0 tests`. Use commands that are known to execute real tests, and record selector caveats truthfully.
- **Fixing tests by weakening identifiers or flows** — preserve stable IDs and truth surfaces; if a seeded UI path is broken, repair the path instead of deleting the coverage anchor.
- **Creating web-only or mobile-only design drift** — the tokens on both platforms already align; S04 should keep them in sync rather than adding one-off local colors/spacing.
- **Treating web proof as browser E2E by default** — S01 established that this repo’s truthful executable web proof is mostly node-based route/data tests, even when command names say `test:e2e`.

## Open Risks

- The biggest remaining milestone risk is **R020 support proof**, not pure UI polish: targeted mobile selectors remain fragile, and a pre-existing seeded ambiguous-match / relaunch path may still block fully caveat-free closeout.
- The current Bento work may already be mostly present in code, so S04 could fail by **under-proving** rather than under-building if the milestone closeout does not clearly connect real executed proof to the refreshed surfaces.
- Because S04 supports **R019** at milestone assembly time, any breakage in the hosted continuity script or web route contracts would undermine the integrated proof even if the UI looks finished.
- There is a risk of **cosmetic churn** if additional changes go beyond touched screens or diverge from the documented palette/hierarchy.

## Active Requirements This Slice Owns or Supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: `M002/S04`
  - Research implication: verify the refresh is present on the real touched mobile/web flows and uses a coherent shared token/component system rather than isolated restyling.

### Supports
- **R019 — Production-ready backend continuity**
  - Supporting slice: `M002/S04`
  - Research implication: assembled milestone proof must continue using the real hosted continuity path and should not regress or hide continuity diagnostics while refreshing UI.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Supporting slice: `M002/S04`
  - Research implication: S04 must be explicit about which verification surfaces truly execute versus which still suffer selector/discovery quirks.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Supporting slice: `M002/S04`
  - Research implication: premium refresh must preserve the richer review/trust structure added in S03, especially import-vs-match trust separation and visible diagnostics.

## Technology / Skill Discovery

Directly relevant technologies for this slice:
- SwiftUI
- Next.js App Router / React
- Playwright / browser-style verification concepts (relevant to web proof discipline, though the repo’s actual route proof is mostly node-based)

Installed or available skills:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed skill at `/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md`) | installed |
| Frontend design / UI refresh | `frontend-design` (installed skill at `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`) | installed |
| React / Next.js performance and App Router discipline | `vercel-react-best-practices` (installed skill at `/Users/solvely/.agents/skills/vercel-react-best-practices/SKILL.md`) | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available; install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available; install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available; install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available; install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available; install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available; install with `npx skills add microsoft/playwright-cli@playwright-cli` |

## Relevant Library / Framework Notes

### SwiftUI
- Existing code already centralizes tokens and primitives, which is the correct pattern for premium visual consistency.
- Preserve semantic content and accessibility surfaces while changing layout composition.
- The installed `swiftui` skill is directly relevant if more implementation work is needed on screen composition or App Store-grade polish.

### Next.js / React
- Current web routes are async server components and already use `Promise.all(...)` for independent data fetching on the main pages (`people`, `circles`), which aligns with Vercel guidance to avoid waterfalls.
- Keep new UI extraction server-compatible and avoid moving route-level fetches into unnecessary client components.
- The installed `vercel-react-best-practices` skill is directly relevant if route structure or component boundaries change.

## Best Verification Surfaces for S04

Use these as the highest-confidence proof inputs:

- `bash scripts/verify-s01-live-continuity.sh`
  - strongest integrated proof for supported live continuity
  - reports mobile / web / smoke phases separately
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - strongest executed mobile UI proof for the enriched capture/review flow
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
  - draft trust, blockers, and review-state regression surface
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`
  - saved source continuity / merge-vs-new persistence surface
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
  - authoritative saved-detail projection surface for person detail and related views
- web route/data tests under `web-companion/src/__tests__/...`
  - continue proving the actual read-model and continuity seams used by refreshed pages

Lower-confidence / fragile surfaces to treat carefully:

- targeted `xcodebuild -only-testing` selector forms that can report `Executed 0 tests`
- older seeded relaunch / ambiguous-review UI paths mentioned in S01 and S04 task intelligence

## Suggested Execution Focus for S04

1. **Audit completeness of the current Bento rollout**
   - confirm all touched screens/routes use shared Bento primitives
   - identify any remaining one-off styling or hierarchy drift
2. **Check proof integrity before adding more UI work**
   - distinguish between code-present refresh and actually proven refresh
3. **If mobile verification is red, investigate the seeded path, not the Bento layer first**
   - T03 intelligence indicates the issue is likely entry-path/test expectation drift rather than visual rendering
4. **Use milestone-close artifacts that connect the visual refresh to authoritative state**
   - screenshots or summaries are secondary; executed tests and stable identifiers remain primary proof

## Sources

- Bento design goals, palette, hierarchy, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Shared iOS Bento token system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- Shared web Bento primitives and shell (source: `web-companion/components/bento-primitives.tsx`, `web-companion/components/bento-shell.tsx`)
- S04 task expectations for shared tokens and touched-surface refresh (source: `.gsd/milestones/M002/slices/S04/tasks/T02-PLAN.md`, `.gsd/milestones/M002/slices/S04/tasks/T03-PLAN.md`)
- Current touched iOS Bento surfaces (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `PersonDetailView.swift`, `CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Current touched web Bento surfaces (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`)
- Remaining fragility and proof caveats (source: `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`, `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md`, `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md`)
