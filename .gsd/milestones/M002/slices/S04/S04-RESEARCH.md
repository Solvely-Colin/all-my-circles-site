# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The codebase is already partially shifted into the Bento direction on both iOS and web: SwiftUI now has a shared `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoConfidenceBadge`, while the web companion has a parallel shell and primitive layer in `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, and `web-companion/app/globals.css`. The touched M002 mobile screens (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, plus `CirclesHomeView`) already compose against those primitives instead of older ad hoc styling. Likewise, the relevant web routes already render through the Bento shell and stay on the existing session/read-model seams.

The main S04 risk is therefore **not lack of a design system**, but ensuring the milestone-close proof remains truthful while the product claims a premium assembled refresh. The strongest implementation path is to treat S04 as a **composition + proof-hardening slice**: preserve the authoritative S01–S03 truth surfaces (hosted continuity script, imported-source UI tests, person-detail projection tests, and web continuity tests), avoid inventing new screenshot-only or selector-only proof, and document clearly that the remaining relaunch regression and `-only-testing` 0-executed selector quirk still constrain R020 closeout. The visual work must remain subordinate to those verified seams.

## Recommendation

Take the existing Bento foundation as the implementation baseline and focus S04 execution on three things:

1. **Preserve the already-established data and diagnostic seams** while restyling touched screens. On iOS that means `CaptureFlowViewModel`, `RelationshipMemoryStore`, and `PeopleOrganizationViewModel.PersonDetailSnapshot` remain authoritative; on web that means all routes continue reading through `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `getPersonDetail`, and the live adapter seam in `web-companion/lib/data/live-people.ts`.
2. **Use existing semantic test hooks as the proof boundary.** The most trustworthy proof surfaces today are `bash scripts/verify-s01-live-continuity.sh`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`, `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`, and the Node-based web continuity tests wired through `web-companion/scripts/run-tests.mjs`.
3. **Be explicit that S04 advances R024 and milestone assembly, but does not silently retire the remaining R020 caveat.** S01’s unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` failure and the generated-project `-only-testing` selector/discovery quirk are still real risks to truthful “stable full-surface verification” claims.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens and cards | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`, `web-companion/app/globals.css`, `components/bento-*.tsx` | The design token hierarchy already mirrors `DESIGN_DIRECTION.md`; expanding it is safer than restyling screens independently. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the highest-signal, phase-separated proof surface and already localizes mobile/web/smoke failures. |
| Review trust and merge diagnostics | `DraftReviewView` + persisted `ContactDraft.matchCandidates` / `matchDecision` / `matchAttentionState` | S03 established this as the real truth surface; replacing it with view-local logic would regress trust and observability. |
| Web “E2E” continuity execution | `web-companion/scripts/run-tests.mjs` with `npm test` / `npm run test:e2e` | The repo’s truthful executable surface is Node tests, not a browser harness. S04 should preserve that contract instead of inventing Playwright-style proof. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual guidance: warm editorial paper light theme, graphite dark theme, restrained evergreen accent, one hero moment per screen, low-noise pills, and premium hierarchy over flashy gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical SwiftUI color, spacing, radius, confidence, and status-tone tokens. Reuse rather than introduce new local colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical SwiftUI card/section/field primitives. This is the main composition unit for S04 mobile work.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — already migrated onto Bento primitives; use it as the pattern for status/attention presentation.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — field-level confidence styling already centralized here. Reuse this for any remaining form-like review fields.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already implements the “one hero + calm launcher grid” pattern S04 wants across touched surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important mobile S04 surface. It already preserves the S03 contract: separate identity, encounter, import trust, match trust, diagnostics, and finalize sections, with stable IDs like `draftSourceProvenanceValue`, `draftMatchSectionTitle`, `draftMatchGuidanceText`, `draftMatchCandidateCard_*`, and `draftFinalizeButton`.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already expresses recovery, recall, recent people, and search results through Bento sections while preserving identifiers like `recoveredDraftRow`, `peopleRecallQueryField`, and `peopleRecallResultRow_*`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative mobile detail surface for merge/source continuity. It projects `PersonDetailSnapshot` data rather than introspecting store internals directly and preserves key IDs such as `personDetailMergeOutcome`, `personDetailSourceKind_*`, and `personDetailEncounterRow_*`.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — shows the intended sync hero + detail + failure summary + retry treatment using persisted sync diagnostics.
- `web-companion/app/globals.css` — already contains the shared web token layer: paper/elevated/subtle backgrounds, support/warm/primary accents, hero card styling, shell halos, and primitive classes.
- `web-companion/components/bento-shell.tsx` — root app frame and page shell. This is the right place for cross-route brand/system consistency.
- `web-companion/components/bento-primitives.tsx` — reusable section, status, metric, list, pill, panel, and timeline primitives for companion routes.
- `web-companion/app/(app)/people/page.tsx` — refreshed overview route that remains on `getRecentPeople`, `getSyncPanel`, and `searchPeople` instead of bypassing the seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — refreshed person detail route that remains on `getPersonDetail` and surfaces merged identity, timeline, and source continuity through the existing read-model contract.
- `web-companion/app/(app)/circles/page.tsx` — refreshed circles route that preserves `getCircles` + `getSyncPanel` and reinforces the “same product across surfaces” goal.
- `web-companion/package.json` — note that `lint` is currently a test-runner alias, not a real static linter. Research and closeout notes should describe it truthfully.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — stable web contract proof for authenticated people/sync/circles/detail/search composition.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative live runtime failure/success proof for structured web continuity errors and live read behavior.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — best executing mobile UI proof for S04-touched review surfaces, including provenance, diagnostics, encounter blockers, and ambiguous-match decisions.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — best proof that person detail, merged history, and source continuity remain correct beneath the refreshed UI.

## Constraints

- **R024 is the direct owning requirement.** S04 must materially show the Bento-guided premium refresh on the actual touched M002 surfaces, not just document it.
- **S04 supports R019, R020, and R021 but does not own their original implementation seams.** Research and closeout must respect those slice boundaries.
- **The local-first truth boundary remains non-negotiable.** Nothing in the visual refresh should imply backend-required first use or bypass persisted local draft/review flows.
- **Do not replace proven runtime seams with styling-only abstractions.** Mobile truth still lives in `RelationshipMemoryStore`, `CaptureFlowViewModel`, and `PeopleOrganizationViewModel`; web truth still lives in the authenticated read-model and live adapter seam.
- **Preserve stable accessibility identifiers.** The S02/S03 UI and projection proofs depend on explicit hooks already present in `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`.
- **The generated-project Xcode selector quirk remains a known limitation.** Any green `-only-testing` run that reports `Executed 0 tests` is not sufficient standalone proof.
- **The web companion’s truthful proof surface is Node tests, not Playwright/browser E2E.** This was established in S01 and must remain explicit.
- **Do not overclaim lint/build quality on web.** `npm run lint` currently delegates to the test runner, so closeout text should not describe it as a conventional static lint pass.

## Common Pitfalls

- **Overstating R020 closure** — S01 explicitly records that `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still red and the class-path selector shape can false-green with `Executed 0 tests`. S04 should not imply these are retired unless a real execution run proves it.
- **Re-deriving trust state in views** — S03 moved matching authority into `RelationshipMemoryStore` and persisted `ContactDraft` state. Any S04 UI change should read that state, not reconstruct matching heuristics visually.
- **Breaking IDs while polishing layout** — `AdditionalIngestionSourcesUITests` depends on exact identifiers like `draftSourceProvenanceTitle`, `draftSourceGuidanceText`, `draftMatchKeepSeparateAction`, and `draftFinalizeButton`. Design work must preserve them.
- **Treating web pages as marketing shells instead of read-model projections** — the refreshed web routes must continue rendering actual continuity/search/detail data from the existing seam, not drift into dummy visual content.
- **Adding too many colored accents/pills** — `DESIGN_DIRECTION.md` explicitly warns against neon-heavy or pill-saturated interfaces. The current Bento implementation generally follows this restraint and should continue to.
- **Assuming `lint` means style/type/static analysis** — in this repo it is just another Node test entrypoint. Phrase verification accordingly.

## Open Risks

- The largest remaining milestone-close quality risk is still **truthful UI-proof coverage**: S04 can assemble a premium experience while R020 remains only partially retired if the relaunch regression and selector quirk persist.
- The current Bento system exists, but it could still devolve into **screen-by-screen inconsistency** if future tweaks bypass `BentoTheme` / web globals and introduce local styling exceptions.
- Web verification risk remains **naming-contract fragile** because `people-live-continuity.integration.tsx` is mapped through the runner to `people-live-continuity.test.js`; future agents can misread this as missing-file confusion if artifacts do not document it clearly.
- The product can still fail the milestone’s “premium cross-surface feel” bar if the implementation keeps the token layer but misses **copy restraint, hero hierarchy, and dark/light consistency** during human/UAT review.

## Active Requirements Targeted by This Slice

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove the touched mobile and web surfaces materially follow the Bento direction already encoded in `DESIGN_DIRECTION.md` and the shared token/primitives layers.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 support work is milestone assembly and proof preservation: all refreshed mobile/web surfaces must stay on the real hosted continuity seam established in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 support work is honest proof composition. The slice should use executing proof where available, preserve test hooks, and explicitly document what still remains unresolved.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 supports this by preserving and visually clarifying the S03 trust surfaces without flattening or obscuring them.

## Skill Discovery

Installed and directly relevant skills already available in this environment:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend/web UI system work | `frontend-design` | installed |
| Motion/interaction review | `design-motion-principles` | installed |
| React / Next.js performance patterns | `vercel-react-best-practices` | installed |

Promising external skills discovered but **not installed**:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser testing (lower relevance here because repo proof is Node-based) | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Bento design should be restrained, premium, calm, and tokenized rather than neon-heavy or flashy (source: `DESIGN_DIRECTION.md`)
- SwiftUI already has a shared Bento token/primitives layer with semantic status and confidence styling (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Touched mobile M002 surfaces are already composed around Bento cards/sections and preserve stable trust/diagnostic IDs (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web already has a parallel Bento shell/primitives/global token system and refreshed people/detail/circles routes (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- The truthful S04 proof boundary remains the hosted continuity script plus executing mobile/web contract tests; Node tests power the web “E2E” command (source: `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`, `web-companion/package.json`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`)
- S04 planning already encodes the correct assembly boundary: style touched surfaces through shared Bento primitives while explicitly retaining the unresolved relaunch regression and selector caveat (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`, `.gsd/milestones/M002/slices/S04/tasks/T01-PLAN.md`, `.gsd/milestones/M002/slices/S04/tasks/T02-PLAN.md`, `.gsd/milestones/M002/slices/S04/tasks/T03-PLAN.md`, `.gsd/milestones/M002/slices/S04/tasks/T04-PLAN.md`, `.gsd/milestones/M002/slices/S04/tasks/T05-PLAN.md`)