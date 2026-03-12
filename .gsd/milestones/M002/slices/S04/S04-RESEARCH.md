# M002/S04 — Research

**Date:** 2026-03-11

## Summary

Slice S04 owns **R024** and supports **R019**, **R020**, and **R021**. The codebase already contains a substantial Bento implementation across the exact mobile and web surfaces named in the slice plan, so the key research conclusion is that S04 is no longer about inventing a design system from scratch. It is about closing the slice truthfully around the existing Bento token/primitives layer, preserving the already-proven continuity and review seams, and documenting the remaining mobile verification risk without laundering it behind visual polish.

The strongest reusable pattern is consistent across both platforms: one warm Bento hero/status surface per screen, then calmer section cards beneath it, with trust/diagnostic surfaces kept explicit instead of being collapsed into decorative UI. On iOS this is anchored by `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface`; on web it is anchored by `app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx`. The main implementation risk is not visual inconsistency anymore; it is accidentally breaking the stable identifiers and seeded test paths that S02/S03 depend on, while R020 is still partially open.

## Recommendation

Treat S04 as a **truth-preserving assembly slice**:

1. Keep the current Bento token/primitives layer as the canonical shared system.
2. Reuse existing persisted data seams (`ContactDraft.matchCandidates`, imported-source diagnostics, `PeopleOrganizationViewModel.PersonDetailSnapshot`, sync metadata, `live-people.ts` structured errors) instead of introducing style-only state.
3. Preserve every stable accessibility identifier and data-testid used by the mobile/web proof surfaces.
4. Close the research and later implementation artifacts with explicit language that **R024 is materially advanced/present**, **R019 remains proven by the hosted continuity script**, **R021 support is preserved in the refreshed review/detail surfaces**, and **R020 remains open until the ambiguous-review/relaunch selector issues are actually retired by execution**.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the warm-paper / graphite / evergreen palette from `DESIGN_DIRECTION.md`, plus reusable cards, sections, field surfaces, confidence, and status tones. |
| Shared companion shell and primitives | `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx` | Already mirrors the iOS token hierarchy and supports the exact routes S04 touches. |
| Review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Already keeps identity, encounter, import trust, match trust, diagnostics, and finalize readiness as separate semantic sections with stable hooks. |
| Saved merge/source continuity projection | `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` + `PersonDetailView.swift` | Already projects merged history and source continuity from persisted store truth instead of recomputing it in the view. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal executable integration proof for supported live continuity; already trusted by S01–S04 summaries. |
| Companion continuity contract proof | `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `people-live-continuity.test.js` | Already asserts the actual node-based continuity seams instead of a fake browser harness. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI tokens. The palette exactly matches `DESIGN_DIRECTION.md` light/dark values, so future styling should extend this file rather than introducing screen-local colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`. This is the mobile composition spine for hero cards, grouped sections, and calmer form/detail surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — demonstrates the intended S04 mobile composition: one hero moment, then grouped entry surfaces. Keep `quickAddEntryLink`, `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, `phoneContactsEntryLink`, `businessCardEntryLink`, and `eventBadgeEntryLink` intact.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most important S04 truth surface. It already preserves the S03 trust split (`Capture source` vs `Possible existing matches`) and finalize semantics. Styling changes must not merge these sections or rename exercised identifiers like `draftSourceProvenanceTitle`, `draftMatchSectionTitle`, `draftMatchGuidanceText`, `draftMatchKeepSeparateAction`, and `draftFinalizeButton`.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — shows how recovery, recall, recent people, and recall results sit inside the Bento hierarchy. The recovery row `recoveredDraftRow` remains important because S01 identified relaunch recovery as fragile.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — renders persisted merge/source/encounter truth inside Bento sections. Reuse this projection instead of recomputing detail state in the view layer.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already expresses sync diagnostics in Bento terms while preserving `syncStatusBadge`, `syncSummaryLabel`, `syncFailureCodeLabel`, `syncFailureSummaryLabel`, and `syncRetryButton`.
- `web-companion/app/globals.css` — canonical web Bento tokens and shell styling. It includes the same palette values as `BentoTheme.swift` and already supports light/dark appearance via `prefers-color-scheme`.
- `web-companion/components/bento-shell.tsx` — shared app frame with restrained topbar and hero layout for `/people` and `/circles`.
- `web-companion/components/bento-primitives.tsx` — reusable section headers, status cards, metric cards, list cards, pills, panels, and timeline components; use these instead of route-local ad hoc markup.
- `web-companion/app/(app)/people/page.tsx` — companion overview route proving the intended S04 shell pattern: hero summary, metrics, list/detail-support split, and continuity status.
- `web-companion/app/(app)/people/[id]/page.tsx` — companion detail route proving merged profile + grouped encounter continuity + source continuity while still reading only from `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — companion circles route matching the same shell and proving circles stay on the existing `getCircles` / `getSyncPanel` seam.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — authoritative web contract test for overview/detail/circle/read-model continuity and sync diagnostics.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative live runtime error/success seam for R019 support on web.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — highest-signal mobile UI proof for S02/S03/S04 touched review surfaces. The failing ambiguous-match test is a real milestone-close risk, not an incidental test nuisance.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — authoritative unit-level proof for imported-source draft state and ambiguous match decision handling. It currently documents one live failure mode around `finalizeBlocked([ambiguousMatchDecisionRequired])`.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — authoritative proof that person detail projections preserve circle membership, encounter timeline ordering, source labels, and merge outcome summary.
- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — the active closure contract. Research and implementation should follow its proof boundary language rather than broadening scope.
- `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md` — already records that S04 landed as a truthful partial closeout: Bento refresh shipped, hosted/web proof green, targeted mobile ambiguous-review surfaces still red.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 owns this directly.
  - Research implication: success depends on the touched surfaces actually using the shared Bento hierarchy and not drifting into one-off styling. Evidence already exists across `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, and the companion people/detail/circles routes.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Supported through S04 by ensuring the Bento refresh does not break the supported live mobile/backend/web seams.
  - Research implication: use `scripts/verify-s01-live-continuity.sh` and `people-live-continuity.test.js` as the primary executable guardrails.

- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Supported, but still open.
  - Research implication: S04 cannot claim this requirement is retired. The known relaunch-recovery and targeted-selector issues from S01 remain, and S04 introduced/retained red ambiguous-review mobile paths.

- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Supported by preserving the source trust, match trust, diagnostics, and finalize readiness surfaces inside the Bento refresh.
  - Research implication: design work must not collapse or obscure these review-quality seams.

## Constraints

- **Do not replace persisted truth with style-only state.** S03 established `RelationshipMemoryStore` and `PeopleOrganizationViewModel.PersonDetailSnapshot` as the durable truth surfaces for matching, merge outcomes, source summaries, and encounter continuity.
- **Do not break stable mobile IDs.** `AdditionalIngestionSourcesUITests.swift` relies on explicit identifiers such as `draftSourceProvenanceValue`, `draftMatchGuidanceText`, `draftMatchKeepSeparateAction`, and `draftFinalizeButton`.
- **Do not break web semantic/test seams.** The companion proof depends on `getRecentPeople`, `getSyncPanel`, `searchPeople`, and `getPersonDetail` rather than route-local hardcoded transforms.
- **R020 is still not proven.** S01 and S04 summaries both explicitly warn that targeted `xcodebuild -only-testing` invocations can be falsely reassuring, and that broad UI proof still has unresolved gaps.
- **Design consistency is token-driven already.** `BentoTheme.swift` and `globals.css` already map directly to `DESIGN_DIRECTION.md`. New colors or alternate palette layers would be regression-prone unless they are formal token additions.
- **The product must remain local-first.** S04 design changes cannot assume live backend availability for first-use capture or review.
- **Web proof in this repo is node-test-driven.** S01 established that the truthful web proof surfaces are node tests mapped via the repo runner, not a bespoke browser E2E harness.

## Common Pitfalls

- **Collapsing trust surfaces into one decorative card** — Avoid merging import trust, match trust, diagnostics, and finalize readiness into a single summary. S03 explicitly separated these for both user trust and deterministic testing.
- **Changing identifiers during refactors** — Styling-driven rewrites can silently break UI proof even when screens look correct. Preserve accessibility IDs and `data-testid` hooks exactly unless tests are updated in the same change.
- **Treating green selector output as proof** — S01 and S03 both documented the `Executed 0 tests` quirk. Any milestone-close claim needs executed tests, not merely green process exit codes.
- **Using route-local data massaging on the companion** — Re-deriving merged/source/sync state inside web routes risks divergence from `lib/data/people.ts` / `live-people.ts`. Keep those library seams authoritative.
- **Over-highlighting every section** — `DESIGN_DIRECTION.md` and the S04 plan both favor one hero/status moment per screen, not many competing accent-heavy cards.
- **Losing failure visibility under polish** — Sync failure code/summary, ambiguous match messaging, and imported-source diagnostics are product requirements, not debug leftovers.

## Open Risks

- **R020 remains the primary milestone-close risk.** The ambiguous imported-draft finalize path and seeded ambiguous-review UI path are still red according to `S04-SUMMARY.md`.
- **Recovery/relaunch remains fragile.** S01’s relaunch recovery issue around unfinished scanned drafts still exists as a milestone caveat and interacts with the People recovery surface.
- **Test-seed drift can invalidate proof.** `AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave` currently fails because the seeded scenario no longer lands on the expected review state.
- **Design drift across platforms is still possible if primitives are bypassed.** The shared system exists, but route/screen-local custom styling could reintroduce inconsistency quickly.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Web UI styling / premium visual design | `frontend-design` | installed |
| Motion / interaction polish audit | `design-motion-principles` | installed |
| Next.js / React performance patterns | `vercel-react-best-practices` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright / browser automation | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Directly Relevant Skill Guidance Applied

- **`frontend-design`** — Relevant because S04 is a cross-surface premium UI refresh. The main takeaway is to commit to an intentional aesthetic direction rather than ad hoc beautification. The current Bento implementation already follows that guidance through a warm editorial paper light theme, graphite dark mode, restrained evergreen accent, and strong hierarchy.
- **`vercel-react-best-practices`** — Relevant for the companion because the refreshed routes are App Router React surfaces. The main guardrail here is to keep data fetching on existing seams and avoid avoidable client complexity or route-local duplication.
- **Not applied during research execution:** `design-motion-principles` and `swiftui` are relevant but not essential for this research pass because the slice problem is primarily system cohesion + proof boundary, not motion auditing or fresh SwiftUI architecture. They remain good implementation-time references.

## Implementation Constraints and Unknowns by Requirement

### R024 — Bento-guided premium UI refresh
- The design token contract is already present and aligned to `DESIGN_DIRECTION.md`.
- The remaining unknown is less "what should the design be?" and more "are all touched screens actually using the same system consistently, without bypasses?"
- Verification should rely on code-path reuse of Bento primitives plus human/UAT review of the touched routes/screens.

### R019 — Production-ready backend continuity support
- The visual refresh must not touch the runtime seam boundaries in `AllMyCircles/Features/Sync/*`, `web-companion/lib/data/people.ts`, and `web-companion/lib/data/live-people.ts` except insofar as it preserves their surfaced status/error outputs.
- The canonical proof remains `scripts/verify-s01-live-continuity.sh` plus web live-continuity tests.

### R020 — Stable full-surface verification support
- This is the hardest unresolved area.
- S01 documented the relaunch recovery issue and selector false-green risk.
- S04 documents additional red mobile ambiguous-review paths.
- Therefore, any future execution must explicitly distinguish: (a) green hosted continuity and web proof, (b) green targeted mobile proof where real tests ran, and (c) still-open mobile caveats.

### R021 — Review quality support
- The imported-source and match-review UX contract is already encoded in `DraftReviewView.swift` and backed by `CaptureFlowAdditionalSourcesTests.swift`.
- The main risk is visual simplification that hides or deemphasizes provenance, confidence, ambiguity guidance, or blocked-finalize messaging.

## Sources

- S04 slice scope, proof boundary, and required surfaces (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- Canonical mobile Bento tokens and status semantics (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- Existing sync diagnostics composition on mobile (source: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Companion shell and primitive hierarchy (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`)
- Touched mobile flow composition and preserved identifiers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`)
- Touched companion routes and seam-preserving rendering (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Web token implementation and dark/light support (source: `web-companion/app/globals.css`)
- Design intent, palette, and hierarchy rules (source: `DESIGN_DIRECTION.md`)
- Current truthful slice closeout and remaining caveats (source: `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`)
- Mobile proof surfaces and failing ambiguous-review path (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`)
- Saved-detail projection proof (source: `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`)
- Companion continuity contract/live runtime proof (source: `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`)
