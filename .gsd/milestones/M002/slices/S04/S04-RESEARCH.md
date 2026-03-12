# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** outright and supports the milestone-close proof story for **R019**, **R020**, and the already-validated **R021**. The slice is not just visual polish: it must prove that the Bento refresh is applied to the actual shipped M002 surfaces while preserving the truthful continuity, trust, and diagnostics seams established in S01-S03. The key execution constraint is that S04 should wrap existing authoritative state projections and identifiers, not invent parallel view-only summaries or swap out verification surfaces.

The strongest implementation pattern already exists in the codebase: shared Bento primitives and tokens were introduced first, then mobile and web screens were recomposed around them while keeping persisted/store-backed truth surfaces intact. The main risk is not “how to style Bento,” but **how to keep milestone proof honest** while the mobile UI verification story remains caveated. The trustworthy proof boundary is still led by `scripts/verify-s01-live-continuity.sh`, the real web continuity tests, and explicitly executed mobile tests whose execution count is confirmed. S04 should continue to treat the broad iOS selector/discovery issue and the seeded ambiguous-match/relaunch path as open risks unless they are truly retired.

## Recommendation

Take the **composition-over-reinvention** approach:

1. Keep `RelationshipMemoryStore`, `CaptureFlowViewModel`, `PeopleOrganizationViewModel.PersonDetailSnapshot`, `SyncStatusViewModel`, and `web-companion/lib/data/people.ts` / `live-people.ts` as the sole truth sources.
2. Use Bento primitives (`BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoShell`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoTimeline`) to restyle only the touched surfaces.
3. Preserve existing accessibility identifiers and test hooks during layout changes.
4. Close proof with the already-trusted continuity and web commands first, then only count mobile proof that demonstrably executes tests.
5. Treat any remaining ambiguous-match seeded-launch failures or `Executed 0 tests` results as milestone caveats unless fixed with direct evidence.

This is the lowest-risk way to deliver R024 without weakening R019/R020 proof integrity.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the owning slice.
  - Requires visible Bento treatment on the touched mobile and web flows, not just shared tokens on disk.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must not regress the live mobile/backend/web continuity seam established in S01.
  - Slice-close proof must continue to exercise the hosted continuity boundary truthfully.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 inherits the unresolved proof caveats from S01/S03.
  - The refresh must preserve identifiers and truthful test surfaces; it does not automatically erase the selector/relaunch issues.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve the review-quality trust separation and diagnostics in the refreshed UI.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface premium styling | Shared Bento foundations in `AllMyCircles/Features/Shared/Bento/` and `web-companion/components/bento-*` + `app/globals.css` | These already encode the approved warm-paper / graphite / evergreen system and reduce one-off styling drift. |
| Draft trust presentation | `DraftReviewView` sections for identity, encounter, import trust, match trust, diagnostics, and finalize | S03 established this separation as a trust requirement; recomputing or collapsing it would risk regressions. |
| Saved merge/source continuity | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView` | This is the authoritative saved-memory truth surface and avoids view-local reconstruction. |
| Web continuity reads | `web-companion/lib/data/people.ts` runtime seam plus `live-people.ts` | Preserves the existing seed/live boundary and avoids route-local data access drift. |
| Hosted proof | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy integrated proof surface in the repo and gives phase-by-phase failure visibility. |
| Web verification commands | `web-companion/scripts/run-tests.mjs`, `npm test`, `npm run test:e2e`, `npm run lint` | The repo’s executable truth is node-runner based; inventing browser-only or fake lint flows would weaken proof honesty. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI Bento palette, spacing, radius, status, and confidence tone mapping.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS card, section, badge, and field-surface primitives for touched screens.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — model example for how to wrap persisted truth surfaces in Bento composition without changing semantics.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` and `ConfidenceFieldRow.swift` — existing semantic review UI already migrated to shared Bento primitives; reuse this pattern instead of creating screen-local variants.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — touched entry surface for additional ingestion and one of the key R024-visible mobile screens.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — refreshed recall/recovery surface that should remain tied to existing organization/read-model seams.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — should continue rendering projected encounter/source/merge truth from `PersonDetailSnapshot`, not re-derive display-only summaries.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — mobile circles surface touched by S04 and expected to share the same Bento hierarchy.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync attention dashboard must preserve failure/pending/retry/account truth surfaces.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — highest-value real mobile UI proof for the refreshed import/review surface; also exposes the still-fragile ambiguous-match seeded path.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — unit-level signal for ambiguous finalize behavior; currently a fragile proof point during S04.
- `web-companion/app/globals.css` — mirrored Bento token contract for web, including shell, hero, panel, pill, list, and timeline styling.
- `web-companion/components/bento-primitives.tsx` — reusable web primitives that should be composed into refreshed routes rather than duplicated.
- `web-companion/components/bento-shell.tsx` — shared shell and hero frame for route-level premium hierarchy.
- `web-companion/app/(app)/people/page.tsx` — good pattern for preserving read-model helpers while improving hierarchy with Bento metrics, status, and list composition.
- `web-companion/app/(app)/people/[id]/page.tsx` — should continue to read from `getPersonDetail` while strengthening identity/timeline/source continuity presentation.
- `web-companion/app/(app)/circles/page.tsx` — should keep `getCircles` / `getSyncPanel` seams intact while adopting the shared shell.
- `web-companion/server.mjs` — lightweight local browser-verification mirror of the route shell; useful for UAT, but not the authoritative shipped runtime.
- `web-companion/package.json` — current truthful command contract (`test`, `test:e2e`, `lint`, `dev`) built around the node runner.

## Constraints

- **S04 is design work attached to real product surfaces, not screenshot-only polish.** The refresh must be present in touched mobile and web screens users actually use.
- **Do not replace authoritative truth surfaces with view-local state.** Matching, import diagnostics, saved source continuity, and sync status remain store/view-model/data-layer owned.
- **Preserve stable accessibility identifiers.** Existing tests rely on identifiers like `draftMatchSectionTitle`, `draftMatchKeepSeparateAction`, `draftFinalizeButton`, and person-detail source/merge hooks.
- **Keep web data on existing route helpers and people/live-people runtime seams.** Route files should compose around `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles`.
- **Use the repo’s truthful executable surfaces.** Web continuity commands are node-runner based, and `npm run lint` currently reuses the existing continuity runner rather than a standalone linter.
- **Do not overclaim R020 closure.** S01 and S03 both record unresolved selector/discovery and relaunch/ambiguous-path issues.
- **Local browser verification is secondary to contract/integration tests.** `server.mjs` mirrors the Bento shell for UAT, but route modules remain the source of truth.

## Common Pitfalls

- **Collapsing trust surfaces into one pretty card** — Keep import trust, match trust, diagnostics, and finalize readiness separate. S03 explicitly split these for product trust and test stability.
- **Creating new screen-local styling primitives** — Reuse shared Bento tokens/primitives first; otherwise mobile/web will drift and future touched surfaces will duplicate styling logic.
- **Breaking identifiers during List → ScrollView / card conversion** — The mobile refresh already showed this risk. Always preserve identifiers even when hierarchy changes.
- **Counting green `xcodebuild` output without checking execution** — Some targeted commands still report success with `Executed 0 tests`; only count proof that truly ran.
- **Assuming the ambiguous-match failure is caused by Bento styling** — T03 evidence points to a seeded launch/runtime-path issue, not a layout compile problem.
- **Treating `server.mjs` as the shipped web runtime** — It is only a local verification mirror; the App Router route files remain authoritative.
- **Re-deriving continuity summaries in web pages** — Preserve `people.ts` / `live-people.ts` structured read models and error codes instead of introducing page-local interpretation logic.

## Open Risks

- The seeded ambiguous-match mobile UI path may still not land on the review surface reliably after the refresh, leaving milestone-close mobile proof partially red.
- The generated-project `-only-testing` selector quirk may continue to produce false-green results with `Executed 0 tests`, limiting truthful R020 closeout.
- The relaunch-state regression from S01 (`testFixtureScanReviewRecoversDraftStateAfterRelaunch`) remains an explicit milestone caveat unless separately fixed.
- Cross-surface Bento consistency may drift if later edits bypass the shared token/primitives layer on either iOS or web.
- Because `npm run lint` is implemented via the continuity runner, it protects semantic contract drift but does not provide general stylistic/static analysis coverage.

## Implementation Constraints and Proof Guidance

### Mobile
- Prefer `BentoCard`, `BentoSection`, and `BentoFieldSurface` around existing `CaptureFlowViewModel` and `PeopleOrganizationViewModel` projections.
- Keep `DraftReviewView` identifiers stable, especially for source trust, match trust, ambiguous messaging, and finalize controls.
- Keep `SyncStatusView` focused on existing badge/pending/failure/retry/account surfaces from `SyncStatusViewModel`.
- If debugging the remaining ambiguous-match failure, inspect `AllMyCircles/App/UITestSeeder.swift` and the root-tab/launch navigation path before changing Bento layout code.

### Web
- Prefer `BentoShell`, `BentoSectionHeader`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, and `BentoTimeline` for route composition.
- Keep route modules thin and continue fetching through existing helpers in `lib/data/people.ts`.
- Preserve continuity/status text and fields asserted by existing contract tests.
- Keep the local `server.mjs` mirror aligned with the route composition only where needed for truthful browser/UAT coverage.

### Verification
- Highest-signal integrated proof: `bash scripts/verify-s01-live-continuity.sh`
- Web proof: `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx && npm run test:e2e -- live-continuity && npm run lint`
- Mobile proof: targeted `xcodebuild` runs are useful only when confirmed to execute tests, not merely return success.
- Human/UAT proof should explicitly check Bento consistency, preserved trust separation, and premium feel across touched mobile and web routes.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed skill at `/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md`) | installed |
| Web UI design / premium interface work | `frontend-design` (installed skill at `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`) | installed |
| Next.js / React performance and patterns | `vercel-react-best-practices` (installed skill at `/Users/solvely/.agents/skills/vercel-react-best-practices/SKILL.md`) | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser automation | `playwright-dev` (installed skill at `/Users/solvely/.agents/skills/playwright-dev/SKILL.md`) | installed |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- M002 roadmap and context established S04 as the owner of R024 and a supporting slice for assembled milestone proof (source: preloaded milestone context).
- S01 summary clarified the still-open relaunch regression and selector-based `Executed 0 tests` caveat, plus the authoritative hosted continuity script (source: preloaded S01 summary).
- S02 summary confirmed imported-source entrypoints, diagnostics, and review surfaces are already real and should be preserved rather than rebuilt (source: preloaded S02 summary).
- S03 summary confirmed persisted match state and person-detail projection are the authoritative review/detail truth surfaces for S04 to style around (source: preloaded S03 summary).
- `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md` — locked the truthful S04 proof boundary and documented the web runner mapping plus still-open caveats.
- `.gsd/milestones/M002/slices/S04/tasks/T02-SUMMARY.md` — documented the shared Bento token/primitives layer and the importance of preserving semantics/identifiers.
- `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md` — showed mobile Bento composition is in place but not fully proven because the ambiguous-match path remains red.
- `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md` — showed the web Bento refresh is already aligned to the existing route/data seam and validated through real commands.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` — confirmed the concrete iOS Bento token and primitive contract.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — confirmed the preserved import/match/diagnostics/finalize separation and stable identifiers in the refreshed mobile review surface.
- `web-companion/app/globals.css`, `components/bento-primitives.tsx`, and `app/(app)/people/page.tsx` — confirmed the web Bento system is route-composed around existing read-model helpers rather than new page-local state.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — confirmed the exact mobile identifiers and the still-fragile seeded ambiguous-match proof path.
