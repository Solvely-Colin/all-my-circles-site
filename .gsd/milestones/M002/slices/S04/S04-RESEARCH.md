# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The codebase already contains a meaningful Bento foundation on both platforms: SwiftUI has `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and Bento-driven compositions across the touched mobile screens, while the web companion already has a parallel `bento-shell`, `bento-primitives`, and a shared tokenized stylesheet in `web-companion/app/globals.css`. That means S04 should not invent a second design system. Its real job is to **tighten, extend, and verify** the existing Bento system across the exact milestone-touched flows while preserving the truth surfaces created in S01-S03.

The highest product risk is not “how to make it look Bento,” but **how to avoid breaking proof while refreshing presentation**. The mobile and web surfaces already expose durable identifiers and read-model seams that the verification story depends on: `DraftReviewView` preserves separate import-trust and match-trust sections, `PersonDetailView` exposes saved encounter/source/merge continuity, `SyncStatusView` surfaces diagnosable failure state, and the web companion stays routed through `getRecentPeople`, `getPersonDetail`, `getCircles`, `getSyncPanel`, and `live-people.ts`. S04 should preserve those seams and focus verification on them. The standing milestone risk remains R020: targeted `xcodebuild -only-testing` can still be misleading, and the known capture relaunch / UI selector issues must remain explicit unless directly retired by executed proof.

## Recommendation

Take a **preserve-the-seams, finish-the-system** approach:

1. Treat the current Bento tokens/components as the authoritative base on both iOS and web.
2. Limit design work to the milestone-touched surfaces named in the plan: mobile capture/review/people/person detail/circles/sync and web people/detail/circles/app shell.
3. Preserve every existing accessibility identifier and semantic verification hook that S01-S03 established.
4. Use milestone-close proof that leans on the trustworthy executed surfaces:
   - `bash scripts/verify-s01-live-continuity.sh`
   - mobile tests that actually execute against import/review/detail flows
   - web node-based continuity tests and lint contract
5. Keep R020 caveat language explicit unless the relaunch regression and selector-discovery quirk are actually retired by execution.

This slice should be framed as **assembly and proof hardening around an existing design system**, not a greenfield redesign.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium visual language on iOS | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` | Already matches `DESIGN_DIRECTION.md` palette and is reused by touched SwiftUI screens. |
| Shared premium visual language on web | `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx` | Already mirrors the Bento palette, spacing, hero shell, cards, pills, and timeline/list primitives. |
| Imported-source trust presentation | `DraftReviewView.swift` source section and stable IDs like `draftSourceGuidanceText` | S02/S03 already proved provenance/confidence/diagnostic behavior here. |
| Match-review trust presentation | `DraftReviewView.swift` match section and IDs like `draftMatchSectionTitle` | S03 already established separate match-trust UI and decision surfaces. |
| Saved merged-history inspection | `PersonDetailView.swift` + `PeopleOrganizationViewModel.PersonDetailSnapshot` | S03 made this the truthful saved-memory inspection surface; do not replace with flattened summary UI. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Most trustworthy phase-separated milestone proof surface for real mobile/backend/web continuity. |
| Web continuity/runtime seam | `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` | Keeps S04 on the proven read-model/live adapter boundary instead of introducing page-local data logic. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — canonical visual target: warm editorial paper in light mode, graphite/emerald in dark mode, one premium hero per screen, restrained accents, and “less color, more structure.”
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI palette/spacing/radius/confidence/status tokens. It already encodes the exact light/dark palette from the design direction.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable SwiftUI primitives: hero-capable cards, sections, field surfaces, and confidence badges. Reuse instead of creating screen-local containers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — good example of Bento hero + launcher sections. Preserve identifiers like `quickAddEntryLink`, `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, `phoneContactsEntryLink`, and `reviewCurrentDraftLink`.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most critical S04 mobile surface. It already separates:
  - identity
  - encounter context
  - capture source / import trust
  - possible existing matches / match trust
  - diagnostics
  - finalize readiness
  This is the clearest example of a truthful trust-surface composition that S04 must preserve.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — existing People surface with hero, recovery, recall, recent/results/empty states. It contains important proof hooks like `recoveredDraftRow`, `peopleRecallQueryField`, `recentPeopleSectionHeader`, and `peopleRecallResultsHeader`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory detail surface for encounter/source/merge continuity. This should remain the basis for S04 proof around S03 outputs.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already shows a Bento hero, sync details, failure details, and retry action. Preserve `syncStatusBadge`, `syncAccountModeLabel`, `syncPendingCountLabel`, `syncFailurePhaseLabel`, `syncFailureCodeLabel`, and `syncRetryButton`.
- `web-companion/app/globals.css` — shared web tokens and shell styles. Important because it already mirrors the design-direction palette, uses editorial display typography, restrained halos, glassy cards, and semantic status classes (`amc-pill--*`, `amc-panel--*`).
- `web-companion/components/bento-shell.tsx` — app frame and hero-shell composition for the companion. Reuse for all relevant web routes.
- `web-companion/components/bento-primitives.tsx` — section headers, status cards, metric cards, pills, panels, list cards, and timeline primitives. Extend only if a touched route cannot be expressed by the current primitives.
- `web-companion/app/(app)/people/page.tsx` — proof-friendly example of a refreshed route that still reads through `getRecentPeople`, `getSyncPanel`, and `searchPeople`.
- `web-companion/app/(app)/people/[id]/page.tsx` — web detail route that preserves merged identity, timeline grouping, source continuity, and circle presence via the established detail seam.
- `web-companion/app/(app)/circles/page.tsx` — companion route already aligned to the Bento shell while preserving `getCircles` and `getSyncPanel` data seams.
- `web-companion/package.json` — confirms the repo’s “e2e” contract is actually the node test runner, not a browser harness. This matters for honest milestone proof.
- `scripts/verify-s01-live-continuity.sh` — authoritative proof command with phase-level mobile/web/smoke reporting. Use as first-class S04 verification, not just a regression afterthought.

## Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary S04 requirement.
  - Research implication: success depends on coherent token reuse, touched-surface consistency, and visible premium hierarchy across both mobile and web.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 does not re-implement live continuity, but it must not break the hosted path or its diagnostics. Continue verifying via `scripts/verify-s01-live-continuity.sh`.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports this requirement by preserving proof surfaces and documenting caveats honestly. It should not overclaim green status while the known relaunch / selector issues remain.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S03 validated the behavior; S04 must preserve and better present those trust surfaces without collapsing them into cosmetic summaries.

## Constraints

- **Do not replace the current design system** — Bento tokens/primitives already exist on both platforms; S04 should extend and normalize them.
- **Do not hide diagnostics behind visual polish** — import diagnostics, match attention, sync failure codes, retry state, and source continuity must remain inspectable.
- **Do not break stable IDs** — mobile UI tests rely on identifiers such as `draftSourceGuidanceText`, `draftMatchSectionTitle`, `recoveredDraftRow`, `syncStatusBadge`, `recentPersonRow_*`, and more.
- **Do not bypass existing data seams** — web pages must continue to read through `protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getCircles`, `getSyncPanel`, and `live-people.ts` instead of page-local data fetch inventions.
- **Keep local-first behavior intact** — per milestone context and decisions, backend availability cannot become a prerequisite for first useful capture.
- **Use the repo’s truthful test reality** — `npm run test:e2e` maps to the node runner, not browser automation; do not create fake browser proof just to satisfy plan wording.
- **Preserve the S03 truth model** — `RelationshipMemoryStore` owns matching/finalization; `PeopleOrganizationViewModel.PersonDetailSnapshot` owns saved-detail projection. S04 should style these outputs, not re-derive them in views.

## Common Pitfalls

- **Collapsing trust surfaces into one pretty summary card** — Avoid this. `DraftReviewView` intentionally separates import trust from match trust from finalize readiness; preserve that structure.
- **Restyling by screen instead of by primitive** — If a visual change is needed in several touched screens, make it in `BentoTheme`, `BentoCard`, `bento-shell`, or `bento-primitives` first.
- **Breaking accessibility identifiers during layout cleanup** — Many milestone proofs are attached to specific identifiers; renaming or removing them can create false regressions.
- **Assuming green `xcodebuild -only-testing` means executed proof** — S01 and S03 explicitly warn that some selector shapes can return success with `Executed 0 tests`.
- **Adding web-only view logic that bypasses the read-model seam** — This would weaken continuity proof and make S04 feel complete while actually regressing R019 trust.
- **Using too many tone variations or hero moments** — `DESIGN_DIRECTION.md` is explicit: one hero per screen, restrained accents, fewer pills, calm hierarchy.

## Open Risks

- **R020 remains the biggest milestone-close risk** — the relaunch recovery regression and `-only-testing` selector quirk are still live concerns unless directly retired.
- **Visual assembly could drift between platforms** — SwiftUI and web already have parallel Bento foundations, but without discipline they can diverge in spacing, emphasis, or status treatment.
- **Proof surfaces are tightly coupled to current identifiers** — even beneficial layout refactors can silently break executing UI tests.
- **Companion routes can accidentally become “styled snapshots”** — if any touched web page drifts away from the established data seam, the UI may look polished while continuity proof weakens.
- **Hero/status overuse** — several touched screens already have hero cards; over-accenting more than one surface per screen would conflict with the design direction and reduce the premium feel.

## Verification Implications for S04

Most trustworthy verification stack for this slice:

1. **Hosted continuity regression**
   - `bash scripts/verify-s01-live-continuity.sh`
   - Why: phase-separated, already proven, real hosted continuity path.

2. **Mobile review/detail/import proof**
   - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
   - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
   - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
   - Caveat: some targeted selector shapes remain untrustworthy; use commands that actually execute and document when they do not.

3. **Mobile saved-detail/state projection proof**
   - `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
   - `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`
   - `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`

4. **Web continuity + route contract proof**
   - `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
   - `cd web-companion && npm run test:e2e -- live-continuity`
   - `cd web-companion && npm run lint`

5. **Human/UAT proof for R024**
   - visually confirm one coherent Bento hierarchy across:
     - mobile Capture
     - mobile Review Draft
     - mobile People / Person Detail / Circles / Sync
     - web People / Person Detail / Circles
   - confirm single hero/status moment per screen, restrained accent usage, and preserved trust sections.

## Skills Discovered

Installed skills already relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| Frontend / product UI design | `frontend-design` | installed |
| SwiftUI | `swiftui` | installed |
| Playwright / UI automation tooling | `playwright-dev` | installed |

Promising external skills discovered (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js general best practices | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright testing | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright CLI workflow | `microsoft/playwright-cli@playwright-cli` | available — `npx skills add microsoft/playwright-cli@playwright-cli` |

## Sources

- Bento design intent, palette, typography, and restraint rules (source: `DESIGN_DIRECTION.md`)
- SwiftUI Bento token and primitive contracts (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Touched mobile screen structure and proof hooks (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing UI proof surfaces and known caveats (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Web Bento shell, tokens, and touched route composition (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful continuity/test command reality (source: `web-companion/package.json`, `scripts/verify-s01-live-continuity.sh`)
- Slice boundaries and milestone-close caveats (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`, `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`, plus preloaded S01-S03 summaries)
