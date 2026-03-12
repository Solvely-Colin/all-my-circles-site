# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024** and supports final closeout confidence for **R019** and **R020**. The codebase is already partway into the Bento direction rather than starting from zero: iOS has a real shared `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and multiple touched M002 screens (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`) already using those primitives. The web companion also already has a parallel Bento layer via `globals.css`, `bento-shell.tsx`, and `bento-primitives.tsx`, with the `people`, `person detail`, and `circles` routes styled around the same warm-paper / evergreen token family. That means S04 is less about inventing a design system and more about **finishing coherence, tightening proof, and truthfully documenting what is still caveated**.

The most important execution reality is that the design refresh and milestone proof are coupled. The visual language is present, but it is unevenly expressed across touched surfaces and not yet proven as one assembled M002 story. At the same time, the known UI-proof caveat from S01/S03 is still alive: some targeted `xcodebuild -only-testing` commands can report success with `Executed 0 tests`, and the scan-draft relaunch regression remains called out as unresolved. S04 therefore needs to avoid claiming a fake “all green” closeout. The strongest path is to assemble proof around the already-trustworthy surfaces: the hosted continuity script, targeted suites that actually execute, persisted match/detail diagnostics, and explicit artifact checks on shared Bento token/component usage across mobile and web.

## Recommendation

Take S04 as a **two-lane slice**:

1. **Complete the Bento refresh by consolidation, not expansion.** Reuse the existing shared Bento primitives on every M002-touched mobile/web screen that participates in the milestone proof: capture launcher/import entry, draft review, people/recall/detail, sync status, and web people/circle/detail routes. Prefer tightening hierarchy, hero treatment, pills, section density, and token consistency over introducing new ornamental components.
2. **Close the milestone with truthful assembled proof.** Build the proof around surfaces that already map to milestone risks: `scripts/verify-s01-live-continuity.sh` for live continuity, S02/S03 executed tests for import + ambiguous matching, and artifact/contract verification that the touched screens all route through shared Bento primitives/tokens. If the Xcode selector/discovery quirk remains, record it explicitly and replace fragile proof commands with class-name or broader commands that actually execute tests.

In practice, S04 should not hand-roll a new styling layer, new sync diagnostics surface, or a separate proof harness. The repo already has the right boundaries; the slice should unify and verify them.

## Active Requirements This Slice Owns or Supports

- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - **Primary owner:** M002/S04
  - Research target: ensure touched mobile and web surfaces materially share one Bento system instead of ad hoc per-screen styling.
- **R019 — Production-ready backend continuity**
  - **Supporting slice:** M002/S04
  - Research target: assembled milestone proof must preserve the real hosted continuity boundary established in S01 and avoid regressing into seed-only claims.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - **Supporting slice:** M002/S04
  - Research target: closeout proof must be truthful about selector quirks and unresolved relaunch behavior, while maximizing stable executed verification across capture/recall/sync.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - **Supporting slice:** M002/S04 per requirements/supporting summaries
  - Research target: refreshed review surfaces must preserve the import-vs-match trust separation introduced in S03, not flatten it for aesthetics.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Tokens, spacing, status tones, confidence surfaces, and section wrappers already exist and are used in live screens. |
| Shared web Bento styling | `web-companion/app/globals.css` + `components/bento-primitives.tsx` + `components/bento-shell.tsx` | The web companion already has a matching tokenized shell and card/pill/panel primitives for the same design language. |
| Live continuity milestone proof | `scripts/verify-s01-live-continuity.sh` | S01/S03 both call this the most trustworthy executed integration proof because it runs real mobile/web hosted checks and reports failures by phase. |
| Saved merge/source truth surfaces | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView.swift` and web `getPersonDetail` routes | S03 intentionally moved the trustworthy boundary out of UI-local state and into persisted/projected detail snapshots. |
| Sync attention-state rendering | `SyncStatusViewModel.swift` + `SyncStatusView.swift` | Already exposes badge, failure phase/code, retry count, and last-attempt summaries through the established diagnostics contract. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative design intent: warm editorial paper backgrounds, restrained evergreen accent, support blue, warm amber, few highlighted hero areas, minimal visual noise.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento token layer. It already matches the design doc palette closely and should remain the source of truth for touched iOS surfaces.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared mobile composition primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`). Reuse instead of building per-screen containers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher with hero + entry grid. Good baseline for import/capture entry hierarchy and “one premium hero per screen” guidance.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important S04 mobile proof surface. Already separates identity, encounter context, import trust, match trust, diagnostics, and finalize readiness into Bento sections; styling work must preserve these semantic separations.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses hero/recovery/recall/recent/detail Bento pattern and exposes the unstable recovered-draft anchor (`recoveredDraftRow`) that matters for proof.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory detail surface for merge continuity, source continuity, and encounter timeline. This is the correct screen to visually prove S03+S04 assembly.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-wrapped and should be included in milestone proof because it is the user-facing continuity diagnostics surface for R019/R020 support.
- `web-companion/app/globals.css` — canonical web token layer. It mirrors the design palette and adds shell/hero/card/list/panel/timeline classes.
- `web-companion/components/bento-shell.tsx` — shared hero/topbar frame for web routes. Reuse this for all S04-touched companion pages rather than route-local hero markup.
- `web-companion/components/bento-primitives.tsx` — reusable web sections, status cards, metric cards, list cards, pills, panels, timelines.
- `web-companion/app/(app)/people/page.tsx` — current companion overview already assembles live read-model sync context, recent people, search hits, and continuity surfaces under the Bento shell.
- `web-companion/app/(app)/people/[id]/page.tsx` — current companion detail route already emphasizes merged profile, encounter continuity, and source continuity; this is the web analog of `PersonDetailView.swift`.
- `web-companion/app/(app)/circles/page.tsx` — already proves circles can share the same shell without inventing a separate design language.

## Constraints

- **Do not regress the truthful hosted continuity boundary.** S01 explicitly proved only a narrow but real live boundary: contact continuity plus supported source-capture continuity/read surfaces. S04 proof should stay within that supported boundary instead of implying full hosted entity coverage for circles/events/encounters independently.
- **Do not replace stable fake/seed seams.** Per decisions D034 and D037, live vs fake/seed remains environment-selectable. S04 should verify assembled live behavior without collapsing deterministic local/test seams.
- **Do not flatten trust surfaces for aesthetics.** S03 explicitly separated import trust and match trust in `DraftReviewView`. R021 support depends on keeping those cards distinct.
- **Do not bypass projected detail/read-model boundaries.** Person detail and web detail routes should continue consuming projected snapshots and read-model helpers rather than reaching into store internals just to drive styling.
- **Do not claim full proof from selector commands that execute 0 tests.** S01/S03 both document this as a real Xcode/test discovery issue.
- **Do not broaden scope into unrelated visual churn.** S04 is about touched M002 surfaces only; the roadmap and context warn against cosmetic churn detached from real workflows.

## Implementation Constraints and Unknowns to Resolve During Execution

1. **Mobile Bento completeness is uneven.** Core M002 surfaces are already Bento-styled, but S04 should audit whether import entry forms (`EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`, `ScanImportView`, `QuickAddView`) inherit enough of the shared premium shell or still feel transitional.
2. **Sync route inclusion is necessary for milestone assembly.** `SyncStatusView` already has Bento structure, but S04 should explicitly include it in proof because backend continuity without visible sync attention-state would undersell R019 support.
3. **Web route parity should be checked visually and structurally.** The people overview, detail, and circles routes use shared primitives, but proof should verify that typography, shell hierarchy, card density, and pill tones remain coherent across them.
4. **The unresolved scan relaunch regression may limit “full-surface” claims.** If it remains red, S04 needs a truthful replacement proof statement rather than a hidden omission.

## Common Pitfalls

- **Mistaking existing Bento adoption for finished coherence** — Several screens already use Bento tokens, but S04 still needs to judge cross-surface consistency, not just token presence.
- **Over-styling trust and diagnostics surfaces** — The design doc emphasizes restraint. Import confidence, match ambiguity, and failure summaries should remain legible and calm, not flashy warning dashboards.
- **Creating new parallel web/mobile primitives** — Both platforms already have shared Bento layers. New one-off card styles or ad hoc colors will weaken the milestone’s claim of a coherent visual system.
- **Using `-only-testing` selector shapes that report 0 executed tests** — This can create false-green proof. Use commands already known to execute real tests, or explicitly verify execution counts.
- **Proving UI quality only with screenshots/prose** — R024 needs visible product change, but S04 also needs executable/artifact proof. Pair visual checks with contract/test/artifact verification.
- **Forgetting that local-first remains mandatory** — Hero copy, sync state copy, and milestone proof should continue reinforcing that account/backend are additive, not prerequisites.

## Open Risks

- The remaining relaunch regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` may still block a truly clean R020 closeout unless fixed or explicitly replaced by stronger proof.
- The Bento system exists on both platforms but may still diverge subtly in hierarchy and tone if route-local styles/components were added independently.
- Final milestone proof could overclaim on hosted scope if it treats circles/events/encounter views as independently live-backed rather than as read-model projections over the already-supported continuity seam.
- If S04 changes layout identifiers or view hierarchy carelessly, it could destabilize the UI-test surfaces S02/S03 already rely on.

## Skill Discovery

Installed skills directly relevant to this slice:

- **SwiftUI** → installed skill: `swiftui` at `/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md`
  - Relevant because mobile S04 is primarily SwiftUI surface consolidation and refinement.
- **Vercel / React / Next.js best practices** → installed skill: `vercel-react-best-practices` at `/Users/solvely/.agents/skills/vercel-react-best-practices/SKILL.md`
  - Relevant because the companion uses Next.js/React routes and should preserve good shared-shell/component patterns.
- **frontend-design** → installed skill: `frontend-design` at `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`
  - Relevant because S04 is explicitly a premium UI refresh slice.

Promising non-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright / browser verification | `microsoft/playwright-cli@playwright-cli` | available — install with `npx skills add microsoft/playwright-cli@playwright-cli` |

## Suggested S04 Research-Based Execution Focus

### 1. Treat these as the primary mobile proof surfaces
- `CaptureHomeView.swift`
- `DraftReviewView.swift`
- `PeopleHomeView.swift`
- `PersonDetailView.swift`
- `SyncStatusView.swift`

These five screens collectively cover launcher/import entry, review trust, saved-memory truth, recovery/recall, and sync continuity attention state.

### 2. Treat these as the primary web proof surfaces
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`

These already sit on the shared Bento shell and the live/read-model seams that matter for assembled proof.

### 3. Prefer artifact checks that prove shared design-system usage
High-value artifact checks for S04:
- all touched iOS views import/use `BentoTheme` and shared Bento primitives rather than local styling forks
- all touched web routes compose `BentoShell` and `bento-primitives` rather than route-local shells/cards
- palette values remain aligned with `DESIGN_DIRECTION.md` on both platforms

### 4. Build milestone proof around truthful commands
Best currently-known trustworthy proof stack:
- `bash scripts/verify-s01-live-continuity.sh`
- S02 executed import tests:
  - `AllMyCirclesTests/ImportNormalizationTests`
  - `AllMyCirclesTests/CaptureFlowAdditionalSourcesTests`
  - `AllMyCirclesTests/ImportedSourcePersistenceTests`
  - `AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
- S03 executed matching/detail tests:
  - `AllMyCirclesTests/Matching/ContactDraftMatchingTests`
  - `AllMyCirclesTests/People/PeopleOrganizationViewModelTests`
- web companion route tests already tied to the live/read-model seam where applicable

If S04 adds browser/human verification, it should be explicitly additive, not a replacement for the above.

## Sources

- Design direction and palette guidance came from `DESIGN_DIRECTION.md`.
- Existing shared iOS Bento token/component patterns came from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift`.
- Existing touched mobile M002 surfaces were reviewed in `CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, and `SyncStatusView.swift`.
- Existing touched web M002 surfaces were reviewed in `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, and `web-companion/app/globals.css`.
- Skill availability was checked against installed skills in system context and with:
  - `npx skills find "SwiftUI"`
  - `npx skills find "Next.js"`
  - `npx skills find "Playwright"`
