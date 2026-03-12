# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019** and **R020**, with secondary support for the already-validated **R021** trust/review surfaces. The slice is not greenfield design work: most of the Bento system already exists in both SwiftUI and the web companion. Research shows the core S04 job is to **assemble, preserve, and truthfully prove** that shared Bento hierarchy across the touched mobile and web surfaces without regressing the diagnostics and accessibility hooks established in S01-S03.

The most important implementation constraint is that S04 must not confuse visual completion with proof completion. The authoritative proof surfaces remain the same ones identified by S01-S03: `scripts/verify-s01-live-continuity.sh`, the mobile import/review/detail tests, and the web continuity tests. The known R020 caveats still matter: the relaunch regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains open, and some targeted `xcodebuild -only-testing` selectors can still return false-green `Executed 0 tests`. S04 research therefore points to a finishing strategy of **preserve IDs, preserve semantics, style via shared primitives, and document caveats explicitly**.

Current code strongly suggests the slice should lean on the existing Bento foundation instead of inventing a bigger design system. SwiftUI already has `BentoTheme`, `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`. The web companion already has `globals.css`, `BentoAppFrame`, `BentoShell`, and primitive card/pill/timeline components. The touched product surfaces named in the S04 plan are already using those primitives. That means the remaining risk is less “how do we design Bento?” and more “how do we keep the refreshed assembly coherent, premium, and verifiable across mobile + web while preserving live continuity and review truth surfaces?”

## Recommendation

Take the **assembly-and-proof** approach, not a new-system approach:

1. Treat **R024** as a cross-surface composition problem built on the existing Bento primitives already in repo.
2. Keep styling changes constrained to the touched M002 surfaces listed in `S04-PLAN.md`.
3. Preserve the existing authoritative truth surfaces from S01-S03:
   - `DraftReviewView` import trust vs match trust separation
   - `PeopleOrganizationViewModel.PersonDetailSnapshot` source and merge projections
   - sync failure summaries / retry metadata
   - structured web continuity errors in `web-companion/lib/data/live-people.ts`
4. Preserve stable accessibility/test hooks while refreshing layout and emphasis.
5. Close the slice with truthful assembled proof language that clearly separates:
   - what S04 proves for **R024**
   - what it supports for **R019** and **R021**
   - what still remains open under **R020**

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento theme tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | These already encode the warm paper / evergreen / restrained support palette from `DESIGN_DIRECTION.md`. |
| SwiftUI premium card/section primitives | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Reusing them avoids ad hoc per-screen colors and preserves a single hierarchy. |
| Web shell and hero structure | `web-companion/components/bento-shell.tsx` | Already provides shared app frame, top bar, hero shell, and page framing across routes. |
| Web presentational primitives | `web-companion/components/bento-primitives.tsx` | Keeps list/status/metric/timeline UI consistent and easier to verify semantically. |
| Truthful milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal real continuity proof across mobile/backend/web; S01-S03 identify this as authoritative. |
| Review trust surfaces | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Already separates import trust and match trust and contains the stable identifiers the proof surface depends on. |
| Saved detail truth surfaces | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView.swift` | Prevents re-deriving merge/source state in the view and preserves the S03 authority boundary. |

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: `M002/S04`
  - Research focus: confirm what surfaces are touched, what tokens/primitives already exist, and what could break premium consistency or turn the work into cosmetic churn.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 support role: assembled proof must continue to exercise the real hosted mobile/backend/web continuity seam rather than seed-only visual demos.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 support role: preserve the real proof surfaces and state the unresolved caveat honestly instead of hiding it behind styling work.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve and present those trust surfaces cleanly across refreshed flows.

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — canonical Bento visual direction: warm editorial light theme, graphite dark theme, restrained evergreen accent, one hero area per screen, premium not flashy.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token layer already mirrors the design direction with semantic palette, spacing, radius, field confidence, and status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable SwiftUI card/section/field primitives; the correct base for S04 screen composition.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — authoritative review surface; already structured into header, validation, identity, encounter, source trust, match trust, diagnostics, and finalize sections.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — refreshed people home is already Bento-composed and contains the recovery row (`recoveredDraftRow`) that still matters for the unresolved relaunch caveat.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — premium detail composition around merge continuity, encounter history, and source captures; should continue to read projected snapshot data rather than store internals.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync status is already expressed as Bento hero/details/failure/retry sections; key for preserving R010/R019 visibility.
- `web-companion/app/layout.tsx` — root App Router layout correctly imports `./globals.css` and wraps pages with `BentoAppFrame`; matches Next.js App Router best practice.
- `web-companion/app/globals.css` — web token layer already mirrors the warm Bento system with root CSS variables, dark mode, shell, card, timeline, and list primitives.
- `web-companion/components/bento-shell.tsx` — reusable app frame + per-page hero shell; right seam for keeping the companion consistent.
- `web-companion/components/bento-primitives.tsx` — small semantic React primitives for status/list/metric/timeline surfaces; should stay lightweight.
- `web-companion/app/(app)/people/page.tsx` — web people overview already composes live sync panel, recent people, and search results through the Bento shell while staying on `getRecentPeople` / `getSyncPanel` / `searchPeople`.
- `web-companion/app/(app)/people/[id]/page.tsx` — web detail already preserves the established `getPersonDetail` seam and projects timeline/source continuity through semantic cards.
- `web-companion/app/(app)/circles/page.tsx` — circles page already uses the same shell and data seam; good example of route-level consistency.
- `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md` — authoritative source for the still-open relaunch regression and selector quirk.
- `.gsd/milestones/M002/slices/S02/S02-SUMMARY.md` — establishes import entrypoints and `AdditionalIngestionSourcesUITests` as a real proof surface.
- `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md` — establishes persisted match state and projected person-detail snapshots as the authority boundary for review/detail truth.

## Constraints

- **Do not replace the proof boundary with visual proof.** `scripts/verify-s01-live-continuity.sh` remains the most trustworthy executed integration proof.
- **Do not treat false-green `-only-testing` output as enough.** S01 and S03 both record that some selectors can pass with `Executed 0 tests`.
- **Do not collapse import trust and match trust.** `DraftReviewView` must continue to keep them in separate review cards/surfaces.
- **Do not bypass read-model seams on web.** Route pages must continue using `web-companion/lib/data/people.ts` and `live-people.ts`.
- **Do not re-derive merge/source data in views.** Use persisted/projection boundaries from `CaptureFlowViewModel` and `PeopleOrganizationViewModel.PersonDetailSnapshot`.
- **Do not sacrifice accessibility IDs.** SwiftUI docs confirm `accessibilityIdentifier(_:)` is the correct stable hook for testing; S04 must preserve these anchors.
- **Keep global CSS imported from root layout only.** Next.js App Router docs confirm `globals.css` belongs in the root layout.
- **Keep semantic HTML structure on web.** React component composition guidance supports reusable `section`/`article`/header/list structure; this also helps contract tests and accessibility.

## Common Pitfalls

- **Mistaking “already themed” for “done”** — The repo already has Bento primitives; the real risk is inconsistent emphasis and hierarchy across screens. Keep one hero/status moment per screen and calmer secondary sections.
- **Over-styling status pills/cards** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and toy-like cards. Use color as emphasis, not wallpaper.
- **Breaking test hooks while cleaning up layout** — Many SwiftUI views already expose IDs like `draftReviewTitle`, `recoveredDraftRow`, `syncFailureCodeLabel`, etc. Preserve them during refactors.
- **Re-deriving saved detail truth in UI** — S03 moved authority into store + projected snapshot. Don’t duplicate merge/source logic in `PersonDetailView` or web detail routes.
- **Adding page-local web styles** — The web companion already has a root token system in `globals.css`; local inline style drift would weaken R024 consistency.
- **Overstating R020 progress** — The relaunch regression and selector quirk remain known caveats unless directly retired by real execution.

## Open Risks

- The mobile relaunch recovery path remains the biggest milestone-close proof risk because `testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still explicitly unresolved in S01.
- Because many touched surfaces are already Bento-styled, S04 work can accidentally become mostly documentation/prose unless final proof explicitly ties styling to real product surfaces and executed commands.
- Web companion pages currently rely on a custom warm shell and CSS variables; if later edits bypass `BentoShell`/`BentoAppFrame`, product consistency will drift quickly.
- The iOS theme is custom-color based, while `DESIGN_DIRECTION.md` recommends semantic Apple colors/materials where feasible. Future refinement may be needed if accessibility/contrast issues appear in real device testing.
- Any cleanup of `PeopleHomeView` recovery UI risks obscuring the very relaunch-state anchor needed to eventually retire the S01 caveat.

## Skill Discovery

Directly relevant installed skills already available in system context:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend/UI design | `frontend-design` | installed |
| Component systems | `building-components` | installed |
| React / Next.js performance | `vercel-react-best-practices` | installed |

Promising external skills found via `npx skills find` (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Design systems | `refoundai/lenny-skills@design-systems` | available — install with `npx skills add refoundai/lenny-skills@design-systems` |

## Library / Framework Notes

### SwiftUI
- Best doc match: `/websites/developer_apple_swiftui`
- Relevant guidance confirmed:
  - `accessibilityIdentifier(_:)` is the correct stable testing hook for preserved UI identifiers.
  - SwiftUI composition supports custom reusable wrappers like the existing Bento card/section primitives.
  - Text field and text styling APIs reinforce keeping a shared field surface rather than local one-off variants.

### Next.js App Router
- Best doc match: `/vercel/next.js`
- Relevant guidance confirmed:
  - Global CSS should be imported from the root App Router layout.
  - Shared app framing through root layout is the right place for shell UI like `BentoAppFrame`.
  - Sticky/shared navigation patterns belong in the root layout, which matches the existing top-bar frame.

### React
- Best doc match: `/websites/react_dev`
- Relevant guidance confirmed:
  - Semantic reusable section/article wrappers are preferred for composition.
  - Preserve accessible labels and semantic structures when extracting shared components.
  - The current `BentoShell` / `BentoListCard` / `BentoStatusCard` approach is aligned with component composition best practice.

## Slice-Specific Research Findings

### What S04 appears to need most
- Final artifact-quality research should emphasize that the core work is **consistency + truthful proof**, not fresh feature design.
- The strongest finish is to tie the visual system explicitly to:
  - `CaptureHomeView`
  - `DraftReviewView`
  - `PeopleHomeView`
  - `PersonDetailView`
  - `CirclesHomeView`
  - `SyncStatusView`
  - web layout + people + people detail + circles routes
- The slice should explicitly document that these surfaces already consume shared Bento primitives, which materially lowers implementation risk but raises the importance of keeping verification honest.

### What is fragile
- `recoveredDraftRow` in `PeopleHomeView` is critical because it intersects both UI refresh work and the still-open relaunch recovery caveat.
- `DraftReviewView` is long and dense; styling churn here could easily break source/match/finalize identifiers or action-aware CTA language.
- Web routes currently hardcode demo session values in page files while still using protected data seams. This is acceptable for the current contract, but future changes should avoid mixing presentational cleanup with runtime seam changes.

### Best proof posture for S04
- Continue to use:
  - `bash scripts/verify-s01-live-continuity.sh`
  - targeted mobile tests around import/review/detail
  - targeted web contract + continuity tests
  - web lint
- Add only lightweight semantic assertions where needed.
- Do not add screenshot baselines or fake Bento preview harnesses.

## Sources

- Bento direction, palette, hierarchy, and anti-patterns from `DESIGN_DIRECTION.md`.
- Existing S04 execution boundary and touched files from `.gsd/milestones/M002/slices/S04/S04-PLAN.md` and task plans.
- Live continuity caveat and authoritative proof notes from `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`.
- Imported-source proof surfaces and persisted provenance/diagnostics from `.gsd/milestones/M002/slices/S02/S02-SUMMARY.md`.
- Persisted match-state and person-detail projection authority from `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md`.
- Existing SwiftUI Bento tokens/primitives from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift`.
- Existing mobile touched surfaces from `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, and related S04 target files.
- Existing web touched surfaces from `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, and the app route files.
- Next.js App Router global CSS/root layout guidance from Context7 docs for `/vercel/next.js`.
- React semantic composition guidance from Context7 docs for `/websites/react_dev`.
- SwiftUI `accessibilityIdentifier` and view composition guidance from Context7 docs for `/websites/developer_apple_swiftui`.
