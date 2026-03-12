# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021**. In practice, the slice is not just a styling pass: it is the milestone assembly point where the Bento refresh must sit on top of the already-proven S01 hosted continuity seam and the S02/S03 imported-source + matching truth surfaces without weakening them. The most important implementation constraint is that S04 must **wrap existing persisted semantics** rather than invent new page-local state or visual-only summaries. The strongest research signal is that the current codebase already follows that pattern: `BentoTheme` mirrors the design direction palette exactly, `DraftReviewView` keeps import trust and match trust separated, `PeopleOrganizationViewModel` remains the authoritative saved-detail projection boundary, and the web companion routes still compose off the existing `people` / `live-people` read-model seam.

The main risk is not visual implementation complexity. It is **proof integrity**. The mobile side still carries a real regression boundary around ambiguous-match review and a broader selector/discovery caveat. That means S04 can materially advance R024 and preserve R019/R021 support, but it cannot truthfully claim R020 is retired unless execution proves the ambiguous-match unit/UI path and seeded launch path actually work. Research therefore points to a narrow recommendation: keep building on the shared Bento primitives and route-level composition that already exist, but use the hosted continuity script, the additional-ingestion UI suite, saved-detail projection tests, and browser assertions as the primary proof boundary; treat any green `xcodebuild` output that says `Executed 0 tests` as non-proof.

## Recommendation

Take a **truth-surface-preserving assembly approach**:

1. Keep `RelationshipMemoryStore` and `PeopleOrganizationViewModel` as the authority for merge/source/detail truth.
2. Keep `DraftReviewView`’s current separation between **Import trust**, **Match trust**, **Diagnostics**, and **Finalize**; only refine composition, hierarchy, and theming through shared Bento primitives.
3. Keep the web companion on the existing App Router render helpers and `lib/data/people.ts` / `lib/data/live-people.ts` seam; do not introduce a new server-only adapter or local presentation-only model.
4. Treat S04 verification as a combination of:
   - `bash scripts/verify-s01-live-continuity.sh` for R019 regression protection
   - targeted imported-source/detail mobile tests for preserved semantics
   - companion continuity tests plus browser assertions for the refreshed web surface
   - explicit written caveats for any still-red mobile ambiguous-review / selector issues under R020

This is the safest path because the codebase already has the right architecture for a premium refresh: shared token files, shared presentation primitives, stable accessibility hooks, and durable store/view-model truth surfaces. The remaining delivery risk is mostly about **not overstating proof**.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface visual system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `web-companion/app/globals.css`, `web-companion/components/bento-primitives.tsx` | These already encode the warm-paper / graphite / evergreen Bento contract and give both platforms reusable cards, sections, pills, and shell hierarchy. |
| Saved person detail composition | `PeopleOrganizationViewModel.PersonDetailSnapshot` | It already carries `sourceCaptureSummaries` and `mergeOutcomeSummary`; reusing it avoids re-deriving merge/source continuity in the view. |
| Draft review trust logic | `DraftReviewView` + persisted `ContactDraft` match state | The app already separates import trust from match trust and binds UI state to persisted store truth. New local heuristics would weaken trust. |
| Hosted continuity verification | `scripts/verify-s01-live-continuity.sh` | This is still the highest-signal, actually executing mobile/backend/web proof surface in the repo. |
| Companion route data access | `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` | These keep seed/live behavior explicit and preserve the real S01 runtime seam. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction. The implemented token palette in `BentoTheme.swift` matches it closely, including warm paper light mode, graphite dark mode, evergreen accent, support blue, and warm ochre.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — shared SwiftUI token source. Reuse for any touched mobile surface instead of local `Color.*` values.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI primitives for `BentoCard`, `BentoSection`, and `BentoFieldSurface`. This is the intended composition layer for screen refreshes.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the highest-risk mobile UI seam. It already preserves the required structure: header, validation status, identity, encounter, source trust, match trust, diagnostics, and finalize. Stable identifiers such as `draftSourceProvenanceTitle`, `draftMatchSectionTitle`, and `draftFinalizeButton` are already in place and should not be broken.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — now uses Bento hero + grouped entry cards. This should stay a launcher surface, not become a flat action grid or multiple competing hero areas.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — authoritative read-model for recent people, circles, recall, and saved detail. `PersonDetailSnapshot.sourceCaptureSummaries` and `.mergeOutcomeSummary` are the key S04 truth surfaces for saved-memory inspection.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — uses the projected snapshot correctly and preserves merge/source continuity with stable detail identifiers. This is the right place to style, not to invent new data transforms.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already migrated to Bento primitives while keeping sync failure, retry count, and current state visible. This supports R010 and should remain semantically dense, not decorative.
- `AllMyCircles/App/UITestSeeder.swift` — contains the deterministic `ambiguousMatchReview` seed path. This is the first place to inspect when the ambiguous-review UI test stops reaching the expected review screen.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — the main mobile truth surface for S02/S03/S04 touched flows. It asserts import entrypoints, review provenance, match guidance, and finalize blocking. If refresh work breaks this suite, the refresh likely broke actual product semantics.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — strongest fast signal for persisted ambiguous-match / finalize-block behavior. Note that its failing path is currently part of the still-open S04 caveat.
- `web-companion/app/layout.tsx` — root app frame hook. Global CSS is loaded once here; keep it that way.
- `web-companion/app/globals.css` — mirrored Bento token contract for web. It uses CSS variables, warm halos, and restrained card hierarchy; future changes should stay token-driven.
- `web-companion/components/bento-primitives.tsx` — reusable web section headers, status cards, metric cards, list cards, panels, pills, and timeline. Prefer extending this set rather than route-local markup.
- `web-companion/app/(app)/people/page.tsx` — canonical example of route composition from the existing seam into BentoShell/Bento primitives.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative live-continuity web proof surface despite the plan-facing `.integration.tsx` name.

## Constraints

- S04 directly owns **R024** and supports **R019**, **R020**, and **R021**; implementation and research should stay focused on those requirements.
- The product must stay local-first. S04 cannot assume backend presence for first-use capture, and should not collapse UI around live-only states.
- The hosted proof boundary from S01 is intentionally narrow: contact + source-capture continuity. S04 should not imply broader live entity coverage than what `scripts/verify-s01-live-continuity.sh` proves.
- `DraftReviewView` must preserve explicit separation between import trust and match trust per D047 and S03’s shipped contract.
- `RelationshipMemoryStore` remains the authoritative matching/finalize boundary per D044; views must project persisted truth, not compute merge logic locally.
- `PeopleOrganizationViewModel` is the saved-detail projection boundary for source/merge continuity; `PersonDetailView` should consume it rather than flattening saved source state.
- Web routes must remain on the existing `people.ts` / `live-people.ts` seam selected by `seed === 'live-continuity' || AMC_WEB_CONTINUITY_RUNTIME === 'live'`.
- Global web styling should load exactly once from `web-companion/app/layout.tsx`.
- Any verification strategy must account for the generated-project `xcodebuild -only-testing` caveat where commands can report success with `Executed 0 tests`.

## Common Pitfalls

- **Treating a visual refresh as permission to re-shape semantics** — Avoid introducing page-local summary models or blended trust panels. Keep S02/S03’s persisted trust separation intact.
- **Trusting selector-green mobile test output without checking execution counts** — Always verify whether tests actually executed. `Executed 0 tests` is not proof.
- **Breaking stable accessibility identifiers during restyling** — The current proof surfaces depend on identifiers like `draftMatchSectionTitle`, `draftFinalizeButton`, `validationStatusCard`, and detail-field identifiers. Preserve them.
- **Restyling the web companion with route-local classes instead of shared primitives** — This will drift the token system and make future extension inconsistent. Use `BentoShell`, `BentoSectionHeader`, `BentoPanel`, `BentoListCard`, etc.
- **Fixing ambiguous-match failures in the wrong layer** — The failing unit test indicates a contract/path issue around finalize blocking and decision state. Inspect `UITestSeeder`, launch flow, and persisted draft state before changing the Bento layout.
- **Assuming the browser-visible local server equals a full Next runtime** — The repo uses `server.mjs` to mirror route presentation for browser/UAT. If visual output looks stale, inspect that server path before blaming route modules.

## Open Risks

- The still-red ambiguous imported-draft path may indicate either a changed finalize contract expectation or a regression in how persisted match decisions are surfaced back through `CaptureFlowViewModel`.
- The seeded ambiguous-match UI path may no longer land on the review surface after app launch, which means S04 can ship polished code while still lacking truthful mobile assembled proof.
- Because S04 is the visual assembly slice, there is a high risk of overstating milestone completeness if R024 progress is conflated with R020 closure.
- The web companion test plan still uses plan-facing `.integration.tsx` names while the repo executes `.test.js` via a mapping runner. Future agents may misread that boundary and accidentally add fake proof instead of using the truthful runner.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` | promising, not installed |
| Next.js App Router | `npx skills add wshobson/agents@nextjs-app-router-patterns` | promising, not installed |
| Playwright/browser verification | `playwright-dev` | installed |
| Playwright/browser verification | `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` | promising, not installed |
| Frontend visual design | `frontend-design` | installed |

## Sources

- Active requirement ownership/support for S04 comes from the preloaded milestone roadmap, context, requirements traceability, and S04 summary already in scope for this research session.
- Bento palette, hierarchy, and anti-pattern guidance came from `DESIGN_DIRECTION.md`.
- Shared mobile Bento token implementation came from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`.
- Draft review truth-surface preservation and stable identifiers came from `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`.
- Saved-detail merge/source projection came from `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` and `AllMyCircles/Features/People/Views/PersonDetailView.swift`.
- Mobile proof boundaries and the still-open ambiguous-review regression came from `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`, and `AllMyCircles/App/UITestSeeder.swift`.
- Web shell/primitives and route composition patterns came from `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-primitives.tsx`, and `web-companion/app/(app)/people/page.tsx`.
- Additional skill discovery came from `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, and `npx skills find "Playwright"`.
