# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone assembly time. The slice is not just visual polish: it must prove that the shared Bento refresh wraps the already-shipped truth surfaces from S01–S03 without weakening hosted continuity, imported-source review, conservative matching, saved-memory detail projection, or sync diagnostics. The strongest execution strategy is to treat the existing persisted/runtime seams as fixed and style around them via shared primitives and shell components, not by introducing new view-local state, alternate data mappers, or screenshot-only proof.

The codebase already reflects the intended S04 architecture. On iOS, `BentoTheme.swift` and `BentoCard.swift` provide a real reusable token/primitives layer, and the touched M002 views (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, `SyncStatusView`) are structured around one hero/status card plus calmer grouped sections. On web, `app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` provide the matching warm-paper / graphite / evergreen system, and the companion routes keep reading through the existing `lib/data/people.ts` / `live-people.ts` seams. The main risk is not “how to design Bento,” but whether final proof overstates confidence despite still-open mobile verification gaps. Research therefore points to an execution rule: **preserve IDs and persisted semantics, lean on the hosted continuity script and existing node tests for proof, and keep the mobile relaunch/selector/ambiguous-review caveats explicit until directly retired by execution.**

## Recommendation

Take a **wrap-don’t-reinvent** approach:

1. Use the existing Bento token and primitive layers as the only styling foundation on both platforms.
2. Refresh only the milestone-touched surfaces named in `S04-PLAN.md`.
3. Preserve all stable accessibility identifiers and persisted trust/diagnostic sections, especially in `DraftReviewView` and `PersonDetailView`.
4. Treat `scripts/verify-s01-live-continuity.sh` plus the existing mobile/web contract suites as the authoritative proof boundary.
5. Document R020 as still open whenever mobile proof is partial, red, or 0-executed.

Why: this matches the project’s established patterns from S01–S03, fits Decision D032 plus the S04 plan, and avoids the biggest S04 failure mode: a premium-looking restyle that quietly breaks trustworthy review/detail proof or hides remaining verification gaps.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-platform premium visual system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx` | These already encode the approved palette, spacing, hero/card hierarchy, and status tones aligned with `DESIGN_DIRECTION.md`. |
| Hosted continuity milestone proof | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy executed integration proof in M002 because it runs real mobile hosted contract tests plus real web continuity tests and reports phases separately. |
| Imported-source review truth | `DraftReviewView.swift` + `CaptureFlowViewModel` persisted draft state | Import trust, match trust, diagnostics, and finalize readiness are already separated and persisted; rebuilding this in the view would weaken R021/R010. |
| Saved merge/source continuity detail | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView.swift` | The detail surface already projects merged history and source summaries truthfully; S04 should style this projection, not re-derive it. |
| Companion route composition | `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx` | These routes already sit on the established session and read-model seam. Expanding them is safer than introducing a second shell or alternate fetch path. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative iOS token system. The light/dark palette matches `DESIGN_DIRECTION.md` almost exactly: warm paper light theme, graphite dark theme, restrained evergreen primary accent, muted support blue, and warm status surfaces.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI primitives for cards, sections, confidence badges, and field surfaces. Reuse these instead of per-screen backgrounds/borders.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — good model for a single hero card plus grouped entry cards. Preserve the capture entry accessibility identifiers (`quickAddEntryLink`, `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, `phoneContactsEntryLink`, etc.).
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the highest-risk S04 surface. It already separates:
  - identity
  - encounter context
  - import trust
  - match trust
  - diagnostics
  - finalize
  This separation is required by S03 and should not be collapsed into one summary card.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — shows the intended “one hero/status moment per screen” pattern plus recovery, recall, and recent/results sections. It also carries the unresolved relaunch-proof anchor via `recoveredDraftRow`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — preserves stable identifiers for encounter rows, source rows, merge outcome, and memberships. This is the main truth surface for S03 outputs during S04.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — proves Bento can wrap failure visibility without hiding retry/failure metadata. Follow this pattern for any status-heavy composition.
- `web-companion/components/bento-shell.tsx` — root companion shell with primary nav, premium top bar, hero framing, and warm halos. Best reusable frame for S04 and later M003 workspace growth.
- `web-companion/components/bento-primitives.tsx` — lightweight presentational primitives (`BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline`). Reuse instead of inventing route-local wrappers.
- `web-companion/app/globals.css` — tokenized CSS variables and layout system. It mirrors the Swift palette and establishes reusable card/grid/panel/list/timeline patterns.
- `web-companion/app/(app)/people/page.tsx` — good example of route composition that preserves the current data seam while giving Bento hierarchy to sync diagnostics, metrics, recency, and search.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route that keeps merged timeline and source continuity visible through `getPersonDetail`, not view-local reconstruction.
- `web-companion/app/(app)/circles/page.tsx` — circles route that proves Bento can be applied to non-detail read views while retaining sync visibility and seam honesty.
- `scripts/verify-s01-live-continuity.sh` — authoritative integration harness. Use it first before digging into lower-level failures.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — authoritative UI proof for imported-source entry/review surfaces, but currently fragile on the ambiguous-match seeded path.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — authoritative unit proof for imported draft state, match loading, and ambiguous finalize blocking.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — authoritative saved-detail projection proof for encounters, source summaries, and merge outcomes.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative web contract/live continuity proof. Important finding: despite names like `test:e2e`, this repo’s truthful proof is node-based, not browser-E2E-first.

## Constraints

- **R024 is scoped to touched M002 surfaces, not the entire product.** The refresh should focus on capture, review, people, detail, circles, sync, and corresponding companion routes, not expand into unrelated product-wide redesign.
- **Local-first truth remains non-negotiable.** S04 must not make backend availability prerequisite to using or styling core flows.
- **Do not bypass existing seams.** Web must continue through `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and live adapter routing through `lib/data/people.ts` / `live-people.ts`.
- **Do not replace persisted trust surfaces with styling.** Import diagnostics, match candidates/decisions, merge outcomes, sync failure summaries, retry counts, and continuity error codes remain the primary observability surfaces.
- **Accessibility identifiers are part of the proof contract.** `draftMatchKeepSeparateAction`, `draftFinalizeButton`, `draftSourceProvenanceValue`, `personDetailMergeOutcome`, `syncStatusBadge`, `recoveredDraftRow`, and similar IDs must survive composition changes.
- **R020 is still open.** Research must assume milestone-close proof remains partial unless direct execution retires the relaunch regression, ambiguous-review failures, and selector/discovery caveat.
- **Do not trust green `xcodebuild` output blindly if it reports `Executed 0 tests`.** This is a known project-level quirk documented since S01/S03.

## Common Pitfalls

- **Collapsing trust surfaces into one premium summary** — Avoid blending import trust, match trust, diagnostics, and finalize readiness. `DraftReviewView.swift` already encodes the correct separation from S03.
- **Styling around stale or alternate data models** — Avoid view-local match heuristics or reconstructed detail summaries. The authoritative boundaries are `RelationshipMemoryStore` and `PeopleOrganizationViewModel.PersonDetailSnapshot`.
- **Adding a fake visual proof harness** — Avoid screenshot-only or preview-only “Bento verification.” The plan explicitly requires real executing contract/UI/browser proof.
- **Overstating milestone completion from web green tests alone** — Web proof is strong, but S04 still supports R020 and cannot claim it is retired while mobile ambiguous-review/relaunch issues remain.
- **Breaking test hooks during restyle** — Any renamed or removed accessibility identifier can silently destroy truthful UI proof while making the UI look better.
- **Assuming `npm run test:e2e` is browser automation in this repo** — It is routed through the existing node-runner mapping. Treat those results honestly as node-based contract/integration proof.
- **Turning Bento into color-churn** — `DESIGN_DIRECTION.md` is explicit: premium feel should come more from hierarchy, spacing, restraint, and one hero moment than from lots of colored pills or gradients.

## Open Risks

- **Mobile proof may stay partial even if the refresh is visually successful.** The targeted ambiguous-review unit/UI paths were already documented as red or fragile in S04 summary material.
- **The relaunch recovery anchor remains structurally fragile.** `PeopleHomeView.swift` still exposes `recoveredDraftRow`, but S01 documented that the scanned-draft relaunch recovery path itself was unstable.
- **Generated-project selector behavior can still produce false confidence.** Any milestone-close note must distinguish actually executed tests from selector-shape success with 0 runs.
- **Web and local server route duplication may drift.** `server.mjs` mirrors the Bento shell language; if it diverges from the App Router pages, browser/UAT can become misleading.
- **Cross-platform Bento drift in later milestones.** S04’s token alignment is good, but future work should continue using the shared palette/primitives rather than adding route-local exceptions.

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove the touched iOS and web routes visibly embody the Bento direction using reusable tokens/primitives.
  - Research implication: success depends on shared componentization and restrained hierarchy, not isolated screen polish.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must not regress S01’s hosted continuity seam during the refresh.
  - Research implication: always use `scripts/verify-s01-live-continuity.sh` as the first regression check after UI/system changes.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports milestone-close proof but does not own the original runtime bugs. It must keep the remaining caveats explicit.
  - Research implication: use truthful wording and distinguish executed vs non-executed proof.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 must preserve S02/S03’s trust surfaces through the visual refresh.
  - Research implication: `DraftReviewView` and `PersonDetailView` should be treated as product-truth surfaces first, design surfaces second.

## Skill Discovery

Installed skills directly relevant to S04 work:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend / UI design | `frontend-design` | installed |
| Motion / interaction review | `design-motion-principles` | installed |
| Web quality verification | `web-quality-audit` | installed |
| Playwright/tooling internals | `playwright-dev` | installed |

Promising non-installed skills found via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available — install with `npx skills add microsoft/playwright-cli@playwright-cli` |

## Sources

- S04 slice contract, proof boundary, and touched files (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- Bento palette, hierarchy, and anti-pattern guidance (source: `DESIGN_DIRECTION.md`)
- iOS Bento token system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- iOS reusable Bento primitives (source: `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Capture launcher composition and preserved entrypoint IDs (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`)
- Review trust-surface separation and finalize semantics (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`)
- Recovery/recall/recent-people composition and relaunch anchor (source: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`)
- Saved person detail projection and merge/source continuity hooks (source: `AllMyCircles/Features/People/Views/PersonDetailView.swift`)
- Sync diagnostics presentation on Bento primitives (source: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web Bento shell and primitives (sources: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Companion people/circles/detail routes and continued seam usage (sources: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Mobile imported-source UI proof and fragile ambiguous-review path (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`)
- Imported-source/matching unit proof (source: `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`)
- Saved-detail projection proof (source: `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`)
- Web continuity contract/integration proof (sources: `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`)
- Hosted continuity verification harness (source: `scripts/verify-s01-live-continuity.sh`)
- Existing slice closeout boundary and still-open caveats (source: `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`)
