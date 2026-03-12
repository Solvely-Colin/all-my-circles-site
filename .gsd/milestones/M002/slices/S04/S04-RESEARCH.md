# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The codebase is already partially prepared for this slice: both the iOS app and the web companion have an existing Bento token/component layer, and the core M002 flows that matter most to the milestone are already routed through those surfaces. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` are already powering `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, and `SyncStatusView`. On web, the companion already has `bento-shell.tsx`, `bento-primitives.tsx`, and `app/globals.css`, with People, Person Detail, and Circles pages rendered through the same warm editorial Bento shell.

That means S04 is not starting from zero design infrastructure. The real work is to **tighten the design system into a coherent milestone-wide proof surface**, not to invent a new style layer. The research signal is that S04 should focus on three outcomes together: (1) close the visual consistency gaps across already-touched mobile and web routes, (2) assemble a truthful end-to-end milestone proof that explicitly uses the S01 live continuity seam and the S02/S03 review/detail truth surfaces, and (3) truthfully document the remaining UI-verification weakness around `xcodebuild -only-testing` false-green / 0-executed behavior instead of overclaiming “fully stable” proof.

## Recommendation

Use S04 to **consolidate and polish the existing Bento layer rather than restyling screens ad hoc**. The strongest approach is:

1. **Promote the current Bento primitives into the milestone’s authoritative design system** for touched surfaces.
2. **Finish the premium refresh on the already-implemented flows** instead of expanding scope to untouched product areas.
3. **Assemble milestone proof around truthful, already-proven executable seams**:
   - `scripts/verify-s01-live-continuity.sh` for live backend continuity
   - targeted iOS UI suites that actually execute for import/review/match flows
   - web node-rendered contract/integration tests for companion surfaces
   - artifact-level proof that the refreshed screens are using shared Bento tokens/components rather than one-off styling
4. **Explicitly call out the remaining selector/discovery caveat** if it is still present at closeout. S04 can still retire or truthfully replace the M001 proof caveat, but only if the replacement proof is documented as stronger and more reliable than the broken targeted selector path.

The key implementation constraint is that R024 is not satisfied by “Bento exists somewhere.” It must be visible across the actual M002 user journey: capture launcher → imported/scan review → ambiguous match trust review → saved person detail / recall → sync / web companion continuity surfaces.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS Bento visual system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift` | Already matches `DESIGN_DIRECTION.md` palette and component rules; reusing it avoids style drift across M002 screens. |
| Shared web Bento shell/primitives | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | Already implements the same warm paper + emerald + ochre direction for companion routes; use it instead of page-local CSS. |
| Truthful live continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal integration proof in the milestone; already phase-separated and tested against the supported hosted boundary. |
| Saved review/detail truth surfaces | `ContactDraft` persisted match state + `PeopleOrganizationViewModel.PersonDetailSnapshot` | S03 established these as the authoritative inspection surfaces; do not recreate styling or verification against raw store internals. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial light theme, graphite dark theme, deep evergreen accent, restrained support/warm tones, one premium hero per screen, fewer loud pills, structure over flashy color.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — already codifies the design-direction palette in app code. Good reuse target for all mobile touched surfaces.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable mobile primitives for hero cards, sections, confidence badges, and field surfaces. S04 should expand usage before inventing new wrappers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher with real M002 entrypoints for email signature, LinkedIn URL, phone contacts, business card, and event badge. This is a primary S04 touchpoint.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already separates Identity, Encounter, Import Trust, Match Trust, Diagnostics, and Finalize. This is the most important mobile proof surface for R021 + R024 assembly.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already exposes recovery, recall, recent people, and recall-result navigation. It also contains the fragile relaunch recovery anchor (`recoveredDraftRow`) relevant to S01/S04 proof.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory truth surface for merge outcome, source continuity, and encounter history. S04 should preserve these semantics while improving premium presentation.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already styled with Bento primitives and exposes sync diagnostics, pending counts, retry action, and failure summaries. This is the strongest mobile continuity-attention surface.
- `web-companion/app/(app)/people/page.tsx` — already renders sync state, recent people, search results, and continuity context through Bento web primitives.
- `web-companion/app/(app)/people/[id]/page.tsx` — already renders read-model sync status, timeline, source continuity, and circle presence. This is the web counterpart to iOS `PersonDetailView`.
- `web-companion/app/(app)/circles/page.tsx` — already aligns circles hierarchy and sync retry visibility with the shared shell.
- `web-companion/lib/data/people.ts` — stable seed/live selection seam for companion data; S04 should not bypass this boundary for styling or proof.
- `web-companion/lib/data/live-people.ts` — live continuity adapter with structured error codes such as `sync.live.config_missing` and `sync.live.continuity_unavailable`; milestone proof should keep using these diagnostics.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest currently green mobile UI proof for new import flows and ambiguous match review.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the known relaunch regression (`testFixtureScanReviewRecoversDraftStateAfterRelaunch`) that still matters to R020/S04 milestone proof strategy.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — real People/recall/detail navigation proof surface that S04 can use for visually refreshed recall flows.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — seeded sync-state UI proof for local-only, healthy, and attention-needed states.

## Constraints

- **S04 directly owns R024 and supports R019/R020/R021, so proof must assemble design + continuity + review quality together.** A purely cosmetic restyle is insufficient.
- **Do not widen the live backend claim beyond the S01 proven boundary.** S01 only proved the supported hosted contact/source-capture continuity seam, not broad hosted writes for every relationship-memory entity.
- **The app must remain local-first.** Bento polish must not make account/backend state look like a prerequisite for capture or review.
- **The S03 trust separation must be preserved.** `DraftReviewView` intentionally keeps import trust and match trust in separate cards/sections; S04 should enhance that hierarchy, not collapse it.
- **Web companion routes must keep using the existing read-model/session seams.** Styling work should stay on top of `protectAppRoute`, `getRecentPeople`, `getCircles`, `getPersonDetail`, and `getSyncPanel`.
- **Known `xcodebuild -only-testing` selector fragility is still real.** Milestone proof cannot assume targeted selector commands are truthful unless actual executed tests are confirmed.

## Common Pitfalls

- **Mistaking “already somewhat Bento” for “R024 done.”** Several touched screens already use Bento components, but S04 still needs visible coherence, stronger premium hierarchy, and milestone-level proof across the assembled journey.
- **Restyling without honoring inspection surfaces.** `draftMatchSectionTitle`, `draftMatchGuidanceText`, `draftFinalizeButton`, `recoveredDraftRow`, `syncStatusBadge`, and person-detail identifiers are part of executable truth. Preserve them while polishing.
- **Overclaiming R020 closure from selector-green `xcodebuild` runs.** Some invocations still report success with `Executed 0 tests`; use actually executing suites and the continuity script as the truthful basis.
- **Building duplicate design primitives.** The project already has Bento tokens/components on both iOS and web. New one-off wrappers will increase drift and make the milestone look less coherent.
- **Breaking trust-card separation in review.** Import provenance/confidence and ambiguous match review were intentionally separated in S03; merging them for visual convenience would weaken trust semantics.

## Open Risks

- The largest milestone-close risk is **proof credibility, not lack of visual infrastructure**. If S04 cannot truthfully replace the remaining iOS targeted-selector caveat with stronger proof, the milestone may still need a written limitation even if the UI looks premium.
- The **People recovery / scan relaunch path** remains fragile. Because the M001/S01 caveat explicitly mentions relaunch-state proof, this single red path can still undermine milestone-close claims if left unresolved or undocumented.
- Mobile and web Bento layers are conceptually aligned but technically separate. Without a small explicit token/component audit, they may drift in spacing, accent usage, hero emphasis, or copy hierarchy.
- The web companion is rendered through node-tested route modules, not browser E2E. S04 proof should avoid implying browser-level behavior if the truthful executable proof remains server-render/contract based.

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must visibly refresh the touched mobile and web surfaces already involved in M002.
  - Highest-value surfaces: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx`.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 should use the live continuity seam as part of the assembled proof, but should not broaden the proven backend scope.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 needs to either retire the remaining caveat or replace it with stronger truthful milestone proof that explicitly states what executed and what still remains fragile.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and visually strengthen the S03 trust model across review and saved detail surfaces.

## Skill Discovery

Installed/available skills already directly relevant from system context:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend/UI design | `frontend-design` | installed |
| Motion / premium UI review | `design-motion-principles` | installed |
| Playwright / browser-tooling development | `playwright-dev` | installed |
| React / Next performance patterns | `vercel-react-best-practices` | installed |

Additional promising skills found (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Dependency / Library Notes

### SwiftUI
Research confirms the current mobile patterns are aligned with the platform:
- `ScrollView` + `.refreshable {}` + `.task {}` are normal patterns for async refreshable surfaces.
- `NavigationStack` state should remain explicit and stable where navigation complexity increases.
- Accessibility identifiers remain the right verification seam for UI testing and should not be sacrificed during polish.

### Next.js App Router
The web companion’s current architecture is consistent with App Router guidance:
- Route modules are async server components.
- Global CSS belongs in root layout and is already applied from `app/layout.tsx`.
- Data fetching should stay colocated in the route layer over the current `lib/data/*` seam rather than introducing unnecessary client-side state.

## Suggested S04 Execution Shape

1. **Audit touched screens for consistency**
   - Verify shared tone, spacing, pill density, hero emphasis, and section hierarchy across mobile + web.
   - Focus on the M002 journey, not unrelated screens.

2. **Promote milestone-critical visual patterns**
   - One hero area per screen.
   - Secondary sections on neutral/elevated surfaces.
   - Support/warning/danger tones used only for actual trust and sync semantics.
   - Keep circles visually important but quieter than alerts/failures.

3. **Preserve and verify the authoritative truth surfaces**
   - Draft review: import trust card, match trust card, diagnostics, finalize state.
   - People detail: merge outcome, source continuity, encounter timeline.
   - Sync: failure phase/code/summary and retry state.
   - Web: same continuity/read-model information presented through Bento shell.

4. **Assemble milestone proof honestly**
   - Use `scripts/verify-s01-live-continuity.sh`.
   - Use actually-executing UI suites: additional ingestion/match review, contextual recall, sync status.
   - If the scan relaunch regression is fixed, add it explicitly as a retired caveat.
   - If not fixed, state the stronger replacement proof boundary and remaining limitation plainly.

## Sources

- Bento design direction, palette, and component rules (source: `DESIGN_DIRECTION.md`)
- Existing mobile Bento tokens/primitives and touched screens (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`, `CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`)
- Existing web Bento shell/primitives and companion routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Live continuity/data seams (source: `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, `scripts/verify-s01-live-continuity.sh` referenced from preloaded slice summaries)
- Mobile UI proof surfaces and remaining relaunch caveat (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `CaptureReviewFlowUITests.swift`, `ContextualRecallUITests.swift`, `AccountSyncStatusUITests.swift`)
- SwiftUI platform guidance for `task`, `refreshable`, scroll/accessibility, and navigation state (source: Apple SwiftUI docs via Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router guidance for server-component data fetching and global CSS in root layout (source: Context7 `/vercel/next.js`)
