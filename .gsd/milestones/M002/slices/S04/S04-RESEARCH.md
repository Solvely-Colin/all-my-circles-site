# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at the milestone-assembly level. The codebase is already partially prepared for this slice: both iOS and web now have a shared Bento vocabulary in place, the major M002 user-visible flows are already routed through Bento-styled surfaces, and the highest-signal integration proof surface is still `scripts/verify-s01-live-continuity.sh`. The real S04 job is therefore not inventing a design system from scratch, but finishing the refresh coherently across the touched surfaces, tightening proof around the assembled mobile/web story, and being truthful about the remaining selector/relaunch caveat from S01.

The strongest implementation direction is to treat S04 as an **assembly-and-proof slice**, not a broad redesign. Reuse the existing Bento tokens/primitives on iOS (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`) and web (`globals.css`, `bento-shell.tsx`, `bento-primitives.tsx`) to finish the flows already touched by S02/S03: capture launcher/import/review, people recall/detail/recovery, sync status, and companion people/circles/person detail. On proof, anchor milestone-close evidence on **executed integration surfaces** and **stable accessibility/read-model seams**, not on the still-fragile targeted `xcodebuild -only-testing` selectors.

## Recommendation

Take a **three-track S04 approach**:

1. **Finish the Bento refresh only on touched M002 surfaces**
   - iOS: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, plus any lightweight supporting surfaces directly entered from those flows.
   - Web: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx` via the existing Bento shell/primitives.

2. **Preserve the already-proven data seams**
   - Do not bypass `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, `getRecentPeople`, `getPersonDetail`, `getSyncPanel`, or `searchPeople` just to get prettier UI.
   - S04 should style and assemble around those seams, because those are already the trustworthy projection boundaries established by S01–S03.

3. **Close with truthful assembled proof, not aspirational proof**
   - Use `bash scripts/verify-s01-live-continuity.sh` as the primary live continuity regression.
   - Use existing mobile UI tests (`AdditionalIngestionSourcesUITests`, `ContextualRecallUITests`, `AccountSyncStatusUITests`, and whatever broad UI execution is still truthful) to show assembled user-facing proof.
   - Explicitly record that the targeted selector/discovery quirk and scan-relaunch regression remain risks unless repaired during S04, rather than letting a 0-executed run masquerade as green proof.

## Active requirements this slice owns or supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary S04 deliverable.
  - Needs coherent token/component usage across the touched mobile and web surfaces, not one-off styling.

### Supporting
- **R019 — Production-ready backend continuity**
  - S04 must prove the refreshed assembled flows still sit on the live mobile/backend/web continuity path from S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 does not own the original seam fixes, but milestone-close proof depends on retiring or truthfully replacing the remaining caveats.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and present S03’s trust surfaces more clearly; it must not flatten them into decorative UI.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` | Already defines palette, spacing, radii, confidence tones, and section/card primitives reused across current M002 iOS screens. |
| Web Bento shell | `web-companion/components/bento-shell.tsx`, `bento-primitives.tsx`, `app/globals.css` | Already provides a matching web shell, hero cards, pills, panels, lists, and tokenized CSS variables. |
| Capture/review truth | `CaptureFlowViewModel` + `DraftReviewView` | S03 made persisted draft match/import state authoritative; S04 should style around it, not replace it with local UI state. |
| Saved detail truth | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView` | This is now the authoritative saved-memory presentation seam for merge/source continuity. |
| Live continuity regression | `scripts/verify-s01-live-continuity.sh` | Highest-signal executed integration proof in the milestone so far; reports mobile/web/smoke phases separately. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative iOS Bento palette/tokens; already aligned to calm warm canvas, elevated cards, and semantic tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS primitives for hero cards, sections, confidence badges, and field surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero, section, and launcher-card patterns; good reference for S04 consistency.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already separates identity, encounter, import trust, match trust, diagnostics, and finalize sections; preserve this separation.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — contains recovery, recall, recent-people, recall-results, and empty-state shells with stable accessibility identifiers.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-detail surface for encounter history, source continuity, and merge outcome messaging.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already projects sync diagnostics with Bento sections/cards while preserving retry and failure visibility.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — preserves user-facing summary strings, failure-phase/code labels, retry state, and pending-count truth; styling must not obscure these fields.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — authoritative projection for recent people, recall results, empty recall diagnostics, circle options, person detail snapshots, and merge/source summaries.
- `web-companion/app/(app)/people/page.tsx` — current Bento-styled people overview page; preserves `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — current Bento-styled person detail page; preserves `getPersonDetail` seam and grouped timeline/source continuity rendering.
- `web-companion/app/(app)/circles/page.tsx` — current Bento-styled circles page; preserves `getCircles` and `getSyncPanel` seams.
- `web-companion/lib/data/people.ts` — authoritative web read-model seam for seed/live selection and companion snapshot structure.
- `web-companion/lib/data/live-people.ts` — authoritative live web continuity adapter and structured error surface (`sync.live.*`).
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the still-important quick-add finalize proof and the unresolved relaunch recovery test.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — stable user-facing proof surface for people recall and navigation to person detail.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — stable user-facing proof surface for sync states and attention details.
- `scripts/verify-s01-live-continuity.sh` — milestone’s most trustworthy continuity command today.

## Constraints

- **Local-first must remain intact.** S04 cannot make premium styling depend on live auth/backend state; R002/D002 still apply.
- **Do not bypass proven seams.** S04 should not create alternative data loaders or view-local truth models for match/review/sync/detail.
- **Trust surfaces must stay separate.** S03 explicitly separated import trust and match trust in `DraftReviewView`; collapsing them into one “nice” card would regress R021.
- **Failure visibility is non-negotiable.** `SyncStatusViewModel.failureSummary`, phase/code labels, and web `sync.live.*` errors must remain legible.
- **Proof must be truthful.** Targeted `xcodebuild -only-testing` still has a known 0-executed selector quirk; do not rely on those commands without execution evidence.
- **S04 is scoped to touched surfaces.** Avoid turning this into an app-wide visual rewrite beyond M002 flows.

## Common Pitfalls

- **Cosmetic refresh that ignores established boundaries** — Avoid introducing duplicated layout/data logic just to support a new visual treatment. Reuse the view models and read-model functions already in place.
- **Flattening trust diagnostics into generic copy** — `DraftReviewView` has distinct import diagnostics, match attention state, and finalize blockers. Keep those as visibly distinct surfaces.
- **Assuming web proof is browser-E2E-based** — In this repo, truthful executable proof is still node/test-runner based for the web companion. Keep using the actual runnable contracts.
- **Treating green `xcodebuild` output as enough** — Some selector shapes can still return success with `Executed 0 tests`. Check execution counts or rely on the continuity script plus known real UI suites.
- **Breaking accessibility identifiers during restyling** — Current UI tests rely on stable IDs like `recoveredDraftRow`, `peopleRecallQueryField`, `syncStatusBadge`, `draftFinalizeButton`, `personDetailEvent`, etc.
- **Overfitting to seeded data only** — S04 proof must still exercise the live continuity path from S01, not only the seeded companion snapshots.

## Open Risks

- The unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` regression may still block a fully clean milestone-close mobile UI proof unless repaired or explicitly replaced with stronger truthful proof.
- The Xcode selector/discovery quirk may continue to create false-green targeted runs for capture/recall/sync suites.
- The web companion currently has a strong Bento shell, but the route set is intentionally narrow; S04 should be careful not to claim a broader workspace refresh than actually shipped.
- Because much of the Bento work already exists, S04 risks becoming under-specified unless it defines what “assembled milestone proof” means across mobile + web + live continuity.

## Slice-specific research findings

### 1) S04 starts from a partially-built Bento system, not a blank slate
The repo already contains shared Bento tokens/primitives on both platforms:
- iOS: `BentoTheme`, `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`
- Web: `globals.css` token variables plus `BentoShell`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline`

This changes the implementation question from “how do we introduce Bento?” to “which M002 surfaces still need coherence, and where are the remaining mismatches?”

### 2) The most important user-facing iOS surfaces are already structurally aligned
The current iOS screens most relevant to S04 all already use Bento framing:
- `CaptureHomeView`
- `DraftReviewView`
- `PeopleHomeView`
- `PersonDetailView`
- `SyncStatusView`
- `CirclesHomeView`

So S04 likely needs to focus on:
- consistency of hierarchy and spacing across these screens,
- premium finishing details rather than wholesale replacement,
- preserving stable identifiers and state presentation,
- verifying the assembled flow from capture/review → people/recall/detail → sync.

### 3) The best mobile proof surfaces for assembled flow are already identifiable
Current strongest mobile UI surfaces:
- `ContextualRecallUITests.swift` — recent people, recall query, filters, no-match diagnostics, navigation to detail
- `AccountSyncStatusUITests.swift` — local-only/healthy/attention sync state proof
- `CaptureReviewFlowUITests.swift` — quick-add save blocker and save/detail proof; relaunch recovery still red
- `AdditionalIngestionSourcesUITests.swift` from S02/S03 — imported-source entrypoints, match review, and keep-separate flow

Together these are enough to express a milestone-close assembled story if the relaunch gap is either fixed or explicitly called out.

### 4) The web companion already preserves the right seam boundaries
The current web pages read directly from the established data seam:
- `getRecentPeople`
- `getSyncPanel`
- `searchPeople`
- `getPersonDetail`
- `getCircles`

And runtime selection remains in `people.ts` / `live-people.ts`. That means S04 should avoid “design-only mock” pages or any styling layer that sidesteps these functions.

### 5) The milestone’s highest-signal proof command remains S01’s continuity script
`scripts/verify-s01-live-continuity.sh` runs:
- mobile live backend contract
- web live continuity integration
- live continuity smoke flow

This is still the cleanest integrated proof surface because it:
- actually executes real tests,
- reports failures by phase,
- validates the live path rather than only seed data.

S04 should likely adopt it as the backbone of milestone-close proof and pair it with the strongest executed mobile UI suites.

## Suggested S04 verification shape

Use a milestone-close verification mix like this:

1. **Live continuity backbone**
   - `bash scripts/verify-s01-live-continuity.sh`

2. **Mobile assembled UI proof**
   - targeted execution of real user-facing suites that actually run, likely including:
     - `AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
     - `AllMyCirclesUITests/People/ContextualRecallUITests`
     - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
     - `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests` if the relaunch failure is fixed or split truthfully

3. **Web route/read-model proof**
   - existing node-runner tests for people sync continuity and live continuity
   - optionally visual/manual verification only if backed by actual local route rendering and not used as the sole proof surface

4. **Artifact proof for R024**
   - cite shared token/component files and the specific touched surfaces using them on both iOS and web
   - avoid “looks nicer” as the only evidence

## Skills discovered

Installed / already available in system prompt:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI / iOS app surfaces | `swiftui` | installed |
| Premium UI design / Bento styling direction | `frontend-design` | installed |
| React / Next.js performance guidance | `vercel-react-best-practices` | installed |

Promising not-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Tailwind CSS | `josiahsiegel/claude-plugin-marketplace@tailwindcss-advanced-layouts` | available, but likely lower relevance here because this web companion currently uses tokenized CSS rather than Tailwind |

## Recommended skills to follow during execution

- **Use `frontend-design`** for the Bento-premium finishing pass on mobile/web surfaces.
- **Use `swiftui`** if S04 implementation materially changes SwiftUI structure or interaction patterns across the touched iOS flows.
- **Use `vercel-react-best-practices`** only if the web companion pages/components are being refactored enough to benefit from React/Next conventions; it is secondary to the design/system work.

## Sources

- Milestone ownership, risks, and proof goals (source: preloaded `M002-ROADMAP.md`)
- Milestone scope, completion class, and active requirement mapping (source: preloaded `M002-CONTEXT.md`)
- Slice dependencies and forward intelligence for S01–S03 (source: preloaded `S01-SUMMARY.md`, `S02-SUMMARY.md`, `S03-SUMMARY.md`)
- Research template structure (source: `~/.gsd/agent/extensions/gsd/templates/research.md`)
- Frontend design execution guidance (source: installed skill `frontend-design`)
- Existing iOS Bento token/primitives and touched screens (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing UI proof surfaces and remaining relaunch risk (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Existing web Bento shell/primitives and route seams (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`)
- Current live continuity verification command (source: `scripts/verify-s01-live-continuity.sh`)
- External skill discovery for SwiftUI, Next.js, and Tailwind CSS (source: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Tailwind CSS"`)
