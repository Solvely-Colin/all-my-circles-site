# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the final milestone assembly work for **R024** and supports milestone-close proof for **R019**, **R020**, and **R021**. The slice is not greenfield: most of the Bento system and much of the touched mobile/web refresh already exist in the codebase and task artifacts. Research shows the right execution strategy is **finish and verify the assembled product truthfully**, not invent a new design system or new data paths. The strongest existing foundation is the shared Bento token/primitives layer on both iOS and web, plus the already-established requirement that all refreshed screens continue projecting the same persisted trust, sync, and continuity surfaces introduced in S01–S03.

The key implementation constraint is that S04 must improve presentation **without severing proof hooks or data seams**. On iOS, `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, and `SyncStatusView` already compose around `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface`. On web, `app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` provide a parallel token hierarchy and layout system, while route modules still read exclusively through `web-companion/lib/data/people.ts` and `live-people.ts`. The main residual risk is not styling but proof quality: S01/S03 both recorded unresolved targeted `xcodebuild -only-testing` false-green / `Executed 0 tests` behavior and an older relaunch regression. S04 must state those boundaries plainly in its closeout artifacts.

## Requirement Targeting

### Active requirements this slice owns or supports

- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - **Primary owner:** M002/S04
  - Research target: confirm the shared Bento system is coherent across touched iOS and web surfaces, identify remaining gaps, and ensure the refresh is attached to real screens rather than screenshot-only polish.

- **R019 — Production-ready backend continuity**
  - **Supporting slice:** M002/S04
  - Research target: preserve the hosted continuity seam and final proof command during visual refresh work; do not introduce alternate page-local or preview-only data access.

- **R020 — Stable full-surface verification for capture, recall, and sync**
  - **Supporting slice:** M002/S04
  - Research target: identify the truthful verification boundary S04 can actually rely on, and document known selector/relaunch caveats that remain open.

- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - **Supporting slice:** M002/S04
  - Research target: preserve S03’s trust separation and inspectable diagnostics while refreshing the UI, especially on draft review and saved detail surfaces.

## Recommendation

Use the existing S04 structure: **shared Bento primitives first, then compose refreshed mobile and web surfaces around the already-proven truth surfaces, then close with honest assembled verification**. Do not hand-roll parallel styling layers, page-local state, or alternate read models. Treat the current codebase as already containing the intended architecture:

1. **Reuse the Bento foundations already in place** on iOS (`BentoTheme.swift`, `BentoCard.swift`) and web (`globals.css`, `bento-shell.tsx`, `bento-primitives.tsx`).
2. **Keep S01/S02/S03 seams authoritative**:
   - mobile sync/read/write truth stays in store/view-models
   - web continuity stays in `lib/data/people.ts` and `lib/data/live-people.ts`
   - draft review trust remains split between import trust and match trust
   - person detail remains the authoritative saved-memory projection surface
3. **Use T05’s verification list as the closeout contract**, but explicitly distinguish:
   - what is strongly proven (`scripts/verify-s01-live-continuity.sh`, web continuity commands)
   - what is still caveated under R020 (targeted selector/discovery quirk, older relaunch instability)
4. **Aim for one premium hero/status moment per screen** rather than over-applying cards. The existing code already follows this direction; future implementation should deepen consistency rather than add more visual noise.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento styling | `AllMyCircles/Features/Shared/Bento/*` and `web-companion/app/globals.css` + `components/bento-*` | Keeps mobile and web visually aligned and prevents ad hoc local styling drift. |
| Web continuity data access | `web-companion/lib/data/people.ts` + `web-companion/lib/data/live-people.ts` | Preserves the proven seed/live runtime seam and structured live failure surfaces required by R019. |
| Draft trust presentation | `DraftReviewView.swift` with separate import and match sections | S03 already established the trust-separation rule required to preserve user confidence and proof hooks for R021. |
| Saved merge/source inspection | `PeopleOrganizationViewModel.PersonDetailSnapshot` → `PersonDetailView.swift` | Uses the store/view-model projection boundary already proven in S03 instead of re-deriving merge history in UI. |
| Final milestone integration proof | `scripts/verify-s01-live-continuity.sh` plus T05 verification commands | This is the highest-signal truthful proof boundary already established in the milestone. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative iOS Bento tokens: warm paper canvas, elevated/subtle surfaces, graphite text hierarchy, evergreen/support/warm accents, spacing, radii, and semantic confidence/status tone mapping.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS composition primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`) that should be the default for touched SwiftUI surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already follows the S04 mobile direction: one hero/status card, grouped launchers, preserved accessibility identifiers, and no new data path.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — strongest proof-sensitive screen in this slice; preserves source trust vs match trust separation, finalize state, diagnostics, and stable identifiers while using Bento sections/cards.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory inspection surface for encounter history, source captures, merge outcome, and circle membership; Bento refresh must remain a projection over `PersonDetailSnapshot`.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync attention state already presented as a Bento dashboard without hiding account mode, pending count, failure phase/code, or retry controls.
- `web-companion/app/globals.css` — authoritative web token contract and shell styling. Mirrors the warm-paper/graphite/evergreen system and defines the shell, hero, panel, metric, list, and timeline classes.
- `web-companion/components/bento-shell.tsx` — shared web app frame and hero shell; preserves the app-level framing and navigation contract.
- `web-companion/components/bento-primitives.tsx` — reusable web status/metric/list/panel/timeline building blocks for route composition.
- `web-companion/app/(app)/people/page.tsx` — people overview route already recomposed onto Bento primitives while still reading through `getRecentPeople`, `getSyncPanel`, and `searchPeople`.
- `web-companion/app/(app)/people/[id]/page.tsx` — detail route already demonstrates the correct pattern: use Bento composition around `getPersonDetail`, not page-local derivation.
- `web-companion/app/(app)/circles/page.tsx` — circles route follows the same shell and data seam and should remain aligned with people/detail hierarchy.
- `web-companion/lib/data/people.ts` — authoritative seed/live continuity selection and read-model API for the web companion.
- `web-companion/lib/data/live-people.ts` — authoritative live continuity adapter with structured error codes (`sync.live.config_missing`, `sync.live.fetch_failed`, `sync.live.invalid_payload`, `sync.live.continuity_unavailable`) that must survive the refresh untouched.
- `.gsd/milestones/M002/slices/S04/tasks/T05-PLAN.md` — final closeout contract for this slice: rerun hosted continuity, mobile targeted regression, web contract/integration/e2e/lint, and record human/UAT notes truthfully.

## Constraints

- **Do not break the established seed/live runtime seams.** Web pages must continue to read via `lib/data/people.ts` and `lib/data/live-people.ts`; S04 must not introduce page-local fetches or preview-only data sources.
- **Do not collapse trust surfaces.** `DraftReviewView` must continue separating import trust from match trust, per S03 / D047.
- **Do not move matching authority into UI.** `RelationshipMemoryStore` remains the authoritative finalize/match boundary; S04 is presentation + proof assembly, not a logic fork.
- **Keep stable accessibility/test identifiers intact on touched mobile screens.** The existing proof boundary depends on them.
- **Use the truthful verification boundary already established by T05.** S04 cannot claim R020 fully retired if the known selector/relaunch caveat still remains.
- **The Bento refresh must stay attached to real user-facing flows.** R024 is not satisfied by tokens alone; touched screens on both iOS and web must visibly use the system.

## Common Pitfalls

- **Creating a second styling path beside Bento primitives** — avoid local one-off modifiers/classes when the shared Bento primitives already exist; that will fragment the design system and make later routes inconsistent.
- **Accidentally weakening proof while improving visuals** — preserve all existing identifiers, truth text, and semantic status/failure content; the refresh must wrap the same truth surfaces, not replace them with vaguer copy.
- **Treating web refresh as purely Next.js page work** — the local lightweight server mirrors route presentation for browser/UAT, so any visual verification drift may involve `web-companion/server.mjs`, not just route modules.
- **Over-claiming R020** — green commands are not enough if they still report `Executed 0 tests` or bypass the relaunch regression; summary artifacts must preserve that caveat explicitly.

## Open Risks

- The largest remaining S04 execution risk is **truthful verification**, not visual implementation. S01 and S03 both recorded the `-only-testing` selector/discovery quirk and a pre-existing capture relaunch instability. Final closeout must separate trusted proof from caveated proof.
- The Bento work can still drift into **inconsistent hero/card density** if each touched screen adds sections independently instead of following the current “one strong hero/status moment + calmer supporting sections” pattern.
- The web companion has a split runtime reality: route modules are authoritative, but browser/UAT may rely on the lightweight local server mirror. Visual regressions could surface there even when route code looks correct.
- The project contains evidence that some S04 mobile code landed while verification remained red. Execution should verify whether any remaining failures are test/runtime-path issues versus actual UI regressions before changing screen code further.

## Directly Relevant Skills

Installed / available in system prompt:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend/UI design | `frontend-design` | installed |
| Web quality / browser audit | `web-quality-audit` | installed |
| Playwright dev/tooling | `playwright-dev` | installed |

Discovered via `npx skills find` (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Supabase / hosted Postgres practices | `supabase/agent-skills@supabase-postgres-best-practices` | available — install with `npx skills add supabase/agent-skills@supabase-postgres-best-practices` |

### Skill-use guidance for this slice

- Use **`frontend-design`** when refining premium hierarchy, shell composition, typography, and calm/premium surface treatment.
- Use **`swiftui`** if mobile Bento implementation needs deeper SwiftUI-specific composition/debug help.
- Use **`playwright-dev`** only if browser-verification tooling or local web verification plumbing itself needs adjustment.
- The discovered Next.js App Router and Playwright skills are promising if the user wants to expand the repo’s external skillset, but they are optional because the core work can proceed with installed skills and current repo patterns.

## Verification Boundary Research

### Highest-signal trustworthy proof surfaces

- `bash scripts/verify-s01-live-continuity.sh`
  - Most trustworthy integrated proof for R019 support; runs mobile hosted contract coverage, web hosted continuity integration, and smoke checks with phase separation.
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
  - Trustworthy web continuity proof, with runner mapping documented in S01/S04 artifacts.
- `cd web-companion && npm run test:e2e -- live-continuity && npm run lint`
  - Required by T05 and already aligned to real repo tooling after earlier S04 work.
- `xcodebuild test ... -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
  - T05’s targeted mobile regression surface for imported-source review, saved detail projection, and persistence after refresh.

### Known caveats that must remain explicit

- Xcode targeted selector/discovery remains fragile and can report **success with `Executed 0 tests`**.
- The older **capture relaunch regression** from S01 remains a milestone-level truth boundary unless newly fixed and truthfully re-proven.
- S04 closeout should therefore say which proof came from real executed continuity commands versus selector-targeted commands.

## Sources

- Bento token and primitive contracts on iOS: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- Touched mobile Bento surfaces: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- Web Bento shell and primitives: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`
- Refreshed web routes and preserved data seam: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`
- Final verification contract: `.gsd/milestones/M002/slices/S04/tasks/T05-PLAN.md`
- Prior-slice forward intelligence and caveats: preloaded S01, S02, and S03 summaries
- Research template: `~/.gsd/agent/extensions/gsd/templates/research.md`
- Skill references: installed skill metadata from system prompt; external skill discovery via `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Playwright"`, `npx skills find "Supabase"`
