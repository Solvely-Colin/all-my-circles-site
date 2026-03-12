# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019**, **R020**, and **R021**. The repo is already partially shifted into the Bento direction on both iOS and web, but the work is uneven: shared tokens and primitives exist, several mobile surfaces already use `BentoTheme` / `BentoCard`, and the web companion already has a Bento shell plus primitives. That means S04 should **not** invent a second design system or do a broad visual rewrite. The real job is to finish the touched M002 flows as one coherent system, prove the assembled milestone across mobile + web, and retire the remaining proof caveat truthfully.

The highest-value path is to focus on the specific M002 proof surfaces already called out by S01–S03: mobile capture launcher, import/review/match/finalize flow, People recovery/recall/detail, Sync status, and the existing web companion people/circles/detail routes. The underlying data and trust surfaces are already in place. S04 should style those surfaces consistently, tighten hierarchy and component reuse, and then verify them with the strongest truthful proof surfaces already available: `scripts/verify-s01-live-continuity.sh`, targeted UI suites that actually execute, and an explicit browser pass over the local web companion. The unresolved relaunch UI issue remains the main risk because it blocks a clean “all UI proof is green” claim.

## Recommendation

Take an **assemble-and-tighten** approach:

1. **Use the existing Bento tokens/primitives as the canonical styling seam** on iOS (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`) and web (`bento-shell`, `bento-primitives`, `globals.css`).
2. **Finish consistency across the M002-touched flows only** instead of re-theming untouched parts of the app.
3. **Prioritize the milestone proof story as much as the visuals**: S04 is not complete if the UI looks better but the proof caveat stays vague.
4. **Treat the remaining S01 relaunch test and selector-discovery quirk as first-class research constraints**. If execution cannot fully retire them, S04 must replace them with stronger truthful proof rather than hiding them.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the approved palette, spacing, radii, confidence tones, and card/section primitives. Extending this is lower-risk than ad hoc view-local styling. |
| Shared web Bento shell | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` + `app/globals.css` | The web companion already has a layout, section, pill, metric, list, panel, and timeline vocabulary that matches the design doc. Reuse preserves coherence and speeds milestone-close polish. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy integrated proof surface in M002 because it runs real mobile/web contract checks and reports failures by phase. |
| Match/review truth surfaces | `ContactDraft.matchCandidates` / `matchDecision` / `matchAttentionState` projected through `DraftReviewView` | S03 already established these as the authoritative trust surfaces. Styling or proof should project them, not recreate heuristics in the UI layer. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial light mode, graphite dark mode, deep evergreen primary accent, restrained support/warm accents, one hero surface per screen, low-noise premium hierarchy.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile token source for palette, spacing, radii, semantic status tones, and confidence badges. Reuse this instead of adding new colors in feature views.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared mobile primitives for hero cards, sections, confidence badges, and field surfaces. Good seam for any S04-wide refinements.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento layout and hero treatment for the M002 capture launcher. This should be treated as the mobile entrypoint baseline for S04.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the densest M002 mobile surface. It already separates identity, encounter context, source trust, match trust, diagnostics, and finalize state. S04 should polish this hierarchy, not collapse these sections.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already exposes the recovery row (`recoveredDraftRow`), recall, recent people, and recall results in Bento sections. This is the critical recovery/proof surface for the known relaunch issue.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders saved detail, encounter timeline, merge continuity, and source continuity through Bento cards/fields. This is the right place to prove S03 outputs feel coherent post-refresh.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already styled with Bento sections and carries the R010/R019/R020 observability surface. S04 should ensure this screen visually belongs to the same system as capture/people.
- `web-companion/components/bento-shell.tsx` — establishes the shared topbar, frame, halo/background, hero shell, and overall desktop hierarchy. Avoid route-specific layout drift.
- `web-companion/components/bento-primitives.tsx` — shared section headers, status cards, metric cards, list cards, pills, panels, and timeline primitives. Extend here before adding page-local wrappers.
- `web-companion/app/globals.css` — implements the web Bento system with design-token CSS variables, card radius/shadow choices, responsive grid patterns, and muted editorial typography. Centralize web polish here.
- `web-companion/app/(app)/people/page.tsx` — current people overview already uses the shell and primitive cards to show recency, search, and sync retry context.
- `web-companion/app/(app)/people/[id]/page.tsx` — current person detail already projects merged identity, timeline, and source continuity from the read-model seam.
- `web-companion/app/(app)/circles/page.tsx` — already aligned to the same shell and documents that the route must stay on `protectAppRoute`, `getCircles`, and `getSyncPanel`.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest currently-green M002 mobile UI proof for import flows and ambiguous-match review behavior.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — includes the unresolved relaunch recovery test that still matters for S04 milestone proof.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — proves the People tab recall/detail path, but depends on stable identifiers like `recoveredDraftRow`, `peopleRecallResultsHeader`, and person detail anchors.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — proves the sync attention/healthy/local-only states; any visual refresh must preserve these identifiers.

## Constraints

- S04 directly owns **R024** and supports **R019**, **R020**, and **R021**. The research and implementation should stay centered on those requirements instead of expanding into unrelated app-wide restyling.
- The product remains **local-first**. Visual polish cannot obscure the fact that drafts stay local and only finalized/supported boundaries participate in hosted continuity.
- The supported hosted continuity boundary from S01 is still intentionally narrow: **contact + source-capture continuity**, not a blanket live backend guarantee for every entity.
- The remaining S01 caveat is real: `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still the unresolved relaunch proof gap.
- Xcode `-only-testing` selector behavior remains fragile in this generated project. Some targeted runs can succeed with **`Executed 0 tests`**, so S04 proof must distinguish command success from real test execution.
- S03 explicitly separated **import trust** and **match trust** in `DraftReviewView`; S04 should not visually recombine them, because that would weaken both user trust and test determinism.
- Web companion proof in this repo is **node-test based**, not real browser E2E by default. If S04 adds browser verification, it should be supplemental local verification, not a fake replacement for the existing truthful contract.

## Common Pitfalls

- **Treating S04 as a cosmetic pass** — The slice is milestone-close proof plus design assembly. Avoid shipping pretty cards without strengthening the final proof story for continuity, review, and sync.
- **Adding one-off style logic in feature views** — Reuse `BentoTheme`, `BentoCard`, and web primitives instead. Ad hoc colors/radii will fragment the system and make later milestones harder.
- **Breaking UI-test anchors while polishing views** — Many proof surfaces depend on stable accessibility identifiers (`recoveredDraftRow`, `draftFinalizeButton`, `draftMatchSectionTitle`, `syncStatusBadge`, etc.). Preserve them during UI changes.
- **Collapsing trust surfaces into simpler copy** — `DraftReviewView` intentionally separates source uncertainty from match uncertainty. Keep those sections distinct.
- **Over-claiming verification from selector-based `xcodebuild` success** — Because of the existing 0-executed quirk, S04 needs to call out which commands actually executed tests.
- **Letting web companion routes drift off the established data seam** — `people`, `person detail`, and `circles` pages must keep routing through `protectAppRoute` and the existing data helpers rather than inventing a special S04-only backend path.

## Open Risks

- The capture-relaunch regression may still require product/runtime changes on the People recovery surface rather than styling changes, and it can block a clean milestone-close R020 story.
- The current Bento work may already be “mostly there” structurally, so the execution risk is less design invention and more finishing the last 15% without destabilizing proof surfaces.
- Web proof may look visually aligned while still missing real exercised browser verification unless S04 explicitly runs the local app and checks the assembled routes.
- Mobile UI-test selector fragility may force S04 to define a stronger truthful proof contract instead of fully fixing discovery within this slice.
- Because `DraftReviewView` is very dense, visual cleanup that improves hierarchy could accidentally reduce scanability or make diagnostics/finalize state less obvious if spacing and emphasis are not carefully tuned.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `vercel-react-best-practices` | installed (Next/React performance guidance, relevant to companion routes) |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser verification | `playwright-dev` | installed |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright / browser verification | `microsoft/playwright-cli@playwright-cli` | available — install with `npx skills add microsoft/playwright-cli@playwright-cli` |

## Sources

- Bento palette, tone, typography, and anti-pattern guidance came from the project design brief. (source: `DESIGN_DIRECTION.md`)
- Mobile design-system seam, palette tokens, spacing scale, and semantic status/confidence tones came from the shared Bento primitives. (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- M002 mobile surfaces already using Bento and needing assembly/proof were identified from the capture, people, detail, and sync views. (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing web Bento shell/primitives and their styling contracts came from the shared companion components and global CSS. (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web routes already aligned to Bento and still constrained to the existing read-model/session seams came from the people, detail, and circles app routes. (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- The strongest currently truthful integrated proof surface remains the S01 continuity script. (source: `scripts/verify-s01-live-continuity.sh`)
- The remaining milestone proof gap and the importance of preserving stable accessibility/test identifiers came from the mobile UI test suites. (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- The web continuity proof still runs through node-based executable tests rather than a browser harness. (source: `web-companion/package.json`, `web-companion/src/__tests__/people-live-continuity.test.js`)
