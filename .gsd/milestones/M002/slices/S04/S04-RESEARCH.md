# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** and supports **R019**, **R020**, and **R021**. The codebase already contains the core Bento foundation and most of the touched mobile and web surfaces have been moved onto that system. The highest-value research conclusion is that S04 should be treated as an **assembly-and-proof slice**, not a greenfield design slice: the main implementation seams already exist in shared SwiftUI tokens/primitives (`AllMyCircles/Features/Shared/Bento/`) and shared web shell/primitives (`web-companion/components/`, `web-companion/app/globals.css`). The remaining work is therefore mostly about proving coherence, guarding truth surfaces, and closing milestone-level evidence around the refreshed experience.

The biggest delivery risk is not “can we style these screens?” but “can we prove the refresh did not damage the previously validated continuity, import, matching, and diagnostics seams?” S02/S03 established durable truth surfaces for import trust, match trust, merge continuity, and saved-memory detail. S04 must keep those exact surfaces authoritative while making them feel premium. That means hero/status composition, calmer hierarchy, and shared tokens are good; replacing data seams, changing identifiers, or hiding blockers behind decorative UI is not.

## Recommendation

Take an **evidence-first finish pass**:

1. Treat the existing Bento theme and companion shell as the canonical foundation.
2. Verify every touched screen still surfaces the S02/S03 contract exactly where proof depends on it.
3. Use milestone-close verification to prove both **visual cohesion** and **runtime continuity preservation**, with explicit written caveats where targeted `xcodebuild -only-testing` commands still report false-green `Executed 0 tests`.
4. Frame the slice closeout around “assembled M002 product quality” rather than isolated screen beautification.

Concretely, S04 execution should bias toward:
- preserving existing accessibility identifiers and diagnostics text,
- keeping import trust and match trust visually separate in `DraftReviewView`,
- proving web routes still read through `web-companion/lib/data/people.ts` / `live-people.ts`,
- using the already-added shared tokens/components instead of one-off styling,
- and finishing with truthful integrated proof rather than selector-only success output.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owning slice.
  - Research target: confirm the touched mobile and web surfaces now share one restrained Bento system and identify where proof must show that this is more than cosmetic churn.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must not bypass the hosted continuity seams introduced in S01.
  - Web refresh work must remain on `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts`.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 milestone proof must be careful about the still-fragile targeted Xcode selectors.
  - It should favor truthful executed proof surfaces and explicitly record any remaining selector caveat.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 must preserve the S03 review structure: import trust, match trust, diagnostics, and finalize readiness remain distinct and inspectable.

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical SwiftUI Bento token set. Mirrors `DESIGN_DIRECTION.md` closely: warm paper canvas, elevated surfaces, graphite ink, evergreen accent, support blue, warm warning, restrained semantic colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI primitives for hero cards, sections, confidence badges, and field surfaces. Reuse this instead of local fills/borders.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already composed around a single hero moment plus calmer launcher cards. Good reference for “one premium moment per screen.”
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most sensitive S04 screen. It already preserves the S03 trust-surface separation: identity, encounter context, capture source/import trust, possible matches/match trust, diagnostics, and finalize.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — demonstrates how blocker/failure semantics can move onto Bento styling without losing accessibility hooks like `draftReviewStatusTitle`, `validationStatusCard`, and `draftProcessingErrorCard`.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — shows the token-driven field treatment pattern that should remain consistent anywhere confidence is surfaced.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses a hero card, recovery section, recall section, recent/results grouping, and preserved identifiers such as `recoveredDraftRow`, `peopleRecallQueryField`, `recentPeopleSectionHeader`, and `peopleRecallResultsHeader`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative mobile detail surface for merged history, source continuity, and memberships. It preserves identifiers like `personDetailMergeOutcome`, `personDetailSourceCaptureRow_*`, and `personDetailEvent`.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync attention surface with Bento treatment while preserving the important diagnostics anchors: `syncStatusBadge`, `syncFailureCodeLabel`, `syncFailureSummaryLabel`, `syncRetryButton`.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — circles screen already refreshed into the shared Bento system and still projects persisted circle summary/member-count truth.
- `web-companion/app/globals.css` — authoritative web token hierarchy. Strong evidence that the web side is not page-local styling anymore.
- `web-companion/components/bento-shell.tsx` — shared app frame and premium shell; keeps the route refresh centralized.
- `web-companion/components/bento-primitives.tsx` — reusable web status/metric/list/timeline primitives. Use these to judge whether routes are truly on shared composition.
- `web-companion/app/(app)/people/page.tsx` — still reads through `getRecentPeople`, `getSyncPanel`, and `searchPeople`; styling sits on top of the established seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — still reads through `getPersonDetail`; good proof that the design refresh did not invent a web-only detail model.
- `web-companion/app/(app)/circles/page.tsx` — still reads through `getCircles` and `getSyncPanel`; preserves continuity/session seam.
- `web-companion/app/layout.tsx` — global CSS is loaded once at the root and the shared frame wraps all app routes.
- `web-companion/lib/data/people.ts` — authoritative seed/live selection seam. Any S04 route work must continue to route through this file.
- `web-companion/lib/data/live-people.ts` — authoritative structured live continuity error surface. S04 must not replace or hide these errors with styling-only empty states.

## Constraints

- **Local-first remains mandatory.** From milestone context and prior decisions, visual refresh work cannot turn backend availability into a prerequisite for first useful capture.
- **Do not bypass established seams.** Web pages must stay on `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts`; mobile UI must continue projecting `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, and `SyncStatusViewModel` truth surfaces.
- **R024 is scoped to touched M002 surfaces only.** This is not a whole-app redesign; it is a coherent Bento refresh across the mobile/web flows materially touched by M002.
- **One hero/status moment per screen.** Both `DESIGN_DIRECTION.md` and S04 task plans reinforce restraint: premium hierarchy, not many competing highlighted cards.
- **Import trust and match trust must stay separate.** This is a hard behavioral and proof constraint from S03, not just a visual preference.
- **Saved detail projections remain authoritative.** `PersonDetailView` and `PeopleOrganizationViewModel.PersonDetailSnapshot` are the proper truth surfaces for merged-history inspection.
- **Sync attention state must remain obvious.** `SyncStatusView` and web sync panels must preserve failure visibility rather than smoothing it away.
- **Targeted Xcode selectors remain fragile.** S01 and S03 both recorded that some `-only-testing` commands can report success with `Executed 0 tests`; S04 proof must distinguish true executed proof from selector quirks.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `web-companion/app/globals.css` | Already mirrors the approved design direction; prevents palette drift between mobile and web. |
| SwiftUI premium card/section treatments | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Keeps hierarchy, spacing, border, and emphasis consistent across screens. |
| Web shell and layout composition | `web-companion/components/bento-shell.tsx` | Ensures the companion feels like one product and avoids route-local chrome duplication. |
| Web metrics/status/list cards | `web-companion/components/bento-primitives.tsx` | Preserves consistent hierarchy and keeps page refreshes from turning into one-off markup patterns. |
| Import trust / match trust review model | `DraftReviewView` + persisted `ContactDraft` state from S03 | This is already the validated review contract; replacing it would risk R021 and R008 regressions. |
| Person-detail merge/source truth surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView` | Avoids UI-local recomputation and preserves S03’s authoritative saved-memory model. |
| Web continuity selection | `web-companion/lib/data/people.ts` + `live-people.ts` | Keeps S04 compliant with S01’s real backend continuity seam and structured error handling. |

## Key Technologies and Skill Discovery

Directly relevant technologies for this slice:
- **SwiftUI**
- **SwiftData**
- **Next.js App Router / React server components style route composition**
- **Node.js test/runtime seam for the web companion**
- Installed project-relevant skills already available: `frontend-design`, `building-components`, `design-motion-principles`, `swiftui`, `vercel-react-best-practices`

### Installed/available skills already relevant
- **Installed:** `swiftui` — directly relevant for mobile SwiftUI surfaces.
- **Installed:** `frontend-design` — directly relevant for premium Bento hierarchy and non-generic UI execution.
- **Installed:** `building-components` — directly relevant for token/primitives/system reuse.
- **Installed:** `vercel-react-best-practices` — relevant for React/Next.js route composition and avoiding anti-patterns on companion pages.

### Promising external skills discovered (not installed)

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| SwiftData | `twostraws/swiftdata-agent-skill@swiftdata-pro` | available — install with `npx skills add twostraws/swiftdata-agent-skill@swiftdata-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Node.js | `wshobson/agents@nodejs-backend-patterns` | available — install with `npx skills add wshobson/agents@nodejs-backend-patterns` |

## Implementation Constraints and Proof Implications by Requirement

### R024 — Bento-guided premium UI refresh for M002 surfaces

What is already true:
- Mobile has shared Bento tokens/primitives and refreshed capture, review, people, person-detail, circles, and sync screens.
- Web has a shared Bento shell, global token CSS, and refreshed people/detail/circles routes.

What still needs proof:
- The refreshed mobile and web surfaces must be shown as one coherent product system, not just separately restyled views.
- The refreshed surfaces must be tied to the actual M002 workflows: import entry, review, matching, saved detail, sync, web continuity.
- Evidence should explicitly show “one hero/status moment per screen” and restrained premium hierarchy consistent with `DESIGN_DIRECTION.md`.

Practical constraint:
- Avoid further local styling forks. If a screen still needs adjustment, fix the shared Bento primitive or token layer when possible.

### R019 — Production-ready backend continuity

Relevant S04 risk:
- Web route refresh could accidentally bypass `people.ts`/`live-people.ts` and hardcode seed or route-local read logic.

Evidence to preserve:
- `PeoplePage` still calls `getRecentPeople`, `getSyncPanel`, `searchPeople`.
- `PersonDetailPage` still calls `getPersonDetail`.
- `CirclesPage` still calls `getCircles` and `getSyncPanel`.
- `people.ts` still selects between seed and live runtime using the S01 seam.
- `live-people.ts` still exposes structured errors like `sync.live.config_missing` and `sync.live.continuity_unavailable`.

### R020 — Stable full-surface verification for capture, recall, and sync

Research finding:
- The web side has relatively strong proof surfaces: node tests plus `npm run test:e2e -- live-continuity` are truthful in this repo.
- The mobile side remains more fragile because targeted selectors can still false-green.

Implication for S04:
- Milestone-close proof should explicitly identify which iOS commands executed real tests and which selector shapes remain suspect.
- Prefer broad but truthful commands over narrow selectors if the narrow selectors are known to return `Executed 0 tests`.
- The still-unresolved S01 relaunch regression remains relevant context if S04 tries to claim milestone-level full-surface proof.

### R021 — Higher-quality capture review, enrichment, and draft confidence handling

Research finding:
- `DraftReviewView` is already structured correctly for R021 support: separate import trust, match trust, diagnostics, and finalize.
- `ValidationStatusCard` and `ConfidenceFieldRow` are already on the shared Bento system.

Implication for S04:
- Do not collapse sections for aesthetic simplicity.
- Maintain stable identifiers like `draftSourceProvenanceTitle`, `draftMatchSectionTitle`, `draftMatchGuidanceText`, `draftFinalizeButton`, and blocker text.
- Keep status and confidence semantics legible in both styling and copy.

## Common Pitfalls

- **Collapsing trust surfaces into one “review summary” card** — Avoid this. S03 explicitly separated import trust and match trust for both user trust and deterministic UI verification.
- **Breaking accessibility identifiers during visual cleanup** — Many M002 proofs depend on stable hooks such as `draftFinalizeButton`, `recoveredDraftRow`, `personDetailMergeOutcome`, and `syncFailureCodeLabel`.
- **Hiding blockers behind visual subtlety** — Premium does not mean faint. Validation blockers, ambiguous-match guidance, and sync failure summaries must remain obvious.
- **Adding too many highlighted cards** — `DESIGN_DIRECTION.md` and T03 require restraint. One hero/status moment per screen is the intended composition rule.
- **Using route-local styling on web instead of shared primitives** — This weakens the claim that the companion follows one Bento system.
- **Mistaking `npm run test:e2e` for browser E2E** — Per S01, this repo’s truthful executable web proof surfaces are node tests routed through the existing runner.
- **Trusting all targeted `xcodebuild -only-testing` output equally** — Some selector shapes still return false-green `Executed 0 tests`; milestone proof must call this out.

## Open Risks

- **Milestone proof may overclaim R020 closure.** S01 and S03 both documented ongoing selector/discovery issues and one unresolved relaunch UI regression; S04 should not write past that evidence.
- **The refreshed UI could still be judged as “cosmetic churn” if proof lacks before/after rationale tied to real touched workflows.** Use the actual touched flows as the narrative: capture launcher, draft review, people recall, person detail, sync, web companion.
- **The web companion could appear visually aligned while silently drifting from the continuity seam.** Route-level reads should be checked carefully in closeout.
- **Future tweaks to `DraftReviewView` remain high risk.** It is the densest combination of visual hierarchy plus durable truth surfaces in the slice.

## Suggested Closeout Evidence for S04

To make S04 research actionable, the final slice proof should likely include:

1. **Code evidence** that all touched surfaces consume shared Bento tokens/primitives rather than one-off styling.
2. **Mobile test evidence** from the executing suites named in T03, while explicitly noting any selector-discovery caveats that remain.
3. **Web proof evidence** from:
   - `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
   - `cd web-companion && npm run test:e2e -- live-continuity`
   - `cd web-companion && npm run lint`
4. **Milestone integration evidence** that re-runs `bash scripts/verify-s01-live-continuity.sh` so the assembled M002 refresh is proven not to regress hosted continuity.
5. **A truthful written caveat** if the unresolved S01 relaunch-state UI regression or `Executed 0 tests` selector quirk still exists at milestone close.

## Sources

- M002 roadmap/context/requirements/decisions and S01–S03 summaries (preloaded milestone context)
- `DESIGN_DIRECTION.md` — palette, restraint, and composition rules for Bento direction
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift`
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
- `web-companion/app/globals.css`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/layout.tsx`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/lib/data/people.ts`
- `web-companion/lib/data/live-people.ts`
- `web-companion/src/__tests__/people-live-continuity.test.js`
- `~/.gsd/agent/extensions/gsd/templates/research.md`
- Installed skills reviewed: `frontend-design`, `building-components`, `design-motion-principles`
- Skill discovery commands run:
  - `npx skills find "SwiftUI"`
  - `npx skills find "Next.js"`
  - `npx skills find "Node.js"`
  - `npx skills find "SwiftData"`
