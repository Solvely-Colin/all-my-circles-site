# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024** and supports milestone-close proof for **R019**, **R020**, and **R021**. In practice, that means this slice should not invent new product behavior. It should unify the already-shipped S01–S03 flows into a coherent Bento-guided system across the touched mobile and web surfaces, then produce truthful evidence that the assembled experience works end to end. The primary execution surfaces are already visible in code: iOS `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`, plus web companion `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, and `app/(app)/circles/page.tsx`.

The strongest recommendation is to treat S04 as **systemization + proof hardening**, not a loose “polish pass.” The Bento token layer already exists on both iOS and web, and several key views already consume it. The main risk is unevenness: some surfaces are clearly in the Bento language, but proof and closure still depend on fragile UI-test selection and one unresolved iOS relaunch regression from S01. S04 should therefore focus on three things together: (1) align touched surfaces to one reusable Bento vocabulary instead of ad hoc screen styling, (2) close or truthfully replace the remaining proof caveats with explicit milestone-level commands and artifact checks, and (3) verify the assembled mobile/backend/web narrative using the already-authoritative continuity seam from `scripts/verify-s01-live-continuity.sh`.

## Recommendation

Take a **Bento assembly-first** approach:

1. **Reuse and extend the existing Bento primitives/tokens** instead of adding new one-off style branches.
   - iOS already has `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoConfidenceBadge`.
   - Web already has `bento-shell.tsx`, `bento-primitives.tsx`, and tokenized `app/globals.css`.
2. **Limit refresh work to touched M002 flows**:
   - Mobile: capture launcher, draft review, people/recall/recovery, person detail, sync status.
   - Web: people overview, person detail, circles, and sync/read-model panels.
3. **Use S03’s persisted trust surfaces as the design truth** rather than restyling store internals or inventing new summary layers.
   - Draft-side truth: `ContactDraft.matchCandidates`, `matchDecision`, `matchReviewState`, `matchAttentionState`.
   - Saved-detail truth: `PersonDetailSnapshot.sourceCaptureSummaries`, `mergeOutcomeSummary`, encounter timeline.
4. **Close S04 with truthful, layered proof**:
   - Hosted continuity proof via `bash scripts/verify-s01-live-continuity.sh`.
   - Targeted mobile UI tests for capture/recall/sync with explicit note that selector discovery remains fragile if still true.
   - Web read-model contract checks via existing node tests.
   - Design artifact checks that confirm shared Bento primitives/tokens are actually used by the touched routes/views.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-screen mobile premium styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | The palette, spacing, radius, status tones, and shared containers already encode the design direction from `DESIGN_DIRECTION.md`. |
| Web shell/layout hierarchy | `web-companion/components/bento-shell.tsx` | Keeps page hero, aside, app frame, and navigation consistent across people/circles/detail without per-page layout drift. |
| Web card/pill/section patterns | `web-companion/components/bento-primitives.tsx` | Prevents bespoke markup/CSS forks and keeps tones and hierarchy coherent. |
| Continuity verification | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy existing end-to-end proof surface and already reports mobile/web phases separately. |
| Saved-person truth projection | `PeopleOrganizationViewModel.PersonDetailSnapshot` | S03 intentionally moved merge/source/history inspection to this projection surface; styling should follow it rather than query internals directly. |
| Draft trust presentation | `DraftReviewView` existing import-trust and match-trust sections | S03 already established the separation required by R021 and D047; S04 should refine presentation, not collapse these surfaces. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative style intent: warm editorial light theme, graphite dark theme, deep evergreen accent, restrained support color, one premium hero per screen, and avoidance of loud AI gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento tokens for palette, spacing, radius, field confidence, and status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared mobile card, section, badge, and field surface components; these are the right extension point for visual consistency.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already applies Bento hero + launcher sections; good reference for entry-card hierarchy and restrained accent use.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the densest M002 trust surface. It already separates identity, encounter context, import trust, match trust, diagnostics, and finalize state; S04 should preserve this semantic structure.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already contains the recovery row, recall field/filter chips, recent people, and recall results. This is the mobile surface most directly tied to the unresolved S01 relaunch proof.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merged history, membership controls, encounter timeline, merge outcome, and source continuity; strongest mobile example of S03 truth surfaced in Bento form.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already uses Bento sections to preserve failure visibility; should remain diagnostic-first, not “prettified” into a less honest state.
- `web-companion/app/globals.css` — authoritative web token layer. Notably mirrors the design doc palette and already defines halos, hero cards, muted editorial typography, pills, panels, timeline, and responsive layout.
- `web-companion/components/bento-shell.tsx` — reusable hero/shell/topbar structure. Reuse for any touched web route expansion.
- `web-companion/components/bento-primitives.tsx` — reusable section header, status card, metric card, list card, pill, panel, timeline primitives. This is the web equivalent of the iOS Bento shared layer.
- `web-companion/app/(app)/people/page.tsx` — web people overview uses the Bento shell and keeps sync/read-model context visible; good baseline for R019-supporting proof.
- `web-companion/app/(app)/people/[id]/page.tsx` — web person detail already surfaces timeline, source continuity, and circles from `getPersonDetail`; good proof target for S03→S04 assembly.
- `web-companion/app/(app)/circles/page.tsx` — companion circles route already shares the Bento shell and should be considered part of the touched milestone proof surface.

## Constraints

- **R024 is scoped to touched M002 surfaces, not the whole app.** Avoid expanding design work outside capture/review/people/detail/sync and the corresponding web companion routes.
- **Local-first remains non-negotiable.** S04 must not redesign flows in a way that implies account-first or server-required capture.
- **Failure visibility must remain explicit.** `SyncStatusView` and match/import diagnostics must stay legible and inspectable; do not replace them with aesthetic-only summaries.
- **Use one shared design language per platform.** Mobile should extend `BentoTheme`/`BentoCard`; web should extend `globals.css` + bento components. Avoid screen-local palettes and radii.
- **S01 continuity proof is intentionally narrow.** Live proof is authoritative for the contact/source-capture seam, not assumed full-entity live sync coverage.
- **UI proof remains partially fragile.** S01 and S03 both record that some `xcodebuild -only-testing` selectors can succeed with `Executed 0 tests`; milestone-close proof must call out which commands actually executed meaningful tests.
- **One known red path still exists unless fixed in S04.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is the remaining concrete iOS regression from S01.

## Common Pitfalls

- **Collapsing trust surfaces into one generic “review card”** — Keep import trust and match trust separate. S03 explicitly established this boundary in `DraftReviewView`, and collapsing it weakens both UX trust and testability.
- **Restyling via duplicated components** — Extending view-local `RoundedRectangle`/color stacks instead of shared Bento primitives will create drift fast. Make the primitive layer stronger instead.
- **Using web-only styling ideas that diverge from mobile semantics** — The design system should feel cross-surface coherent, not identical, and both implementations should map back to the same palette/hierarchy decisions.
- **Treating targeted xcodebuild green output as proof without checking execution** — The generated project still has selector/discovery quirks. Proof text and scripts should distinguish “green command” from “real executed coverage.”
- **Making sync screens feel healthier than they are** — `SyncStatusViewModel.failureSummary`, failure phase/code, retry count, and pending count are product trust surfaces. Styling should clarify them, not visually bury them.
- **Introducing heavy custom web client interactivity without need** — Current web routes are server-rendered, seam-oriented pages. Preserve their low-complexity shape and follow Next.js server-first patterns unless a true interaction requires client code.

## Open Risks

- The remaining relaunch recovery failure in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` may still block truthful milestone-close mobile proof if S04 doesn’t repair the recovery anchor.
- Because Bento is already partly applied, S04 could degrade into cosmetic churn unless it explicitly audits for system coverage: hero, section, card, pill, diagnostics, and detail hierarchy on every touched screen.
- Web and iOS token drift is possible: both platforms mirror the same palette today, but there is no single generated token source, so changes must be mirrored carefully.
- If S04 tries to prove R020 only through existing targeted `-only-testing` selectors, it may reproduce the same false-green ambiguity recorded in S01/S03.
- Person detail proof may miss merged-history truth if tests/assertions continue checking only name/event presence rather than `mergeOutcomeSummary` and `sourceCaptureSummaries` visibility.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research implication: implementation should target reusable Bento system coverage across mobile and web surfaces already touched by S01–S03, not ad hoc beautification.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports final assembled proof only; it should rely on the existing live seam and continuity script rather than refactoring backend selection again.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports milestone-close proof and caveat retirement/replacement. The main research issue is truthful proof strategy given selector fragility and the one remaining relaunch regression.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve and better present those trust surfaces during the Bento refresh.

## Skill Discovery

Installed skills directly relevant to this slice:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend / UI design | `frontend-design` | installed |
| Next.js / React performance | `vercel-react-best-practices` | installed |
| Motion / interaction review | `design-motion-principles` | installed |

Promising external skills discovered (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser testing | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright / browser testing | `microsoft/playwright-cli@playwright-cli` | available — install with `npx skills add microsoft/playwright-cli@playwright-cli` |

## Relevant Documentation / Library Guidance

### SwiftUI / design direction
- The repo’s `DESIGN_DIRECTION.md` is more important than external docs for visual choices. It explicitly prefers restraint, semantic hierarchy, one hero surface per screen, and limited accent use.
- The installed `frontend-design` skill is relevant as a **design-quality lens**, but the repo direction is intentionally calm and premium rather than maximalist. Apply that skill with restraint.

### Next.js / React
- The web companion is using App Router-style route files and shared server-side rendering seams, but remains low-complexity.
- The installed `vercel-react-best-practices` skill is relevant mainly for:
  - preserving server-first rendering,
  - avoiding unnecessary client components,
  - parallelizing independent reads (`Promise.all`) as already done in `people/page.tsx` and `circles/page.tsx`,
  - keeping serialization light and avoiding cosmetic complexity that bloats the route.

## Proof and Verification Surfaces to Reuse

### Mobile UI proof
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - `testQuickAddReviewBlocksFinalizeUntilRequirementsPass` is a real executed proof surface for review/finalize and saved detail.
  - `testFixtureScanReviewRecoversDraftStateAfterRelaunch` is the remaining high-value regression to fix or explicitly replace.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - Exercises recent people, recall query, result navigation, filter behavior, and empty-state diagnostics.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - Exercises local-only, healthy, and attention-needed sync states and verifies failure labels/button presence.

### Web proof
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - Still the main contract proof for authenticated recent people, circles, person detail, search, and failure diagnostics.
- `web-companion/src/__tests__/people-live-continuity.test.js`
  - Strongest proof that hosted runtime selection remains explicit and does not silently fall back.
- `web-companion/package.json`
  - `npm test` and `npm run test:e2e` both map through `scripts/run-tests.mjs`; do not invent browser-harness-only proof if repo truth remains node tests.

### Integration proof
- `scripts/verify-s01-live-continuity.sh`
  - Highest-signal assembled proof because it reports mobile live backend contract, web live continuity integration, and smoke separately.

## Suggested S04 Execution Checklist

1. Audit touched mobile and web surfaces against the existing Bento system.
2. Consolidate any screen-local styling into shared Bento primitives/tokens first.
3. Ensure every touched screen has:
   - one clear hero,
   - semantic sections,
   - consistent pills/badges,
   - restrained accent usage,
   - visible diagnostic/failure surfaces.
4. Repair or explicitly replace the remaining relaunch UI-proof gap.
5. Close with milestone-level proof that combines:
   - hosted continuity script,
   - mobile UI execution for capture/recall/sync,
   - web contract/live continuity tests,
   - truthful note on any remaining selector caveat if still unresolved.

## Sources

- Bento visual direction, palette, and product tone (source: `DESIGN_DIRECTION.md`)
- Shared iOS token/component system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched surfaces for S04 (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Saved-detail and recall projection boundary (source: `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`)
- Sync failure/health projection boundary (source: `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`)
- Existing mobile UI proof and remaining relaunch gap (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Shared web Bento system (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web touched routes and continuity proof surfaces (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`, `scripts/verify-s01-live-continuity.sh`)
- Skill discovery queries used: `SwiftUI`, `Next.js`, `Playwright`
