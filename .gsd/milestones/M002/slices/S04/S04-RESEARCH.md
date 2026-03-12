# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for the Bento refresh and the final proof story across the touched mobile and web surfaces. From the active requirements, this slice **owns R024** and **supports R019 and R020**. The strongest implementation path is not to invent a new design system or a new proof harness. Instead, S04 should finish unifying the already-started Bento primitives across the M002 surfaces that matter most: mobile capture/review, people recall/detail, sync status, and the web companion people/circles/detail routes. The codebase already contains a real shared Bento token layer on iOS (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`) and a parallel tokenized Bento shell on web (`globals.css`, `bento-shell.tsx`, `bento-primitives.tsx`). Research indicates the real work is now consistency, gap-closing, and milestone-level evidence, not greenfield visual exploration.

The main execution risk is proof truthfulness, not styling throughput. S01 and S03 both record that the most trustworthy integrated proof surface remains `scripts/verify-s01-live-continuity.sh`, while targeted `xcodebuild -only-testing` can still return false-green `Executed 0 tests`. S04 therefore should frame milestone proof around **executed integration truth** plus **specific UI assertions/snapshots on touched Bento surfaces**, rather than claiming the selector quirk is fully retired unless it is actually fixed. On mobile, the known relaunch recovery test (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) is still the highest-risk blocker for the assembled story because the recovery row is the user-facing anchor for unfinished scanned drafts and also part of the premium surface users will actually see.

## Active requirement targeting

### Owned by S04
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research focus: identify the touched mobile/web surfaces, reusable token/component seams, and proof strategy that demonstrates the refresh is really present rather than merely described.

### Supported by S04
- **R019 — Production-ready backend continuity**
  - Support role only. S04 should preserve and truthfully demonstrate the already-shipped live continuity path while proving the refreshed UI still rides the real hosted seam.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Support role only. S04 should either help retire the remaining UI-proof caveat or explicitly replace it with stronger truthful assembled proof. It should not overclaim green status where selector-driven commands still execute 0 tests.

## Recommendation

Take a **reuse-and-tighten** approach:

1. **Use the existing Bento primitives as the only styling spine** across all touched M002 screens.
   - iOS: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift`
   - web: `web-companion/app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx`
2. **Finish consistency on the milestone-critical flows**, not every screen in the app:
   - mobile capture launcher and review (`CaptureHomeView`, `DraftReviewView`)
   - mobile people recovery/recall/detail (`PeopleHomeView`, `PersonDetailView`)
   - mobile sync status (`SyncStatusView`)
   - web people overview, person detail, and circles routes
3. **Treat proof as a first-class deliverable**:
   - keep `bash scripts/verify-s01-live-continuity.sh` as the integrated backend continuity proof
   - add truthful milestone-close evidence for Bento surfaces using existing UI tests, stable accessibility identifiers, and if needed local browser verification for the web companion
   - do not rely on class-path `-only-testing` commands as authoritative proof unless they demonstrably execute tests
4. **Use the recovery and trust surfaces already added in S02/S03 as design anchors**, not as things to restyle away. The product promise here is premium calm plus explicit trust, not ornamental redesign.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS visual language for M002 screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the palette, spacing, radii, confidence tones, and status tones from `DESIGN_DIRECTION.md`; avoids drift and duplicate per-screen styling. |
| Shared web visual language for M002 routes | `web-companion/app/globals.css` + `components/bento-shell.tsx` + `components/bento-primitives.tsx` | Already provides the warm paper/emerald shell, pills, panels, metric cards, and list cards; extending it is lower risk than page-specific CSS. |
| Truthful live continuity proof | `scripts/verify-s01-live-continuity.sh` | S01 and S03 both identify this as the most trustworthy executed proof surface because it reports mobile, web, and smoke phases separately. |
| Imported-source and match-trust review surfaces | `DraftReviewView` + persisted draft state from S02/S03 | These already separate import trust from match trust with stable identifiers; S04 should refine hierarchy/finish, not redesign the workflow contract. |
| Saved merged-history inspection | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView` | S03 established this as the correct truth surface instead of store internals; reuse it for styling and proof. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual brief. Use its warm editorial light theme, graphite dark theme, restrained evergreen accent, and “one hero area per screen” rule as the evaluation rubric for S04.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token source already aligned with `DESIGN_DIRECTION.md`. Reuse palette/spacing/radius/tone values instead of introducing ad hoc colors or custom radii.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — iOS primitive layer for hero cards, sections, badges, and field surfaces. This is the preferred composition model for refreshed screens.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled and includes all M002 capture entrypoints. Likely one of the main assembled-proof screens because it spans legacy and new ingestion sources.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — richest S04 mobile surface. Already contains separate sections for identity, encounter context, import trust, match trust, diagnostics, and finalize. High leverage for premium hierarchy work and milestone proof.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — contains recovery, recall, recent people, and results states. Important because it also hosts the unstable relaunch recovery row (`recoveredDraftRow`).
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already refreshed with hero, identity, memberships, encounter history, merge continuity, and source captures. Strong candidate for milestone visual proof because it exposes S03’s saved truth surfaces.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already uses Bento components and is the canonical place where continuity/failure visibility and premium styling meet.
- `web-companion/components/bento-shell.tsx` — shared app frame and hero shell. This should remain the single outer-shell pattern for touched web routes.
- `web-companion/components/bento-primitives.tsx` — reusable web section headers, status cards, metric cards, list cards, pills, panels, and timelines. Extend here if web S04 needs more component vocabulary.
- `web-companion/app/globals.css` — web token layer already mirrors the iOS direction with warm paper tones, emerald/amber halos, restrained shadows, and rounded cards. Keep additions token-based.
- `web-companion/app/(app)/people/page.tsx` — assembled web overview route already shows read-model, sync state, search hits, and recent people using Bento primitives.
- `web-companion/app/(app)/people/[id]/page.tsx` — assembled web detail route for merged profile, encounter continuity, source continuity, and circle presence.
- `web-companion/app/(app)/circles/page.tsx` — web circles route already brought under the Bento shell; useful for proving design consistency across routes.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest currently-green real mobile UI proof for M002 capture/review surfaces, including ambiguous match review.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the remaining relaunch recovery proof gap; central to whether S04 can truthfully claim milestone-close assembled proof.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — exercises People tab recent/results/detail flows; important for validating refreshed recall surfaces.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — exercises sync status variants; important for verifying the premium Bento sync surface still exposes failure visibility.

## Constraints

- **S04 must not claim a full refresh without using the existing Bento component seams.** Decision D032 scopes the Bento requirement to touched M002 surfaces, and the codebase already has tokenized primitives on both platforms.
- **The app remains local-first.** Styling or assembled proof must not assume backend availability as a prerequisite for capture or unfinished draft recovery.
- **Hosted continuity proof is intentionally narrow.** S01 only proves the supported contact/source-capture boundary through the live backend path; S04 should not overstate live coverage for circles/events/encounters as independent hosted entities.
- **Proof must stay truthful about execution.** S01/S03 both record that some targeted `xcodebuild -only-testing` invocations can succeed with `Executed 0 tests`.
- **Trust surfaces are product requirements, not clutter to simplify away.** S02/S03 established explicit import diagnostics, confidence, match ambiguity messaging, and merge outcome detail as required user-facing behavior.
- **Web companion routes must stay on the existing auth/data seams.** Current routes rely on `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles`; S04 should refresh presentation without bypassing those seams.

## Common Pitfalls

- **Mistaking “already Bento-ish” for “milestone-complete.”** Several surfaces already use Bento primitives, but S04 still needs consistency, assembled proof, and likely final polish on hierarchy and cross-surface coherence. Avoid a no-op closeout.
- **Restyling per screen instead of extending the primitives.** That creates drift between Capture, People, Sync, and web routes. Add any missing vocabulary to `BentoCard`/`bento-primitives` first.
- **Using hero emphasis everywhere.** `DESIGN_DIRECTION.md` explicitly prefers one premium hero area per screen. Overusing gradients and pills will push the product back toward the noisy AI-tool aesthetic the design direction rejects.
- **Collapsing import trust and match trust into one section.** S03 decision D047 makes these separate on purpose for user trust and testability.
- **Breaking stable UI identifiers during polish.** Current mobile proof depends on identifiers like `draftFinalizeButton`, `recoveredDraftRow`, `peopleRecallResultsHeader`, `syncStatusBadge`, etc. Refresh work should preserve or intentionally migrate them with corresponding test updates.
- **Assuming the web proof surface is browser E2E.** Per S01, the repo’s truthful executable web proof is node tests plus the continuity script, not a separate browser harness by default.

## Open Risks

- The unresolved relaunch recovery regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` may block truthful “assembled milestone proof” if the unfinished scan draft still lacks a stable relaunch anchor in the People recovery surface.
- The Xcode selector/discovery quirk may still prevent clean targeted proof for R020 even if the UI is visually complete.
- Mobile and web Bento implementations can drift because they are parallel systems, not one shared package; S04 should explicitly compare tone hierarchy, pill usage, and hero density across both.
- Web routes currently look reasonably refreshed, but there may be unverified states (empty, error, failure-heavy) that still feel more utilitarian than premium.
- If S04 adds more bespoke view logic while polishing, it could accidentally weaken the durable truth surfaces introduced in S02/S03.

## Implementation Constraints and Opportunities by Requirement

### R024 — Bento-guided premium UI refresh for M002 surfaces

**What already exists**
- iOS and web both already have Bento token layers.
- Mobile touched surfaces already heavily use Bento components: capture, people, sync, and person detail.
- Web companion people, person detail, and circles routes already use the Bento shell and primitives.

**What S04 likely still needs**
- consistency audit across touched screens: typography hierarchy, hero-card tone choice, pill density, spacing, and section ordering
- confirmation that all milestone-critical states are styled, not just happy paths
- milestone evidence tying the refresh to real touched flows, not static mock alignment only

**Most likely execution hotspots**
- `DraftReviewView.swift`: highest complexity and highest user value
- `PeopleHomeView.swift`: recovery/recall/recent/results state consistency
- `SyncStatusView.swift`: failure visibility plus premium calm
- web `people/page.tsx` and `people/[id]/page.tsx`: continuity/read-model proof plus design coherence

### R019 — Production-ready backend continuity

**What S04 must preserve**
- use `scripts/verify-s01-live-continuity.sh` as the integration backbone
- ensure any web route refresh still reads through the live-capable adapters and existing data seams
- ensure sync-related UI copy or layout changes do not hide failure metadata already surfaced in S01

**Constraint**
- This slice supports R019 but does not expand the underlying hosted entity boundary; proof must stay aligned with S01’s truthful scope.

### R020 — Stable full-surface verification for capture, recall, and sync

**What S04 can realistically do**
- improve milestone-close proof quality by relying on the green executed suites already available:
  - `AdditionalIngestionSourcesUITests`
  - `ContextualRecallUITests`
  - `AccountSyncStatusUITests`
  - `scripts/verify-s01-live-continuity.sh`
- try to retire the relaunch recovery regression if feasible, since it is the clearest remaining honest gap
- if the selector quirk remains, replace weak targeted-proof claims with stronger truthful milestone proof language and commands

**Highest-risk gap**
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`

## Skills Discovered

### Installed / already available in this environment

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| frontend/design systems | `frontend-design` | installed |
| component architecture | `building-components` | installed |
| motion review | `design-motion-principles` | installed |
| React / Next.js performance patterns | `vercel-react-best-practices` | installed |

### Promising non-installed skills

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright/testing | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Design systems | `refoundai/lenny-skills@design-systems` | available — `npx skills add refoundai/lenny-skills@design-systems` |

## External library / framework notes

No extra Context7 lookup was necessary for this research slice because the core technologies in scope are already familiar and the repo’s implementation seams are clearer than generic docs would be. The main dependencies are SwiftUI, XCTest/XCUITest, and a Next.js-style App Router web companion with custom Bento primitives.

## Suggested proof shape for S04 execution

1. **Design/system evidence**
   - show that mobile touched flows and web touched routes all use the Bento token/primitives layers rather than ad hoc styling
2. **Executed continuity evidence**
   - run `bash scripts/verify-s01-live-continuity.sh`
3. **Executed mobile UI evidence on touched flows**
   - capture/import/match review: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
   - recall/detail: `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
   - sync: `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
   - relaunch recovery: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` if the failing case is actually repaired
4. **Optional visual verification**
   - if a local web server is run, use browser-based assertions/screenshots only for local companion verification, not as a substitute for the underlying node/integration proof

## Sources

- Design language, palette, typography, and restraint rules (source: `DESIGN_DIRECTION.md`)
- iOS Bento token and primitive implementation (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched M002 surfaces and identifiers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web Bento shell/primitives and touched routes (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful continuity proof boundary and remaining UI-proof caveats (source: `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`, `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md`)
- Current executed mobile UI proof surfaces and relaunch blocker (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
