# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The slice is not just a styling pass: it has to prove that the already-shipped M002 continuity, import, matching, and saved-memory behaviors read as one coherent Bento-guided product across the touched iPhone and web surfaces. The codebase is already partway there. On iOS, a shared `BentoTheme` plus primitives (`BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge`) are already wired into the main capture, people, sync, and detail surfaces. On web, the same palette and shell concepts already exist in `web-companion/app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx`, with seeded companion pages for people and circles rendered in the same warm, calm visual language.

The main research conclusion is that S04 should **finish and prove an already-established design system**, not invent a second one. The safest path is to standardize around the existing Bento tokens and shells, tighten cross-surface consistency for the flows touched by S02/S03, and close the milestone with truthful assembled proof that combines: mobile capture/import/review/detail/sync UI surfaces, hosted continuity verification via `scripts/verify-s01-live-continuity.sh`, and explicit documentation of the remaining UI-proof fragility around `xcodebuild -only-testing` selector quirks. The biggest execution risk is drifting into cosmetic churn while leaving proof fragmented or overstating green status despite the known targeted-selector issue.

## Recommendation

Take an **assembly-first** approach:

1. Use the existing Bento primitives as the only visual-system foundation on both iOS and web.
2. Audit touched surfaces for consistency gaps rather than redesigning from scratch:
   - iOS: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`
   - web: `app/(app)/people/page.tsx`, `app/(app)/circles/page.tsx`, shared shell/primitives/CSS
3. Treat milestone proof as a product-level contract, not a screenshot exercise:
   - hosted continuity proof from `scripts/verify-s01-live-continuity.sh`
   - targeted mobile UI suites that actually execute
   - truthful note that some `-only-testing` selector shapes still false-green with `Executed 0 tests`
4. If proof gaps remain, replace weak commands with stronger truthful ones instead of hiding them.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | They already encode the warm neutral canvas, elevated surfaces, support/warning/success tones, spacing, and radii that match the M002 direction. |
| Reusable mobile surface structure | `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge` in `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | They already define the visual grammar for hero cards, sections, confidence chips, and field blocks. |
| Reusable web shell and primitives | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | They preserve the same shell/hierarchy without forcing ad hoc page-specific markup. |
| Continuity integration proof | `scripts/verify-s01-live-continuity.sh` | S01/S02/S03 identify this as the highest-signal truthful proof surface because it runs real mobile + web hosted continuity checks with phase-level visibility. |
| Ambiguous match trust surface | `DraftReviewView` match section + persisted draft diagnostics | S03 already separated import trust from match trust; S04 should style and verify that separation, not collapse it back into one generic review panel. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — source of truth for mobile palette, spacing, radius, tone, and confidence semantics. S04 should extend this before adding page-local colors or measurements.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared mobile primitives for cards, sections, field surfaces, and confidence badges. Reuse for any new emphasis/state treatment.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already expresses Bento launcher hierarchy and draft-resume hero; likely S04 focus for premiuming the capture front door without breaking existing accessibility IDs.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — primary M002 trust surface. Already separates identity, encounter, import trust, match trust, diagnostics, and finalize readiness. This is the most important surface to keep visually calm and semantically separated.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already includes recovery, recall, and recent/results sections in Bento style. Important for the unresolved relaunch proof because `recoveredDraftRow` lives here.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects merge continuity and source capture summaries from S03’s authoritative detail snapshot. This is the strongest saved-memory proof surface for S04.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already renders sync state with Bento hero/details/failure/retry sections. Good target for ensuring R010/R019/R024 feel coherent together.
- `web-companion/app/globals.css` — web Bento token layer with matching palette, shell, pills, panels, hero cards, and list/timeline primitives.
- `web-companion/components/bento-shell.tsx` — shared app frame/topbar/hero structure for web companion routes.
- `web-companion/components/bento-primitives.tsx` — shared web metric/status/list/panel/pill components; should remain the default for touched companion routes.
- `web-companion/app/(app)/people/page.tsx` — already presents sync state, recent people, search results, and continuity messaging through shared Bento primitives and existing read-model seams.
- `web-companion/app/(app)/circles/page.tsx` — already mirrors the companion shell for circles using the same seam-safe data access.
- `web-companion/lib/data/people.ts` — authoritative web data seam; S04 should not bypass this to make a nicer page.
- `web-companion/lib/data/live-people.ts` — structured live continuity errors and runtime selection. Any S04 web proof of “assembled milestone behavior” should preserve these explicit failure states.

## Constraints

- **S04 directly owns R024** and supports milestone-close proof for **R019, R020, and R021**. Styling alone is insufficient; the slice must prove the assembled product behavior.
- **Do not replace the Bento system with a second design layer.** The repo already has aligned mobile and web tokens/primitives.
- **Do not bypass existing seams for nicer demos.** Mobile truth still flows through `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and `RelationshipMemoryStore`; web truth still flows through `protectAppRoute`, `getRecentPeople`, `getCircles`, `getSyncPanel`, `searchPeople`, and `getPersonDetail`.
- **Preserve stable accessibility identifiers.** The UI tests depend on IDs like `quickAddEntryLink`, `draftFinalizeButton`, `recoveredDraftRow`, `peopleRecallQueryField`, `syncStatusBadge`, and many others.
- **Local-first behavior cannot regress.** S04 must not make account/backend availability a prerequisite for the mobile capture path.
- **Continuity proof is still intentionally narrow.** S01 proved a hosted boundary centered on contact/source-capture continuity; S04 should not over-claim live coverage for circles/events/encounters as independent hosted entities.
- **Targeted `xcodebuild -only-testing` selector behavior remains fragile.** Some selector shapes still report success with `Executed 0 tests`, so milestone proof must cite commands that actually execute tests.

## Common Pitfalls

- **Cosmetic churn without system tightening** — Avoid screen-by-screen decoration. Extend shared Bento tokens/primitives first, then apply consistent treatment across touched surfaces.
- **Breaking UI proof while polishing** — Preserve accessibility identifiers and interaction hierarchy when restyling mobile screens.
- **Collapsing trust surfaces together** — `DraftReviewView` intentionally separates import trust and match trust per S03. Keep that separation visually and structurally obvious.
- **Overstating proof** — A green `xcodebuild` invocation is not trustworthy if it reports `Executed 0 tests`. Use truthful proof commands and call out selector limitations explicitly.
- **Bypassing data seams on web** — Do not hardcode pretty presentation data directly in pages; continue routing through `lib/data/people.ts` / `live-people.ts`.
- **Losing failure visibility during premiuming** — The Bento refresh should make retry/failure state calmer and clearer, not hide `Needs attention`, failure phase/code, or diagnostics behind minimalist styling.

## Open Risks

- The most important milestone-close risk is still **R020 proof truthfulness**, not raw styling. If S04 finishes prettier screens without replacing weak proof commands, milestone acceptance will remain caveated.
- The unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` failure may still block a full “assembled milestone proof” story if S04 depends on People recovery as a polished proof surface.
- The web companion is already Bento-shaped, but its proof is still mostly node-rendered contract coverage rather than browser-driven visual acceptance; S04 may need explicit artifact strategy if human-visible premium proof is required.
- Because the web runtime uses seeded pages plus a live-continuity data seam, S04 must be precise about what is “live” versus “styled around the live seam.”

## Active Requirement Targeting

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must finish the premium, calm, intentional Bento treatment across the M002-touched mobile and web surfaces.
  - The existing code already establishes the token system and many touched screens; likely work is consistency, refinement, and proof rather than invention.

### Supported by S04
- **R019 — Production-ready backend continuity**
  - S04 does not own backend wiring, but milestone-close proof should use the live hosted continuity seam already established in S01.
  - Risk: accidentally demonstrating only seeded/stubbed surfaces when claiming end-to-end completion.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must truthfully assemble verification across capture/review, recall, sync, and the remaining fragile relaunch path.
  - Risk: false-green `-only-testing` results continue unless replaced with executed proof.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S03 validated the contract; S04 should present those trust surfaces as polished, coherent product UI and preserve their inspectability.

## Verification and Proof Implications

Most trustworthy existing proof surfaces:

- `bash scripts/verify-s01-live-continuity.sh`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
- `web-companion/src/__tests__/people-live-continuity.test.js`

Known weak/fragile proof surfaces:

- `xcodebuild -only-testing:AllMyCirclesUITests/Capture/...` selector shape that can return `Executed 0 tests`
- broad iOS UI proof remains vulnerable to `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`

Best research-backed milestone proof stance for S04:

- Prefer a **truthful proof bundle** over a falsely comprehensive command.
- Combine:
  - hosted continuity script
  - mobile UI suites that are known to execute
  - explicit mention of any remaining relaunch or selector caveat if still unresolved
  - visual/design artifact confirmation tied to real touched screens/components, not mockups alone

## Skills Discovered

### Installed and directly relevant

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend / UI design systems | `frontend-design` | installed |
| Next.js / React performance patterns | `vercel-react-best-practices` | installed |
| Playwright / browser tooling internals | `playwright-dev` | installed |

### Promising not-installed skills

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Technology Notes

- **SwiftUI** is the primary mobile implementation surface for S04. The existing code strongly favors composition with shared view primitives and stable accessibility identifiers.
- **Next.js App Router** is the web companion routing model, but the current proof surfaces are node-based rendering/data tests rather than browser E2E flows.
- **Hosted continuity seam** is environment-selected, not globally always-live. S04 proof must preserve that runtime honesty.

## Sources

- Milestone/slice context, ownership, risks, and forward intelligence (source: preloaded milestone roadmap/context, decisions register, requirements, S01/S02/S03 summaries)
- `~/.gsd/agent/extensions/gsd/templates/research.md` — required research template shape
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile Bento token system
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — mobile Bento primitives
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — mobile capture launcher Bento surface
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — mobile review/trust/finalize surface
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — people/recovery/recall surface
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-memory/merge/source detail surface
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` and `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — sync state/failure visibility surface
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — relaunch regression and quick-add review proof
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — import and ambiguous-match UI proof
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — recall UI proof
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — sync UI proof
- `web-companion/app/globals.css` — web Bento token layer
- `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` — web Bento shell/primitives
- `web-companion/app/(app)/people/page.tsx` and `web-companion/app/(app)/circles/page.tsx` — touched web companion surfaces
- `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` — authoritative web data/runtime seams
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `web-companion/src/__tests__/people-live-continuity.test.js` — truthful current web proof surfaces
