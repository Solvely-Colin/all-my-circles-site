# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019**, **R020**, and **R021**. The codebase is already partway through a Bento refresh on both iOS and web: shared Bento tokens/components exist on mobile (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`) and the web companion already ships a parallel Bento shell/primitives layer (`web-companion/components/bento-shell.tsx`, `bento-primitives.tsx`, `app/globals.css`). That means S04 should **finish and unify** the refresh rather than invent a new design system.

The main execution risk is not “how do we design Bento?” but “how do we prove the assembled milestone truthfully without hiding remaining proof caveats?” S01 and S03 both explicitly record two unresolved issues: the capture relaunch UI regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) and the fragile Xcode `-only-testing` selector behavior that can report green with `Executed 0 tests`. S04 research therefore points to a two-track closeout: (1) complete Bento polish on the touched mobile/web surfaces that already expose trustworthy state, and (2) define milestone proof around **actually executed** verification surfaces, with clear caveat handling where selector-based proof remains untrustworthy.

## Recommendation

Take an **assemble-and-tighten** approach:

1. **Use the existing Bento primitives as the canonical design spine** rather than building new styling layers.
2. **Target only the M002-touched surfaces** named by prior slices: capture launcher/review/import, people recall/detail/recovery, sync status, and web companion people/circles/detail.
3. **Close visual inconsistency gaps between mobile and web** by aligning tone semantics, hero hierarchy, pills, card emphasis, and “trust surface” treatment.
4. **Anchor milestone proof in truthful commands**: prefer the already trustworthy `scripts/verify-s01-live-continuity.sh`, existing targeted import/matching tests that really execute, and explicit milestone notes for the known false-green selector problem.
5. Treat the relaunch recovery regression as a likely S04 proof blocker if milestone-close language requires “assembled” proof across touched capture flows; if not fixed, it must be called out explicitly in the final proof artifact rather than glossed over.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift` | Tokens and core containers already encode the approved palette, spacing, and hierarchy. |
| Web Bento shell/layout | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | The web companion already has the warm editorial Bento system; extending it is cheaper and more coherent than starting over. |
| Truthful hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | S01 identifies this as the highest-signal, phase-separated proof surface. |
| Repeat-contact and enriched saved detail truth surface | `ContactDraft.matchCandidates` / `matchDecision` and `PeopleOrganizationViewModel.PersonDetailSnapshot` projections | S03 established these as the authoritative inspection surfaces instead of raw store spelunking. |
| Existing UI selectors/hooks | Current accessibility identifiers in mobile views and `data-testid` labels in web companion | S04 should preserve these rather than restyle away verification anchors. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial light theme, graphite dark theme, muted evergreen accent, restrained hierarchy, and explicit anti-patterns like neon green / AI gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile token source for palette, spacing, radius, confidence badges, and status tones. Use this instead of hardcoding colors in feature views.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared mobile card/section/field primitives. S04 should extend usage before expanding styling APIs.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already refreshed to Bento launcher language with hero + entry cards; likely a baseline reference for other touched mobile screens.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already structured around Bento sections and split trust surfaces (“Import trust” vs “Match trust”). This is the key M002 review screen to polish, not redesign.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already exposes recovery, recall, recent/results/empty states, and stable accessibility anchors (`recoveredDraftRow`, `peopleRecallQueryField`, `recentPeopleSectionHeader`).
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already expresses merged history, sources, and memberships in Bento sections. S04 should improve premium feel while preserving identifiers like `personDetailSourceCaptureRow_*`, `personDetailMergeOutcome`, etc.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already uses Bento cards/sections and is the canonical attention-state UI for R010/R019 support.
- `web-companion/components/bento-shell.tsx` — web top-level frame with editorial hero shell and nav. Current nav uses plain `<a>` tags rather than route-aware active-link semantics.
- `web-companion/components/bento-primitives.tsx` — shared web metric/list/status/panel/timeline components. Expand here before adding route-specific ad hoc markup.
- `web-companion/app/globals.css` — mirrors `DESIGN_DIRECTION.md` in CSS variables, serif display typography, warm background halos, card shadows, pills, and timelines. This is the main cross-route design contract.
- `web-companion/app/(app)/people/page.tsx` — overview route already styled in Bento terms and wired to `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route already presents merged history/timeline/source continuity from `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — circles route already shares the Bento shell and sync context.

## Slice-Owned / Supporting Requirements

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: **M002/S04**
  - Research focus: which touched surfaces still need refinement, whether mobile and web truly share a coherent Bento system, and what proof would show the refresh is materially present rather than nominal.

### Supporting
- **R019 — Production-ready backend continuity**
  - S04 support role: final assembled milestone proof must still demonstrate live mobile/backend/web continuity on the real hosted seam, not only isolated S01 proof.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 support role: milestone closeout must truthfully report what actually executes, what still flakes, and whether stronger replacement proof exists.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 support role: the visual refresh should elevate the trust surfaces S03 introduced, not obscure or flatten them.

## Constraints

- **Do not replace the existing local-first/runtime seams.** S04 consumes S01/S02/S03; it should not re-open backend/runtime architecture unless milestone proof exposes a genuine blocker.
- **Do not bypass the store-owned truth boundaries.** Matching authority remains in `RelationshipMemoryStore`; detail truth remains projected through `PeopleOrganizationViewModel` snapshots.
- **Do not remove or destabilize accessibility identifiers.** Existing UI tests depend on identifiers like `draftFinalizeButton`, `recoveredDraftRow`, `peopleRecallQueryField`, `syncStatusBadge`, and `personDetailEvent`.
- **The Bento refresh must attach to real touched screens.** `DESIGN_DIRECTION.md` explicitly rejects screenshot-only polish and requires reusable tokens/components.
- **Web companion proof is node-test based in this repo.** S01 explicitly notes that `npm run test:e2e` maps to the node runner, not a browser E2E harness.
- **Truthful milestone proof cannot rely on selector commands that may execute 0 tests.** This is a known limitation carried from S01/S03.

## Common Pitfalls

- **Restyling over the top of existing Bento primitives** — Avoid introducing per-screen custom colors, radii, or card treatments. Reuse `BentoTheme` and web CSS variables so the premium feel comes from consistency.
- **Breaking proof hooks while polishing UI** — Many mobile screens already include invisible/semantic anchors used by UI tests (`recentPeopleSectionHeader`, `draftReviewProcessingState`, `personDetailEvent`). Preserve them during layout changes.
- **Treating web and mobile as separate design efforts** — Both platforms already share the same palette and conceptual shell. S04 should close the gap between them, not let them drift.
- **Conflating import trust and match trust again** — S03 deliberately separated these in `DraftReviewView`; visual cleanup should reinforce that distinction, not collapse it.
- **Claiming R020 closure off green shell output alone** — If `xcodebuild -only-testing` reports success with `Executed 0 tests`, that is not milestone proof.
- **Overusing color emphasis** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills, loud highlights, or many competing hero areas per screen.

## Implementation-Relevant Findings

### Mobile state of the Bento system
- The mobile app already has a coherent Bento token layer:
  - palette matches `DESIGN_DIRECTION.md`
  - shared card/section/field primitives exist
  - many touched M002 screens already use them
- This suggests S04 should focus on:
  - consistency of card emphasis and status tone usage
  - hierarchy polish (hero/title/metadata rhythm)
  - premium details like spacing, section density, and action prominence
  - any missing touched surfaces not yet migrated

### Web state of the Bento system
- The web companion is further along visually than the mobile app in some respects:
  - root `globals.css` already expresses the full palette
  - `BentoAppFrame` gives routes a branded shell
  - pages already read like editorial Bento surfaces
- Main likely S04 refinement areas:
  - replace plain anchor nav patterns with proper Next App Router `Link` / active-state client nav if route affordance matters
  - ensure all touched routes use the same primitives rather than bespoke markup blocks
  - tighten responsive behavior and consistency across hero/aside/metric/list compositions

### Proof surface map for S04
Most trustworthy currently available proof surfaces:
- `bash scripts/verify-s01-live-continuity.sh`
- `xcodebuild test ... -only-testing:AllMyCirclesTests/Matching/ContactDraftMatchingTests`
- `xcodebuild test ... -only-testing:AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests`
- `xcodebuild test ... -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests`
- `xcodebuild test ... -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`
- `xcodebuild test ... -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`
- web companion node-based tests exercised through `npm test` / `npm run test:e2e`

Least trustworthy / known-problem proof surfaces:
- Xcode class-path `-only-testing:AllMyCirclesUITests/Capture/...` shape that can return `Executed 0 tests`
- Broad iOS UI suite while `testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains red

## Open Risks

- **R020 may still block truthful milestone-close proof.** The relaunch recovery test is still red per S01, and selector-based UI commands can still false-green. If S04 promises “assembled milestone proof,” it likely needs either a real fix or an explicitly stronger replacement proof strategy.
- **The refreshed UI could become uneven across mobile/web.** Web already has more expressive layout framing and typographic character; mobile may still feel more utilitarian unless S04 deliberately harmonizes hierarchy and spacing.
- **Visual cleanup could weaken trust cues.** S03’s separate match/import cards and persisted diagnostics are functional differentiators; if S04 over-minimizes them, it harms R021 support.
- **Nav and route state on web may remain visually premium but behaviorally plain.** `bento-shell.tsx` uses raw `<a>` tags today; if active route indication matters to premium polish, this is a refinement target.
- **Responsive / dynamic content stress may expose card-density issues.** Long source diagnostics, many source captures, or multiple circle pills can easily overflow or degrade premium feel if not checked.

## Documentation Notes

### SwiftUI documentation takeaways
From Apple SwiftUI docs:
- Prefer semantic color/material adaptation for dark mode and accessibility; this aligns with the existing `BentoTheme` light/dark token implementation.
- Accessibility labeling remains important for functional/decorative imagery and should be preserved while refining visual presentation.
- `colorSchemeContrast` should be considered when evaluating premium styling against accessibility contrast expectations.
- Navigation/layout patterns remain compatible with the current `NavigationStack`/`NavigationLink` usage.

### Next.js App Router documentation takeaways
From Next.js docs:
- The current `app/layout.tsx` pattern that imports global CSS at the root is correct.
- If route-aware nav styling is desired, App Router recommends a client component using `usePathname` or `useSelectedLayoutSegment` with `next/link` rather than plain anchors.
- S04 can improve premium nav fidelity without changing route/data architecture.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend design / premium UI polish | `frontend-design` | installed |
| Motion / interaction audit | `design-motion-principles` | installed |
| Next.js / React performance patterns | `vercel-react-best-practices` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available (not installed) |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available (not installed) |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available (not installed) |
| Tailwind CSS v4 | `existential-birds/beagle@tailwind-v4` | available (not installed, likely not directly relevant because this web companion uses hand-written global CSS rather than Tailwind) |

### Suggested but not installed
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`

## Source Inventory Consulted

- Preloaded milestone/slice context: roadmap, context, decisions, requirements, S01–S03 summaries
- `DESIGN_DIRECTION.md`
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `web-companion/package.json`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/layout.tsx`
- `web-companion/app/globals.css`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- Context7 docs for SwiftUI and Next.js App Router

## Proposed S04 Execution Focus

1. **Inventory all M002-touched surfaces already using Bento primitives** and identify the last non-Bento or uneven surfaces.
2. **Polish mobile hierarchy** on review/detail/sync/people surfaces without removing current verification identifiers.
3. **Polish web hierarchy and navigation fidelity** while preserving existing data seams and node-based tests.
4. **Run truthful assembled verification** using executed test surfaces and continuity script.
5. **Write final proof honestly**: if relaunch recovery or selector discovery still blocks total R020 closure, record exactly what is retired and what remains caveated.

## Sources

- Bento palette, hierarchy, and anti-pattern guidance (source: `DESIGN_DIRECTION.md`)
- Mobile Bento token/component architecture (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`)
- Mobile touched-surface structure and test hooks (source: `CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`)
- Web Bento shell/primitives/tokens and route composition (source: `web-companion/components/bento-shell.tsx`, `bento-primitives.tsx`, `app/globals.css`, route files)
- Remaining proof caveats and trustworthy verification surfaces (source: preloaded S01/S03 summaries and current UI test files)
- Global CSS root-layout and active-nav guidance (source: Next.js App Router docs via Context7)
- Semantic color/material/accessibility guidance (source: SwiftUI docs via Context7)
