# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone closeout. The codebase already contains most of the visual-system and route/screen refresh work for the Bento direction: shared SwiftUI Bento tokens/primitives exist under `AllMyCircles/Features/Shared/Bento/`, the touched iOS screens have been recomposed onto those primitives, and the web companion now has a mirrored Bento shell, token contract, and refreshed people/detail/circles routes. The remaining research-critical question is not “what should Bento look like?” but “what proof surfaces are trustworthy enough to close the milestone honestly?”

The strongest conclusion is that S04 should be treated as an **assembled-proof and caveat-retirement slice**, not a greenfield design slice. The visual direction is now concrete and reasonably aligned with `DESIGN_DIRECTION.md`: warm paper / graphite / evergreen / restrained warm accent, one hero moment per screen, and calm hierarchy. The main delivery risk is verification truthfulness on mobile. Web proof is comparatively healthy: the companion stays on the established seed/live read-model seam, has real route composition plus local server mirroring, and now exposes executable `test`, `test:e2e`, and `lint` commands. Mobile remains fragile because the ambiguous-match UI path and the older relaunch/selector caveat from S01 still undermine milestone-close confidence.

## Recommendation

Take S04 execution and closeout in this order:

1. **Treat the current Bento system as the canonical shared design foundation** instead of adding more one-off styling.
2. **Use existing truth surfaces, not new harnesses**, to prove milestone assembly: `scripts/verify-s01-live-continuity.sh`, targeted imported-source/match/detail tests that actually execute, web continuity tests, and browser verification against `web-companion/server.mjs`.
3. **Prioritize mobile proof repair over further visual churn.** The biggest remaining slice risk is not design quality but the fact that `AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave` and the older relaunch-path regression still keep milestone-close proof caveated.
4. **Keep all refresh work attached to persisted/store-owned truth surfaces.** On iOS this means `ContactDraft.matchCandidates` / `matchDecision` / `matchAttentionState`, `DraftValidationFailure.ambiguousMatchDecisionRequired`, and `PersonDetailSnapshot.sourceCaptureSummaries` / `mergeOutcomeSummary`. On web this means staying entirely on `protectAppRoute` plus `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles`.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx` | The token palette and composition rules already mirror the design direction and are the most coherent path to R024. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | It is the highest-signal truthful integration proof and reports mobile/web/smoke phases separately. |
| Web live-vs-seed continuity switching | `web-companion/lib/data/people.ts` + `web-companion/lib/data/live-people.ts` | These preserve the explicit runtime seam from S01 and prevent silent page-level data bypasses. |
| Mobile match/review truth | `RelationshipMemoryStore` + persisted `ContactDraft` match state projected through `CaptureFlowViewModel` | Matching and finalize branching are store-owned; re-deriving them in view code would weaken trust and proof. |
| Local browser verification for companion | `web-companion/server.mjs` | It mirrors the Bento shell while keeping the same render-helper/data seam, so local verification remains truthful enough for S04 UAT. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial light theme, graphite dark theme, evergreen primary accent, restrained warm support, one premium hero area per screen, and explicit anti-patterns to avoid.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical SwiftUI token set matching the design doc palette; downstream screens should consume these tokens instead of semantic ad hoc colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`) that should remain the foundation for any touched mobile screen.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — demonstrates the intended mobile pattern: one emphasis hero card plus calmer grouped entry cards, with stable accessibility identifiers preserved.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most important mobile S04 truth surface because it keeps import trust, match trust, diagnostics, and finalize state explicitly separate while using Bento composition.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — shows the current Bento pattern for recovery, recall, recent/results grouping, and continued reliance on persisted view-model data.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative mobile inspection surface for merge outcome, encounter continuity, source continuity, and membership toggles; must stay data-first, not styling-first.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — proves sync attention state can be refreshed visually without flattening failure/retry/account metadata.
- `web-companion/app/layout.tsx` — root App Router composition for the Bento shell; global CSS is loaded once here and should stay centralized.
- `web-companion/app/globals.css` — canonical web Bento token contract; mirrors the iOS palette and hierarchy closely enough to support “one product” feel.
- `web-companion/components/bento-shell.tsx` — shared topbar/app frame/hero contract for all refreshed routes.
- `web-companion/components/bento-primitives.tsx` — reusable web primitives for sections, panels, pills, metrics, list cards, and timelines; future adjustments should happen here first.
- `web-companion/app/(app)/people/page.tsx` — good example of preserving the read-model seam while improving product polish through composition only.
- `web-companion/app/(app)/people/[id]/page.tsx` — person-detail route that preserves grouped timeline, source continuity, and circle presence entirely through `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — demonstrates Bento route refresh without creating a new circles data path.
- `web-companion/lib/data/people.ts` — authoritative web companion seam; supports seed and live continuity, and all refreshed routes should continue reading through it.
- `web-companion/lib/data/live-people.ts` — authoritative structured live-read error surface (`sync.live.auth_missing`, `config_missing`, `fetch_failed`, `invalid_payload`, `continuity_unavailable`) for R019-supporting proof.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — fastest unit-level signal for ambiguous imported-draft match/finalize behavior; currently still exposes a key S04 blocker.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — real UI surface for additional imports and the ambiguous-match review flow; currently the most important mobile proof risk.
- `AllMyCircles/App/UITestSeeder.swift` — important for S04 because the ambiguous-match UI test depends on the `.ambiguousMatchReview` seed scenario reaching draft review deterministically.

## Owned / Supported Active Requirements

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the direct owning slice.
  - The refresh is materially present in code on both mobile and web, but milestone-close proof depends on preserving truthful semantics and demonstrating that the refreshed flows remain coherent across touched surfaces.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports closeout by proving the refreshed product surfaces still sit on the real hosted continuity path and structured live continuity seams from S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports closeout by either retiring remaining caveats or restating them honestly with stronger assembled proof. Current research shows this is still the main unresolved risk.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 supports closeout by preserving the S03 trust surfaces visually and semantically; the refresh must not collapse import trust, match trust, diagnostics, and finalize readiness into a generic card stack.

## Constraints

- **Do not bypass the existing runtime seams.** Web routes must stay on `web-companion/lib/data/people.ts` / `live-people.ts`; mobile views must stay on store-owned/persisted truth through the existing view models.
- **Do not invent new proof harnesses to make S04 look green.** The honest proof baseline remains the continuity script, actual executing xcodebuild runs, and existing web/node/browser surfaces.
- **Local-first remains intact.** Any premium refresh or milestone proof must not imply backend dependency for first-use capture.
- **One hero/status moment per screen is the visual rule.** The design doc and T03/T04 patterns agree that screens should not become a stack of equally loud cards.
- **Stable identifiers are part of the product contract.** `draftMatchSectionTitle`, `draftMatchKeepSeparateAction`, `draftFinalizeButton`, `personDetailMergeOutcome`, `personDetailSourceCaptureRow_*`, `syncStatusBadge`, etc. are proof surfaces, not disposable implementation details.
- **The local web server is a verification mirror, not the source of truth.** `server.mjs` should mirror App Router composition without creating an alternate runtime contract.

## Common Pitfalls

- **Mistaking visual progress for milestone proof** — The Bento refresh is largely in place already. The real closing work is verification strength and honest caveat handling.
- **Re-deriving state in views for aesthetic convenience** — Match trust, merge outcomes, sync attention, and source continuity are already persisted/projected. Recomputing them in UI would weaken both trust and testability.
- **Breaking accessibility hooks while replacing List with ScrollView/card composition** — T03 already established that identifiers must survive the layout shift; any further cleanup should preserve those hooks exactly.
- **Trusting `-only-testing` success without checking executed counts** — S01 and S03 both record the selector/discovery quirk; `Executed 0 tests` remains a real risk for false confidence.
- **Assuming the ambiguous-match failure is caused by Bento styling** — T03 evidence points to a seeded-launch/runtime-path issue, not a compile/render issue in the new visual composition.
- **Letting `server.mjs` drift from App Router route composition** — local browser verification becomes misleading if the mirror shell diverges from the actual route modules.

## Open Risks

- The biggest S04 execution risk is still **R020 proof weakness on mobile**, not missing design direction. `testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave` no longer reliably reaches the review surface from the seeded scenario, and this undermines milestone-close proof for the assembled review/match flow.
- The older S01 relaunch regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) remains unresolved and must still be called out if not fixed.
- The generated-project xcodebuild selector quirk can still produce false-green targeted runs, so S04 closeout must distinguish “compiled,” “ran,” and “executed real tests.”
- The web side is healthier, but `server.mjs` is still a lightweight mirror; if it falls out of sync with route modules, browser proof becomes less trustworthy.
- The visual system is coherent but still susceptible to overextension: additional hero gradients, excessive pill usage, or route-local styling could easily drift back toward the “generic AI” look the design doc forbids.

## Implementation Constraints and Unknowns That Matter for Delivery

### Mobile
- `AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave` currently assumes the `.ambiguousMatchReview` seeded launch lands on a discoverable review screen. Research suggests the next agent should inspect seeded navigation/root-tab behavior before changing review UI semantics.
- `CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate` still trips on `finalizeBlocked([.ambiguousMatchDecisionRequired])`. That may be correct store behavior and the test expectation/setup may be stale. S04 should not “fix” the store just to make the test greener without confirming the intended decision sequence.
- The mobile refresh already uses `ScrollView` + Bento sections instead of `List`; any test that depended on list structure rather than identifiers is suspect.

### Web
- The web companion is using a lightweight Node/ESM route/test setup rather than a full Next runtime for proof. Research confirms this is intentional and already documented; S04 should preserve that truth instead of pretending a browser E2E harness exists.
- `web-companion/package.json` now has a real `lint` script, but it is effectively a semantic contract runner, not a general linter. It is still useful as a cheap verification surface, but closeout language should stay precise.
- `web-companion/lib/data/people.ts` currently uses a narrow but explicit live boundary. S04 should not overclaim full live write/read coverage beyond what S01 actually proved.

## Skill Discovery

Installed/available skills directly relevant to this slice:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend / design systems | `frontend-design` | installed |
| React / Next.js performance and patterns | `vercel-react-best-practices` | installed |
| Playwright/browser automation tooling | `playwright-dev` | installed |

Promising external skills discovered but **not installed**:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Best Next Research-to-Execution Handoffs

1. **Audit the ambiguous-match seeded launch path first**
   - Inspect `UITestSeeder.seedAmbiguousMatchReview`, app launch/root-tab behavior, and whether the seeded draft is still current at launch.
   - Confirm whether the failure is navigation drift, state refresh timing, or a stale UI-test assumption.

2. **Use store-owned semantics as the arbiter before changing tests**
   - Re-check `CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate` against the intended S03 contract: finalize blocks when decision is undecided; after explicit `.keepSeparate` or `.mergeIntoExisting`, the state should update predictably.

3. **Close S04 with truthful proof language**
   - Separate “Bento refresh present in shipped surfaces” from “mobile UI caveats fully retired.”
   - If the old relaunch/selector issue remains, state exactly which stronger proof replaced it and which caveat remains.

## Sources

- Product visual direction and anti-patterns from `DESIGN_DIRECTION.md`.
- Existing slice/task evidence from `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md`, `T02-SUMMARY.md`, `T03-SUMMARY.md`, and `T04-SUMMARY.md`.
- Mobile design-system and touched-screen implementation from:
  - `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
  - `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
  - `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
  - `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
  - `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
  - `AllMyCircles/Features/People/Views/PersonDetailView.swift`
  - `AllMyCircles/Features/People/Views/CirclesHomeView.swift`
  - `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- Mobile proof-risk surfaces from:
  - `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
  - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - `AllMyCircles/App/UITestSeeder.swift`
- Web design-system/runtime seams from:
  - `web-companion/app/layout.tsx`
  - `web-companion/app/globals.css`
  - `web-companion/components/bento-shell.tsx`
  - `web-companion/components/bento-primitives.tsx`
  - `web-companion/app/(app)/people/page.tsx`
  - `web-companion/app/(app)/people/[id]/page.tsx`
  - `web-companion/app/(app)/circles/page.tsx`
  - `web-companion/lib/data/people.ts`
  - `web-companion/lib/data/live-people.ts`
  - `web-companion/server.mjs`
- Skill template from `~/.gsd/agent/extensions/gsd/templates/research.md`.
- Skill guidance from installed skills:
  - `frontend-design`
  - `vercel-react-best-practices`
- Skill discovery results from:
  - `npx skills find "SwiftUI"`
  - `npx skills find "Next.js"`
  - `npx skills find "Playwright"`
