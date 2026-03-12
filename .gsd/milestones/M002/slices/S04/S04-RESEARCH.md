# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019** and **R020** at milestone-close. In practice, that means this slice is not just a visual pass. It must assemble the already-proven M002 runtime seams into one coherent Bento-guided system across the touched mobile and web flows **without damaging the truth surfaces and proof surfaces established in S01–S03**. The codebase already contains a substantial Bento foundation on both iOS and web: shared SwiftUI tokens and primitives live under `AllMyCircles/Features/Shared/Bento/`, and the web companion already mirrors that system through `web-companion/app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx`. The main execution risk is therefore less “how do we design Bento?” and more “how do we preserve diagnostic fidelity, accessibility identifiers, and existing test seams while composing the refreshed milestone proof honestly?”

The slice’s highest-risk requirement support is **R020**. S01 and S03 both recorded that the milestone still carries a real mobile proof gap: the relaunch recovery regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` and the generated-project `-only-testing` selector quirk that can produce false-green `Executed 0 tests`. S04 research should therefore treat all style work as subordinate to truthful verification. The most trustworthy execution surface remains `bash scripts/verify-s01-live-continuity.sh` for hosted continuity, plus the executing import/review/detail tests that target real saved-draft and persisted detail seams. The slice should not claim “milestone proof complete” unless the mobile red paths are either directly retired by execution or explicitly retained as caveats.

## Recommendation

Take an **assembly-first** approach, not a redesign-first approach:

1. **Reuse the existing Bento system** rather than inventing a second token layer or bespoke screen styling.
2. **Treat stable IDs and persisted trust surfaces as immutable contracts** while refreshing composition.
3. **Anchor milestone-close proof to already-executing seams**: hosted continuity script, targeted import/review/detail tests, and the web node-runner continuity tests.
4. **Do not overclaim R020**. If the relaunch regression or selector/discovery issue still exists, the summary must preserve that caveat explicitly.

This approach fits the codebase reality. `DraftReviewView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`, `PeopleHomeView.swift`, `CaptureHomeView.swift`, and the web companion routes already embody the Bento direction and preserve the core M002 data/trust seams. S04 execution should therefore focus on tightening consistency and documenting the assembled proof boundary, not replacing validated S01–S03 behavior with new abstractions.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile styling primitives | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift` | Already encodes the palette from `DESIGN_DIRECTION.md`, supports light/dark mode, and is used by the touched SwiftUI screens. |
| Shared web Bento shell/primitives | `web-companion/components/bento-shell.tsx`, `bento-primitives.tsx`, `app/globals.css` | Already matches the mobile Bento token system and keeps the web companion on one design vocabulary. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | S01/S03 identify this as the highest-signal trustworthy integration proof surface. |
| Persisted match/review truth | `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState`, projected through `CaptureFlowViewModel` and `DraftReviewView` | S03 made store-owned matching authoritative; re-deriving match state in UI would break trust and observability. |
| Saved detail continuity truth | `PeopleOrganizationViewModel.PersonDetailSnapshot` rendered by `PersonDetailView` | S03 intentionally moved saved merge/source continuity into projected snapshots instead of view-local reconstruction. |
| Web live-read seam | `web-companion/lib/data/people.ts` + `web-companion/lib/data/live-people.ts` | S01 established the environment-selected live/seed seam; S04 should style around it, not bypass it. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI Bento token contract. It matches the palette in `DESIGN_DIRECTION.md` almost exactly: warm paper light mode, graphite dark mode, restrained evergreen/support/warm accents, and semantic success/warning/danger tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable mobile composition primitives: `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`. Reuse these for all touched screens instead of local ad hoc fills/borders.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses a single hero/status card plus grouped launcher sections. Important IDs to preserve: `quickAddEntryLink`, `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, `phoneContactsEntryLink`, `businessCardEntryLink`, `eventBadgeEntryLink`, `reviewCurrentDraftLink`, `captureValidationBlockers`.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — critical trust surface. It is already separated into **Identity**, **Encounter context**, **Capture source** (“Import trust”), **Possible existing matches** (“Match trust”), **Diagnostics**, and **Finalize**. This split directly implements S03 decision D047 and must not be collapsed into a single blended summary.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already expresses a Bento hero plus sections for recovery, recall, recent people, and recall results. Critical recovery anchor: `recoveredDraftRow`, which S01 identifies as fragile for relaunch proof.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — renders the authoritative saved-memory truth surface: encounter history, merge continuity, and source captures. Key proof hooks include `personDetailView`, `personDetailEvent`, `personDetailEncounterRow_*`, `personDetailSource_*`, `personDetailMergeOutcome`, `personDetailMergeMessage`, `personDetailSourceCaptureRow_*`.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already composes sync status as Bento hero/details/failure/retry sections while preserving failure IDs like `syncFailurePhaseLabel`, `syncFailureCodeLabel`, `syncFailureSummaryLabel`, `syncRetryButton`.
- `web-companion/app/globals.css` — authoritative web token layer. It already mirrors mobile palette choices and design direction with one hero area, soft cards, restrained pills, and warm halos.
- `web-companion/components/bento-shell.tsx` — shared web frame and hero shell. Use it as the only shell-level composition for touched web routes.
- `web-companion/components/bento-primitives.tsx` — shared web card/list/panel/pill/timeline primitives. Reuse rather than hand-rolling page-specific card variants.
- `web-companion/app/(app)/people/page.tsx` — overview route already stays on `getRecentPeople`, `getSyncPanel`, and `searchPeople`. Styling changes must preserve these existing data seams and any `data-testid` hooks like `syncStatusBadge`, `syncLastSyncedLabel`, `syncFailureCodeLabel`.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route already preserves merged timeline and source continuity through `getPersonDetail`; keep this seam intact.
- `web-companion/app/(app)/circles/page.tsx` — circles route already mirrors the Bento shell while preserving `getCircles` / `getSyncPanel` seams.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — authoritative mobile UI proof for new import entrypoints and ambiguous match review. Any UI restyle must preserve identifiers like `draftSourceProvenanceTitle`, `draftSourceProvenanceValue`, `draftMatchSectionTitle`, `draftMatchGuidanceText`, `draftFinalizeButton`, `draftMatchKeepSeparateAction`, `draftMatchCandidateCard_0`, and `draftMatchAmbiguousMessage`.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the still-open relaunch regression in `testFixtureScanReviewRecoversDraftStateAfterRelaunch`. S04 should treat this as an active milestone-close risk, not historical noise.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — authoritative unit-level proof for imported-source normalization and persisted ambiguous matching behavior. It confirms the store-owned contract: ambiguous drafts should block finalize until explicit merge/keep-separate choice.
- `DESIGN_DIRECTION.md` — explicitly warns against neon/AI-tooling aesthetics and prescribes one hero moment per screen, restrained color, and composition-driven premium feel. The current Bento tokens already align strongly with it.

## Constraints

- **R024 is scoped to touched M002 surfaces only.** Do not broaden refresh work into unrelated app areas; keep styling attached to `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, `SyncStatusView`, and the touched web companion routes.
- **Local-first behavior remains non-negotiable.** S04 must not introduce any design/state change that makes backend connectivity a prerequisite for capture or review.
- **Persisted trust and diagnostics remain primary.** Import diagnostics, match attention state, merge outcome summaries, sync failure details, and web structured live-continuity errors are the real product seams. Styling must wrap them, not replace them.
- **Stable accessibility identifiers are part of the proof contract.** Existing test IDs on mobile and `data-testid`/semantic structure on web should be preserved.
- **The S01 hosted boundary is still intentionally narrow.** The truthful live proof is contact/source-capture centric; S04 should not imply full hosted continuity for circles, events, or independent encounters unless execution proves it.
- **Generated-project `xcodebuild -only-testing` remains unreliable.** Green output with `Executed 0 tests` is not sufficient proof.
- **The relaunch recovery issue remains real until retired.** `recoveredDraftRow` is both a product surface and a proof surface; changes to it are high-risk.

## Common Pitfalls

- **Collapsing import trust and match trust into one visual summary** — Avoid this. S03 explicitly separated these cards because source uncertainty and duplicate-match uncertainty are different trust problems. Keep `DraftReviewView` sections separate.
- **Breaking stable identifiers during cosmetic cleanup** — Avoid renaming or removing IDs exercised by `AdditionalIngestionSourcesUITests`, `CaptureReviewFlowUITests`, saved-detail tests, or web continuity assertions.
- **Overstating milestone-close proof because the UI looks finished** — Avoid closing R020 based on visuals or partial green runs. Require executed proof or keep the caveat.
- **Introducing page-local Bento variants** — Avoid bespoke web/mobile cards, pills, or shells that drift from `BentoTheme` / `bento-primitives.tsx`.
- **Bypassing projected detail/review seams** — Avoid reading raw store state directly in views when `CaptureFlowViewModel` and `PeopleOrganizationViewModel.PersonDetailSnapshot` already own those projections.
- **Treating `npm run test:e2e -- live-continuity` as browser E2E** — S01 established that this repo truthfully routes through node-runner tests, not a browser harness. Keep documentation honest.

## Open Risks

- The relaunch recovery path in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` may still break milestone-close proof even if the refreshed UI is visually coherent.
- The ambiguous review path can regress if the refreshed `DraftReviewView` changes layout/section visibility in ways the seeded UI tests no longer reach reliably.
- The mobile proof story is still vulnerable to `-only-testing` discovery quirks. If slice-close verification depends on a selector shape that reports `Executed 0 tests`, the proof is not truthful.
- Web companion styling is comparatively stable, but there is still risk of drifting away from the existing App Router/data seam if shell work is mixed with data refactors.
- Human/UAT for “premium Bento feel” is inherently subjective unless constrained; use `DESIGN_DIRECTION.md` criteria: one hero/status moment per screen, calm hierarchy, restrained accents, preserved diagnostics.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed / available |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discovered, not installed |
| Next.js App Router | `vercel-react-best-practices` | installed / available |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discovered, not installed |
| Supabase / hosted Postgres continuity context | `supabase/agent-skills@supabase-postgres-best-practices` | discovered, not installed |

## Sources

- M002 slice ownership and proof expectations come from the milestone roadmap/context and the preloaded S04 plan: S04 directly owns R024 and supports R019/R020 at milestone close. (source: preloaded milestone context)
- S01 summary established the most trustworthy continuity proof surface and the still-open relaunch/selector caveat. (source: preloaded `S01-SUMMARY.md`)
- S02 summary established that additional-ingestion UI tests now actually execute and are safe to use as a truthful regression surface. (source: preloaded `S02-SUMMARY.md`)
- S03 summary established that persisted draft match state and `PersonDetailSnapshot` are now the authoritative truth surfaces for review/detail. (source: preloaded `S03-SUMMARY.md`)
- `DESIGN_DIRECTION.md` defines the warm paper + evergreen + graphite Bento direction and explicitly recommends one premium hero moment per screen. (source: `DESIGN_DIRECTION.md`)
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` confirms the iOS token palette already matches the design direction and supports light/dark mode semantically. (source: local code)
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` confirms reusable SwiftUI composition primitives already exist and should be reused. (source: local code)
- `CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, and `SyncStatusView.swift` show that the touched mobile surfaces already use Bento composition and preserve stable accessibility identifiers. (source: local code)
- `web-companion/app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` show that the web companion already has a parallel Bento token/shell system. (source: local code)
- `web-companion/app/(app)/people/page.tsx`, `people/[id]/page.tsx`, and `circles/page.tsx` show that refreshed web routes already stay on the established data seams and expose continuity/sync detail semantically. (source: local code)
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` and `CaptureReviewFlowUITests.swift` identify the identifiers and seeded flows most likely to break if S04 styling is careless. (source: local code)
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` confirms the store-owned ambiguous finalize-block contract that S04 must not accidentally weaken through UI changes. (source: local code)
