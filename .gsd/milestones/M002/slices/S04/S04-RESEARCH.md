# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024** and supports milestone proof for **R019** and **R020**. The codebase is already partially prepared for the Bento refresh: both iOS and web now have shared Bento primitives, a coherent token palette, and several touched M002 surfaces already migrated onto those primitives. The real research need is not “how do we invent a design system?” but “how do we finish the refresh consistently across the actual milestone flows and prove that the refreshed product still rests on truthful continuity and UI-verification seams.”

The most important implementation constraint is that S04 should style and verify the already-proven M002 flows rather than creating a parallel visual layer or marketing-only shell. On iOS, the strongest truth surfaces are `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, and `SyncStatusView`, all of which already use `BentoTheme` / `BentoCard`. On web, the route-level assembly is already anchored on `BentoShell`, `bento-primitives.tsx`, and `app/globals.css`, with the meaningful proof surfaces in `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, and `app/(app)/circles/page.tsx`. The remaining S04 risk is coherence and proof: ensuring the milestone’s touched flows feel intentionally unified, and closing with explicit evidence that the refreshed surfaces still preserve live continuity and diagnosable failure state.

## Active Requirements This Slice Owns or Supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: **M002/S04**
  - Research target: finish the Bento refresh on mobile + web surfaces materially touched by S02/S03/S01 work, using shared tokens/components rather than one-off styling.

### Supporting
- **R019 — Production-ready backend continuity**
  - Primary owner: **M002/S01**
  - S04 support role: milestone-close proof must use the real hosted continuity path and not regress the live mobile/backend/web seam.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Primary owner: **M002/S01**
  - S04 support role: assembled proof must be truthful about what actually executes, explicitly acknowledging the lingering `-only-testing` selector quirk and using real executed proof surfaces where available.

## Recommendation

Take a **finish-and-assemble** approach, not a redesign-from-scratch approach.

1. **Use the existing Bento primitives as the only design-system path** on both iOS and web.
2. **Apply the refresh to the actual M002 user journey**:
   - mobile capture launcher/import flows
   - draft review with separated import-vs-match trust
   - people home / recovery / recall
   - person detail with merge/source continuity
   - sync status / attention state
   - web people overview / person detail / circles
3. **Anchor all milestone-close proof in already truthful seams**:
   - `scripts/verify-s01-live-continuity.sh` for live continuity
   - existing mobile UI tests for executed review/search/sync coverage
   - existing node-based web tests rather than invented browser proof
4. **Do not chase false closure on fragile Xcode selector forms.** If a command returns `Executed 0 tests`, treat it as non-proof and either replace it with class-name/full-suite invocation or document the truthful proof boundary.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento token system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | These already encode the milestone palette, spacing, and premium tone from `DESIGN_DIRECTION.md`. Reusing them prevents visual drift. |
| Shared card/section composition on iOS | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | The touched mobile screens already compose around `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoConfidenceBadge`; expanding this path is lower risk than bespoke screen styling. |
| Shared shell/primitives on web | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | These preserve the existing web data seams while standardizing layout, metrics, pills, status panels, and section headers. |
| Truthful live continuity verification | `scripts/verify-s01-live-continuity.sh` | This is the highest-signal integration proof and already reports mobile/web/smoke phases separately. |
| Truthful web proof execution | `web-companion/scripts/run-tests.mjs` via `npm test` / `npm run test:e2e` | The repo’s actual proof surface is node tests, not browser E2E. Reusing the real runner preserves honest verification. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — canonical Bento direction: warm editorial light mode, graphite dark mode, muted evergreen accent, premium restraint, and explicit anti-patterns like neon-green/purple-gradient AI aesthetics.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token source for canvas/elevated/subtle surfaces, borders, text hierarchy, accent tones, status tones, spacing, and radius.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — iOS reusable composition primitives. Strong pattern: one emphasized hero card per screen, softer secondary sections.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already partially Bento-ized launcher surface; good anchor for S04 completion of the capture journey.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — highest-value mobile S04 surface because it contains the S02/S03 trust work: import trust, match trust, diagnostics, and finalize readiness. Many stable accessibility identifiers already exist here.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already reflects the recovery + recall + recent people assembly pattern. Also contains `recoveredDraftRow`, the anchor involved in the known relaunch regression.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory inspection surface for merge outcome, encounter timeline, and source continuity. This should be visually polished, not structurally rethought.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — supports R024 by extending the same hierarchy into circles rather than leaving it visually behind.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — important for milestone proof because premium styling must not bury R010/R019 failure visibility.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest mobile UI proof for the new M002 capture/review flows; verifies source trust, match trust, and save blockers.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — includes both a passing quick-add proof and the still-fragile relaunch recovery scenario.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — validates people home, recall, result navigation, and empty-state diagnostics.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — validates healthy/attention sync states and retry surface.
- `web-companion/components/bento-shell.tsx` — shared top-level app frame and hero shell for the companion.
- `web-companion/components/bento-primitives.tsx` — reusable status cards, metric cards, list cards, pills, panels, and timeline primitives.
- `web-companion/app/globals.css` — canonical web token file; already mirrors the design direction closely.
- `web-companion/app/(app)/people/page.tsx` — assembled people overview using real `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail read-model surface for source continuity and timeline grouping.
- `web-companion/app/(app)/circles/page.tsx` — circle hierarchy page aligned to the same shell and sync context.
- `web-companion/package.json` — confirms `test` and `test:e2e` are both routed through the same truthful node runner.

## Constraints

- **S04 must not bypass existing data seams.** Web routes should keep using `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles`; iOS surfaces should keep reading store/view-model truth instead of adding styling-only shadow state.
- **Local-first behavior remains a hard product constraint.** Premium styling cannot introduce account-required gating into capture/review flows.
- **Failure visibility must remain explicit.** `SyncStatusView` and web sync panels must preserve failure code/phase/summary visibility; styling cannot hide or soften attention states into ambiguity.
- **The S01 live continuity boundary is intentionally narrow.** S04 proof should claim continuity for the supported contact/source-capture seam, not broader hosted entity coverage that S01 did not prove.
- **The Xcode selector/discovery quirk is still real.** Some `-only-testing` forms can return success with `Executed 0 tests`, so milestone proof must use commands that demonstrably execute tests or state the caveat plainly.
- **S04 should build on saved draft/detail truth surfaces from S03.** The durable inspection boundaries are persisted draft match state and `PersonDetailSnapshot`, not ad hoc view-local heuristics.

## Common Pitfalls

- **Treating the Bento refresh as cosmetics only** — Avoid screenshot-polish work detached from the touched workflows. The design system should reinforce real import trust, merge trust, sync attention, and saved-memory continuity.
- **Breaking UI tests by removing identifiers during restyling** — Many critical proof hooks are accessibility identifiers like `draftSourceProvenanceValue`, `draftMatchKeepSeparateAction`, `recoveredDraftRow`, `peopleRecallResultsHeader`, `syncStatusBadge`, and `circleRow_*`. Preserve them while refactoring layout.
- **Over-styling attention states** — The design direction explicitly prefers restraint. Failure/ambiguity should feel premium but still obvious; do not mute warning/danger surfaces so much that operational visibility weakens.
- **Claiming browser E2E proof for the web companion** — The repo’s truthful executable proof uses `node scripts/run-tests.mjs`; do not invent a stronger claim than the codebase supports.
- **Trying to “fix” R020 by relying on false-green targeted selectors** — Use full class-name or broader suites when necessary; if a selector reports 0 tests, it is not milestone-close proof.

## Open Risks

- **R024 coherence risk:** Some surfaces are already Bento-ized, but the milestone can still feel half-refreshed if mobile capture/review/detail/sync and web companion screens do not share the same hierarchy, density, and accent discipline.
- **R020 proof risk:** The unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` and selector quirk can still undermine milestone-close confidence if S04 tries to overstate test reliability.
- **Regression risk from UI refactors:** `DraftReviewView` and `PeopleHomeView` are both dense, stateful surfaces with many accessibility hooks. Layout cleanup could accidentally break interaction or test anchors.
- **Web/mobile divergence risk:** The iOS token system and web CSS tokens are aligned conceptually but maintained separately; S04 implementation should watch for drift in accent usage, hero emphasis, and warning-state presentation.

## Skills Discovered

Installed skills directly relevant to this slice:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend / UI design | `frontend-design` | installed |
|
Directly relevant discovered-but-not-installed skills:

| Technology | Skill | Status |
|------------|-------|--------|
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Playwright / browser automation | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

Notes:
- No extra skill lookup was needed for generic frontend design or SwiftUI because directly relevant installed skills already exist.
- The discovered Next.js skill is relevant because the web companion uses an App Router-style `app/` structure with route components and shared layout.

## Implementation Guidance for S04

### Highest-value surfaces to finish
1. **`AllMyCircles/Features/Capture/Views/DraftReviewView.swift`**
   - This is the most important mobile proof-and-polish surface.
   - Preserve the S03 trust separation:
     - import trust section
     - match trust section
     - diagnostics
     - finalize section
   - Prefer visual refinement through spacing, hero clarity, card emphasis, CTA hierarchy, and calmer grouping rather than structural rewrites.

2. **`AllMyCircles/Features/People/Views/PeopleHomeView.swift`**
   - Needs to feel like the mobile assembly hub for the milestone: recovery + recall + recent people.
   - Be careful not to disturb `recoveredDraftRow`, which is both user-facing recovery UI and part of the unresolved relaunch proof path.

3. **`AllMyCircles/Features/People/Views/PersonDetailView.swift`**
   - This is the canonical saved-memory truth surface from S03.
   - Emphasize merged-history/source continuity without making it feel like a debug page.

4. **`AllMyCircles/Features/Sync/Views/SyncStatusView.swift`**
   - S04 should make sync health/attention feel premium and legible, not clinical or hidden.
   - Keep all failure labels visible and scannable.

5. **Web companion routes**
   - `web-companion/app/(app)/people/page.tsx`
   - `web-companion/app/(app)/people/[id]/page.tsx`
   - `web-companion/app/(app)/circles/page.tsx`
   - These already use Bento components; remaining work should focus on consistency and milestone-proof framing, not introducing new route architecture.

### Verification guidance
- Use `bash scripts/verify-s01-live-continuity.sh` as the milestone’s continuity anchor.
- Prefer the already-established mobile UI suites:
  - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` (truthfully report relaunch status)
- On web, keep using:
  - `cd web-companion && npm test -- --runInBand ...`
  - `cd web-companion && npm run test:e2e -- live-continuity`
- If S04 adds browser-based visual verification for localhost, treat it as supplemental UAT-style evidence, not the primary executable contract.

## Sources

- Bento design palette, hierarchy, and anti-pattern guidance (source: `DESIGN_DIRECTION.md`)
- Shared iOS Bento tokens and status semantics (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- Shared iOS Bento composition primitives (source: `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile draft review, detail, people, circles, and sync surfaces already migrated onto Bento primitives (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Truthful mobile UI proof hooks and current relaunch regression surface (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Shared web Bento shell/primitives and tokenized CSS (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web M002 companion surfaces using the existing read-model/session seams (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful web execution model showing `test` and `test:e2e` both route through the node runner (source: `web-companion/package.json`)
- Skill discovery for Next.js, SwiftUI, and Playwright (source: `npx skills find "Next.js"`, `npx skills find "SwiftUI"`, `npx skills find "Playwright"`)
