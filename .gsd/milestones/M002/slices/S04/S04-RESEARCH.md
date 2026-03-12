# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019** and **R020** while preserving the already-validated **R021** trust/review surfaces through the final Bento assembly. The core research takeaway is that this slice must be treated as a **design-system assembly and proof-preservation exercise**, not a broad redesign. The repo already codifies this in decisions **D048–D051**: shared iOS/web Bento primitives first, refresh only the touched M002 surfaces, and close with truthful proof that explicitly retains the unresolved mobile verification caveats unless direct execution retires them.

The implementation seam is clearer than it looked from roadmap-level context. On iOS, a real Bento foundation already exists in `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, and touched screens already compose around those primitives. On web, the matching shell exists in `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx`, and the companion routes are already shaped around the existing read-model/session seam instead of introducing a second data path. The biggest execution risk is therefore **not** how to invent a design system; it is how to preserve **proof surfaces, accessibility identifiers, and read-model/runtime boundaries** while finishing milestone-close evidence.

The main remaining research constraint is that S04 cannot truthfully “solve” R020 by visual polish. The most trustworthy integration proof is still `scripts/verify-s01-live-continuity.sh`, while targeted mobile UI coverage remains partially caveated because `-only-testing` can still return misleading `Executed 0 tests`, the older relaunch regression remains open, and S04/T03 history shows an ambiguous-match review path that was red during direct mobile verification. Any implementation or closeout work must keep those caveats explicit in artifacts.

## Recommendation

Take the already-established S04 shape literally:

1. **Preserve the shared Bento foundation as the only styling authority**
   - iOS: `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge`
   - web: `globals.css`, `BentoAppFrame`, `BentoShell`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPanel`, `BentoTimeline`
2. **Treat touched screens as composition-only refreshes** around persisted truth surfaces from S01–S03.
3. **Do not move or rename stable accessibility hooks** already referenced by mobile UI tests and web contract tests.
4. **Use milestone-close proof language that separates what is green from what is still caveated**:
   - R024: can be proven through the shared Bento system across touched mobile/web flows plus UAT
   - R019: supported by the hosted continuity script and web live-continuity tests
   - R020: still only partially supported unless direct mobile execution retires the selector/relaunch/ambiguous-review gaps

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface premium styling | `AllMyCircles/Features/Shared/Bento/*` and `web-companion/components/bento-*` | The repo already has mirrored token/primitives contracts aligned to `DESIGN_DIRECTION.md`; ad hoc styling would fragment the system and weaken R024 proof. |
| Review/detail truth state | `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState`, `PeopleOrganizationViewModel.PersonDetailSnapshot` | S03 already moved matching/detail truth into persisted/view-model seams; re-deriving UI-local state would violate D044/D047. |
| Continuity proof | `scripts/verify-s01-live-continuity.sh` | This is still the highest-signal executable proof boundary across mobile/backend/web continuity and is explicitly called out by S01–S03 summaries. |
| Web app framing | `BentoAppFrame` + `BentoShell` + route render helpers | The web companion already composes the refreshed shell without bypassing `protectAppRoute` and `lib/data/people`; new layout wrappers are unnecessary. |
| Mobile review verification hooks | Existing IDs like `draftMatchSectionTitle`, `draftMatchKeepSeparateAction`, `draftFinalizeButton`, `personDetailMergeOutcome`, `personDetailSourceKind_*`, `syncStatusBadge` | Tests already depend on these exact hooks. Any visual refresh must preserve them. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI Bento tokens. It mirrors the design doc palette closely: warm paper/elevated/subtle surfaces, graphite text hierarchy, evergreen primary accent, muted support blue, warm support tone, and restrained semantic success/warning/error.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable SwiftUI primitives: `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`. This is the intended composition layer for touched iOS screens.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — good example of the intended S04 mobile pattern: one emphasized hero card, one launcher section, card-based entrypoints, preserved identifiers (`quickAddEntryLink`, `emailSignatureEntryLink`, etc.), and no new data derivation.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already uses Bento composition while preserving the critical S02/S03 trust surfaces: import trust, match trust, diagnostics, finalize state, and stable IDs such as `draftMatchSectionTitle` and `draftMatchKeepSeparateAction`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — renders saved detail strictly from `PersonDetailSnapshot`, including merge outcome and source continuity. This is the clearest example of “refresh presentation, preserve truth seam.”
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — still carries `syncStatusBadge`, which existing UI proof uses. Any future changes must preserve that exact semantic/status anchor.
- `web-companion/app/globals.css` — mirrored web token contract. Notable choices: warm editorial background, restrained halo treatment, card hero hierarchy, tone pills/panels, and timeline primitives. This is the web equivalent of `BentoTheme.swift`.
- `web-companion/components/bento-shell.tsx` — provides `BentoAppFrame` and `BentoShell`; this is the root shell contract for the companion routes.
- `web-companion/components/bento-primitives.tsx` — shared web primitives (`BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline`) that should remain the only route-level presentation primitives for S04 work.
- `web-companion/app/(app)/people/page.tsx` — demonstrates the correct web pattern: keep `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, and `searchPeople` as the only data sources, then wrap them in Bento primitives.
- `web-companion/app/(app)/people/[id]/page.tsx` — preserves `getPersonDetail` as the authoritative seam while presenting merge/source/timeline continuity in Bento layout.
- `web-companion/app/(app)/circles/page.tsx` — keeps `getCircles` and `getSyncPanel` as the read-model seam; no page-local data model invention.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — authoritative mobile UI proof for S02/S03/S04 touched flows. It asserts the import entrypoints, review trust UI, ambiguous match state, and finalize blocking/enablement.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — authoritative detail truth surface for merged history and saved source continuity; it validates what `PersonDetailView` is allowed to present.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — contract-level proof that the web companion still renders the expected people/circles/person-detail continuity semantics.
- `web-companion/src/__tests__/people-live-continuity.test.js` — live continuity proof for hosted runtime success/failure behavior; it must remain on the existing `live-continuity` seam and structured errors.

## Constraints

- **R024 is design work attached to real surfaces, not screenshot polish.** The design direction and D032/D048 require the Bento refresh to live in shared reusable primitives and touched production screens.
- **Do not weaken local-first or runtime seam decisions.** D034/D037 still require environment-selected live vs fake/seed seams; S04 cannot bypass them for easier styling or local rendering.
- **Do not collapse trust surfaces.** D047 requires import/extraction trust and match/merge trust to remain distinct in review UI.
- **Do not re-derive data in views.** D044 and S03’s forward intelligence make `RelationshipMemoryStore` and `PeopleOrganizationViewModel.PersonDetailSnapshot` the authoritative truth seams.
- **Maintain stable accessibility identifiers.** Mobile UI tests explicitly reference `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, `phoneContactsEntryLink`, `draftMatchSectionTitle`, `draftMatchKeepSeparateAction`, `draftFinalizeButton`, `personDetailMergeOutcome`, and `syncStatusBadge`.
- **Maintain stable web continuity semantics.** Web proof still depends on `protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getCircles`, `getSyncPanel`, and the structured live runtime errors from `live-people`.
- **Do not over-claim R020.** S01, S03, and S04 plan artifacts all explicitly preserve the caveat that broad/direct mobile proof remains partially unresolved.

## Common Pitfalls

- **Styling around truth surfaces instead of through them** — Avoid introducing page-local summary state or computed trust labels. Use existing draft/detail projections and only change layout/composition.
- **Renaming semantic hooks during cleanup** — Accessibility identifiers are proof infrastructure here, not incidental implementation details. Preserve them even if the surrounding view changes from `List` to `ScrollView` or card composition.
- **Adding a second design vocabulary** — Use the existing warm paper / graphite / evergreen / warm support system. A one-off route-level or component-level palette will break the assembled feel and undercut R024.
- **Treating web local browser verification as a separate app** — `web-companion/server.mjs` mirrors the App Router shell for local verification. Keep it aligned with route composition instead of inventing an alternate local-only shell.
- **Mistaking green targeted `xcodebuild` output for executed proof** — The repo still has the selector/discovery quirk. Treat any `Executed 0 tests` result as caveated, not as full closure.
- **Using visual refresh to hide failure visibility** — Sync failure summaries, retry counts, ambiguous guidance, diagnostics, and merge/source continuity must remain visible and inspectable under the refreshed shell.

## Open Risks

- **Direct mobile verification remains fragile.** `AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave` is the highest-risk touched proof surface because S04/T03 history reported ambiguity-path instability even though the visual Bento changes were not the root cause.
- **Relaunch recovery is still an open milestone caveat.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains unresolved and should still appear in milestone-close truth language.
- **Generated-project test discovery remains unreliable.** Selector-only runs can report success with `Executed 0 tests`, which can create false confidence during closeout.
- **Cross-surface drift risk.** The iOS tokens and web CSS tokens are mirrored manually, not generated from one shared package, so future changes can drift if both sides are not updated together.
- **Browser/UAT shell drift risk.** `server.mjs` mirrors the Bento shell for local verification; if route composition changes without keeping the mirror aligned, browser verification can become stale or misleading.

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research implication: implementation must focus on touched mobile and web flows only, via shared tokens/primitives and real screen composition.

### Supporting
- **R019 — Production-ready backend continuity**
  - Supported through preserved hosted continuity proof and web/mobile continuity surfaces; S04 must not regress the live/fake runtime seam.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Supported only partially. S04 can preserve or strengthen truthful proof boundaries, but it cannot claim full retirement unless direct execution proves the remaining issues gone.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated by S03; S04 must preserve those trust surfaces visually and semantically.

## Skills Discovered

Installed skills already relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend/web UI design | `frontend-design` | installed |
| Component systems / design tokens | `building-components` | installed |
| React / Next.js quality patterns | `vercel-react-best-practices` | installed |
|

Promising not-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — 8K installs |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — 2.7K installs |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — 7.8K installs |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — 2.9K installs |
| Design tokens | `dylanfeltus/skills@design-tokens` | available — 77 installs |

Suggested install commands if the user wants them later:

- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add dylanfeltus/skills@design-tokens`

## Sources

- Bento styling should use a restrained neutral foundation, one deep accent, one warm support color, and one premium hero area per screen rather than generic AI gradients or many competing highlights. (source: `DESIGN_DIRECTION.md`)
- S04’s official proof boundary already limits truthful verification to the hosted continuity script, executing mobile import/match/detail suites, and executing web continuity/contract suites while explicitly retaining the relaunch/selector caveat. (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- The repo’s decisions lock S04 to shared Bento primitives first and milestone-close honesty over cosmetic greenwashing: D048, D049, D050, D051. (source: `.gsd/DECISIONS.md`)
- The authoritative SwiftUI Bento token contract is implemented in `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`; the authoritative SwiftUI primitive layer is in `AllMyCircles/Features/Shared/Bento/BentoCard.swift`. (source: local code)
- The web Bento shell and primitive contract live in `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx`. (source: local code)
- Mobile review proof still depends on stable identifiers exposed by `DraftReviewView` and exercised by `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`. (source: local code)
- Saved-detail merge/source truth still depends on `PeopleOrganizationViewModelTests` and `PersonDetailView` consuming `PersonDetailSnapshot` rather than inventing view-local state. (source: local code)
- Web continuity proof still depends on the existing session/data seam and structured live runtime failures in `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `web-companion/src/__tests__/people-live-continuity.test.js`. (source: local code)
