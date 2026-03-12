# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** and supports **R019**, **R020**, and **R021**. The slice is not greenfield design work. The codebase already contains a shared Bento foundation on both platforms: SwiftUI has `BentoTheme`, `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`; the web companion already has mirrored Bento shell/primitives plus global CSS tokens. Research shows the right execution path is to finish the slice as an **assembly and proof** slice: extend these shared primitives only where needed, then refresh the milestone-touched capture/review/people/detail/circles/sync surfaces without breaking the established truth surfaces or UI-test identifiers.

The highest implementation risk is not styling itself; it is accidentally weakening milestone proof. Mobile and web surfaces already expose stable diagnostics and accessibility hooks that the prior slices depend on. The biggest constraint for S04 is to preserve those hooks while improving hierarchy, spacing, card emphasis, and cross-surface coherence. A second risk is over-claiming R020 closure: the repo already records that targeted `xcodebuild -only-testing` selectors can still false-green with `Executed 0 tests`, and the relaunch capture regression remains explicitly unresolved. S04 should therefore treat proof as honest milestone assembly proof, not as an excuse to visually paper over remaining verification caveats.

## Recommendation

Take a **shared-foundation-first, touched-surface-only** approach:

1. Reuse and lightly extend the existing Bento token/primitives layer on iOS and web.
2. Refresh only the M002-touched flows: capture home, draft review, people home, person detail, sync, circles, and companion people/detail/circles routes.
3. Preserve all existing accessibility identifiers, persisted diagnostics projections, and data seams.
4. Close with an assembled proof package that combines:
   - the authoritative hosted continuity script from S01,
   - the actually executing imported-source / matching / detail tests from S02/S03,
   - the existing web continuity tests,
   - and explicit documentation of any still-unresolved R020 gaps.

This matches the strongest existing repo direction:
- `DESIGN_DIRECTION.md` already defines the intended palette, restraint, and hierarchy.
- The repo already contains mirrored Bento foundations instead of ad hoc one-off restyles.
- S01–S03 already established that persisted diagnostics and view-model projections are the real trustworthy surfaces.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-platform premium refresh | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `web-companion/components/bento-primitives.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/app/globals.css` | The tokens and primitive structure already mirror the design direction and keep iOS/web styling coherent. |
| Saved-memory truth projection | `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` | Person detail, source continuity, and merge summaries are already projected here; S04 should style these surfaces, not bypass them. |
| Match/review truth surface | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` + persisted draft match state from S03 | Import trust and match trust are already separated with stable identifiers and diagnostics. |
| Sync attention visibility | `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` + `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` | Failure summaries, retry counts, and phase/code labels already exist and must stay visible. |
| Web route shelling | `BentoShell`, `BentoPanel`, `BentoListCard`, `BentoMetricCard`, `BentoStatusCard` | These keep the companion on the same read-model seam while giving consistent Bento hierarchy. |

## Active Requirements This Slice Owns or Supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: **M002/S04**
  - Research focus: finish the refresh using the existing shared Bento foundation and apply it coherently across mobile + relevant web routes touched by M002.

### Supported
- **R019 — Production-ready backend continuity**
  - S04 support role: do not break the hosted continuity path or companion live-read seams while restyling. Final proof should include `scripts/verify-s01-live-continuity.sh`.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 support role: preserve the real executable proof surfaces and document the still-open selector/relaunch caveat truthfully unless fixed by direct execution.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 support role: enhance legibility and hierarchy of the already-shipped review/detail trust surfaces without collapsing import trust and match trust into one visual block.

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — canonical visual direction: restrained neutral foundation, deep evergreen accent, warm support color, limited blue usage, premium through composition/spacing/material rather than flashy gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token source for palette, spacing, radius, confidence tones, and status tones. Reuse rather than adding per-screen color literals.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`) already match the design direction and support emphasis vs neutral card hierarchy.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled and is the launch point for all M002 capture inputs; likely needs hierarchy polish, not architectural change.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most important mobile S04 truth surface. It already separates identity, encounter context, source trust, match trust, diagnostics, and finalize sections with stable accessibility identifiers like `draftMatchSectionTitle`, `draftSourceProvenanceValue`, `draftFinalizeButton`, etc.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses hero/recovery/recall/recent/results sections and stable identifiers like `recoveredDraftRow`, `peopleRecallQueryField`, `recentPeopleSectionHeader`, `peopleRecallResultsHeader`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — renders saved truth for merge outcomes, encounter timeline, and source continuity. S04 should preserve detail-row identifiers and add any missing section anchors needed by UI tests.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already expresses sync hero/details/failure/retry in Bento cards; proof depends on identifiers like `syncStatusBadge`, `syncFailurePhaseLabel`, `syncRetryButton`.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — authoritative projection layer for recent people, recall results, person detail snapshots, source capture summaries, and merge outcome summaries. Styling should consume this, not duplicate logic.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — authoritative projection layer for local-only / syncing / healthy / needs-attention states and human-readable summaries.
- `web-companion/components/bento-primitives.tsx` — reusable web primitives matching the iOS Bento structure.
- `web-companion/components/bento-shell.tsx` — shared app frame, topbar, hero shell, and global cross-route hierarchy.
- `web-companion/app/globals.css` — the full Bento CSS token system and layout rules already exist, including hero cards, pills, panels, timelines, halos, topbar, and responsive grid patterns.
- `web-companion/app/(app)/people/page.tsx` — already presents sync panel, metrics, recent people, search results, and continuity cards using the Bento shell on the existing read-model seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — already shows merged profile, grouped encounter timeline, and source continuity on the existing `getPersonDetail` seam.
- `web-companion/app/(app)/circles/page.tsx` — already uses Bento shell and keeps circles route on `getCircles` / `getSyncPanel` seams.

## Verification and Proof Surfaces to Preserve

### Mobile UI proof surfaces
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - uses identifiers such as `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, `phoneContactsEntryLink`, `draftSourceProvenanceTitle`, `draftMatchSectionTitle`, `draftFinalizeButton`, `draftMatchKeepSeparateAction`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - uses `recentPeopleSectionHeader`, `peopleRecallQueryField`, `peopleRecallResultsHeader`, `peopleRecallResultRow_*`, `peopleRecallEmptyTitle`, `peopleRecallEmptyMessage`, `peopleRecallEmptyFilters`
  - also expects `personDetailEncounterHistorySection`, which should be checked carefully because current `PersonDetailView` mainly marks rows and fields, not an obvious section anchor
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - uses `syncStatusBadge`, `syncAccountModeLabel`, `syncPendingCountLabel`, `syncLastSyncedLabel`, `syncFailurePhaseLabel`, `syncFailureCodeLabel`, `syncRetryButton`

### Hosted / web proof surfaces
- `scripts/verify-s01-live-continuity.sh` — still the most trustworthy cross-runtime integration proof because it runs real mobile hosted contract checks and web hosted continuity checks.
- `web-companion/src/__tests__/people-live-continuity.test.js`
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
- `web-companion/package.json` — confirms `test` and `test:e2e` both route through `node scripts/run-tests.mjs`; this repo’s truthful web proof surface is node-based, not browser-harness-based.

## Constraints

- **Do not break stable identifiers.** S02/S03 mobile UI tests depend on exact accessibility identifiers already embedded in the refreshed views.
- **Do not collapse trust surfaces.** S03 deliberately separated import trust and match trust in `DraftReviewView`; S04 should preserve that distinction visually and semantically.
- **Do not bypass the view-model seams.** `PeopleOrganizationViewModel` and `SyncStatusViewModel` are the inspectable truth surfaces for detail and sync; styling must not re-derive state from lower layers in views.
- **Do not replace the hosted continuity seam.** Web pages must remain on `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles` instead of new display-only adapters.
- **Keep the refresh milestone-scoped.** The roadmap and decisions explicitly scope Bento refresh to the M002-touched surfaces; avoid turning S04 into a broad redesign of untouched flows.
- **Preserve local-first semantics.** Drafts remain local-only attention-state records; S04 should not imply draft sync or hosted draft continuity that the data model does not claim.
- **Truthful proof over green theater.** R020 cannot be claimed closed unless real executed tests prove it; the selector/discovery quirk and relaunch failure remain live risks.
- **Use app-wide global CSS only for app-wide concerns on the web.** Current web setup already imports `globals.css` at the app level, which matches Next.js App Router guidance.

## Common Pitfalls

- **One-off restyles per screen** — Avoid adding bespoke colors, spacing, or card systems directly in each view. The existing Bento primitives already provide the intended hierarchy.
- **Breaking UI tests while “just changing layout”** — Many proof surfaces are identifier-driven. Keep identifiers stable and, if a section anchor is missing, add it without removing the existing hooks.
- **Collapsing diagnostics into decorative copy** — Import diagnostics, sync failure summaries, merge outcomes, and source continuity are product trust surfaces, not optional flavor text.
- **Accidentally over-claiming R020** — The repo already records that targeted selectors can return `Executed 0 tests`, and S01 still has the unresolved relaunch test failure. S04 should report milestone-close truthfully.
- **Visual divergence between iOS and web** — The codebase already has mirrored palettes and primitives. Divergence would undermine R024’s “coherent Bento-guided system” requirement.
- **Replacing read-model structure with marketing-style hero copy** — The design direction explicitly says product-led, calm, and content-first. Hero surfaces should frame real data, not obscure it.

## Open Risks

- `PersonDetailView` may still be missing a deterministic section accessibility anchor expected by UI tests (`personDetailEncounterHistorySection`). Research found tests referencing it, while the current view emphasizes row-level anchors. This is a concrete verification risk for S04.
- The unresolved S01 relaunch recovery regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) remains outside the already-green S02/S03 proof and could still block any claim that R020 is fully retired.
- The generated Xcode project still has targeted selector/discovery fragility. Styling changes that require new test targeting strategies could make truthful proof harder, not easier.
- Cross-surface Bento consistency is partly implemented already; the biggest product risk is ending with a half-finished refresh where mobile and web feel related but not systematized.

## Technology / Framework Notes

### SwiftUI
- Directly relevant to the mobile portion of S04.
- Existing installed skill already exists in system context: `swiftui`.
- External discovery still found notable options if the user wants alternatives later:
  - `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
  - `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- These are optional; do not install unless the user asks.

### Next.js App Router
- Directly relevant to the web companion.
- No installed Next.js-specific skill was listed in system context, so external discovery is relevant.
- Most promising discovered skill by install count/relevance:
  - `npx skills add wshobson/agents@nextjs-app-router-patterns`
- Additional relevant options:
  - `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`
  - `npx skills add wsimmonds/claude-nextjs-skills@nextjs-app-router-fundamentals`

## Documentation Findings

- Next.js App Router guidance confirms that global CSS belongs in the root layout and should be reserved for app-wide styling concerns. The current companion setup already follows that pattern with `app/globals.css` imported at the app level.
- Next.js guidance also recommends direct component/page testing with Jest/RTL for App Router pages. This matches the repo’s existing node-based test approach better than inventing a browser-only verification layer for S04.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | built-in `swiftui` skill | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available |
| Next.js App Router | `wsimmonds/claude-nextjs-skills@nextjs-app-router-fundamentals` | available |

## Proposed Slice Decisions to Carry Into Execution

1. **Treat S04 as shared Bento foundation + touched-surface migration, not a broad redesign.**
2. **Preserve all identifiers and diagnostics surfaces already used by S02/S03 proof.**
3. **Use the hosted continuity script and actual executing suites as milestone proof; document any remaining R020 caveat explicitly if not retired by direct execution.**
4. **If mobile UI proof still expects missing anchors (for example in person detail), add them surgically rather than reshaping the test contract.**

## Sources

- Existing repo design direction and touched-surface code (`DESIGN_DIRECTION.md`, SwiftUI Bento files, web companion Bento files)
- Existing mobile UI proof surfaces (`AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Existing slice summaries and decisions preloaded in the unit context
- Next.js App Router CSS/testing docs via Context7 (`/vercel/next.js`)
- External skill discovery via:
  - `npx skills find "Next.js"`
  - `npx skills find "SwiftUI"`
