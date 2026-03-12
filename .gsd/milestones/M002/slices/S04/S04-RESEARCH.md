# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone close. The slice is not just a visual polish pass: it must prove that the newly assembled M002 experience feels coherent across iOS and web **without weakening the already-earned truth surfaces** from S01-S03. The most important implementation constraint is that S04 should style and compose around existing persisted/runtime state rather than inventing new presentation-only summaries. That pattern is already present in the codebase: mobile views now consume `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface`, while web routes in `web-companion/app/(app)/...` use shared Bento shell/primitives over the existing people/sync/read-model seams.

The highest risk to slice closeout is not token creation; it is **verification truthfulness**. The codebase already contains substantial Bento work on both platforms, but the known proof caveats remain: targeted Xcode `-only-testing` can still return false-green `Executed 0 tests`, and S04 task history shows a still-red ambiguous-match path after the Bento recomposition. The slice should therefore treat `scripts/verify-s01-live-continuity.sh` as the authoritative integrated regression signal for live continuity, then pair it with explicitly truthful mobile test commands that are known to actually execute the intended tests. For milestone proof, the refresh must be framed as “same persisted trust surfaces, upgraded hierarchy/material/composition,” not as a separate art-directed layer.

## Recommendation

Take a **preserve-and-prove** approach:

1. **Preserve** the current store/view-model/read-model authority boundaries from S01-S03.
   - On iOS, keep `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, and `SyncStatusView` as projections of `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, and `SyncStatusViewModel` state.
   - On web, keep `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `getCircles`, `getPersonDetail`, and `searchPeople` as the only route data seams.
2. **Unify** the Bento system only through shared tokens/primitives already established in code.
   - Mobile: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift`
   - Web: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`
3. **Prove** milestone behavior with truthful verification surfaces, especially around the fragile ambiguous-match and relaunch/recovery paths.
   - Use the hosted continuity script for R019 support.
   - Use executing mobile tests/UITests for the touched flows, but explicitly avoid relying on selector shapes known to produce 0-run success.
   - For R024, verify not just that tokens exist, but that the touched screens/routes visibly consume the shared Bento foundation and still expose the same diagnostics/identifiers.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface design tokens | `BentoTheme.swift` + `web-companion/app/globals.css` | They already mirror the palette from `DESIGN_DIRECTION.md`; duplicating local colors will drift iOS and web apart. |
| Reusable premium container styling | `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoShell`, `bento-primitives.tsx` | These encode the “one hero + calmer support surfaces” pattern already chosen for S04. |
| Live continuity regression proof | `scripts/verify-s01-live-continuity.sh` | It is the most trustworthy milestone-level signal because it executes real mobile/web continuity checks with phase-level reporting. |
| Saved-detail and merge/source truth | `PeopleOrganizationViewModel.PersonDetailSnapshot` and web `getPersonDetail` | These are already the authoritative projections for merged history and source continuity. Re-deriving UI-only summaries would weaken trust. |
| Sync attention rendering | `SyncStatusViewModel` and web `getSyncPanel` | They already expose pending counts, failure codes, retry context, and last-attempt/read recency data. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — Mobile token source already matches `DESIGN_DIRECTION.md` light/dark palette almost exactly; reuse for every touched iOS screen.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — Shared SwiftUI primitives for hero cards, sections, badges, and field surfaces. Use these instead of one-off rounded rectangles/backgrounds.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — Canonical example of S04’s key constraint: Bento composition wrapped around persisted truth surfaces for identity, encounter, import trust, match trust, diagnostics, and finalize state.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Preserves `recoveredDraftRow`, recall controls, recent/results grouping, and detail navigation while moving to Bento composition.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — Uses `PersonDetailSnapshot` as authoritative source for encounter/source/merge continuity; this is the correct surface for milestone proof.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Shows the right S04 pattern for failure visibility: visual refresh without hiding phase/code/summary/retry behavior.
- `web-companion/app/(app)/people/page.tsx` — Good web reference: route still reads through existing session/data seams while using Bento shell/metrics/panels.
- `web-companion/app/(app)/circles/page.tsx` — Confirms the circles route already participates in the Bento shell and sync-support framing.
- `web-companion/app/(app)/people/[id]/page.tsx` — Person detail route already carries merged profile, timeline, and source continuity in Bento composition.
- `web-companion/components/bento-shell.tsx` — Shared app frame and hero shell for top-level companion consistency.
- `web-companion/components/bento-primitives.tsx` — Shared status/metric/list/panel/timeline building blocks for web surfaces.
- `AllMyCircles/App/UITestSeeder.swift` — Critical for S04 proof because the ambiguous-match scenario is seeded here; current task history suggests the seeded launch path, not the visual system itself, is the likely source of the remaining red UI issue.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — Existing real UI proof for email signature, LinkedIn validation, phone contacts, and ambiguous-match review. These identifiers must remain stable.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — Best unit-level proof for ambiguous match decision persistence/projection in the refreshed capture flow.

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove that the touched mobile and web surfaces materially follow the Bento direction from `DESIGN_DIRECTION.md`.
  - Proof needs both code-level token/primitives reuse and visible hierarchy consistency across screens/routes.

### Supporting
- **R019 — Production-ready backend continuity**
  - S04 does not own the live adapter, but milestone closeout must show the refreshed product still works on the real hosted continuity seam.
  - Main dependency: `scripts/verify-s01-live-continuity.sh` and the existing mobile/web live data seams.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must not regress the proof surfaces and should help retire caveats truthfully where possible.
  - The biggest constraint is selector/discovery fragility in Xcode targeted runs.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04’s refresh must preserve the separate import-trust and match-trust cards, ambiguous review messaging, and action-aware finalize behavior.

## Constraints

- The product remains **local-first**; S04 cannot accidentally make premium visual flows depend on live backend availability.
- S04 must style **real product surfaces**, not mock/demo-only screens.
- `DESIGN_DIRECTION.md` explicitly forbids neon-green/generic AI aesthetics and favors restrained neutrals, one deep evergreen accent, and one warm support color.
- On iOS, the codebase already chose **SF/system typography and semantic restraint** over decorative type; this aligns with the design direction and should not be replaced with custom-font experimentation.
- The current mobile Bento token set is already anchored to the design-direction palette; introducing alternate per-screen palettes would create drift.
- Web routes must continue reading through `protectAppRoute` + `lib/data/people` seams; S04 should not bypass those seams just to simplify styling.
- Stable identifiers in `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, and UITests must remain intact.
- The ambiguous-match scenario is seeded through `UITestSeeder.seedAmbiguousMatchReview`; if milestone proof is red there, fix the seeded launch/navigation path before changing core matching behavior.

## Common Pitfalls

- **Restyling by re-deriving state in the view** — Avoid creating UI-only summary logic for merge/source/sync state. Continue projecting persisted state from store/view-model/read-model boundaries.
- **Breaking UI proof while improving hierarchy** — Many touched screens moved from `List` to `ScrollView`/card composition. Preserve all existing accessibility identifiers and explicit text surfaces used by UITests.
- **Over-highlighting everything** — `DESIGN_DIRECTION.md` is clear: one hero/status moment per screen, not many competing highlight cards or saturated pills.
- **Treating web as a marketing layer** — The web companion is still a product/read-model surface. Keep continuity diagnostics and saved-detail truth visible, not just attractive.
- **Relying on false-green Xcode selectors** — Some `-only-testing` forms still report `Executed 0 tests`. Prefer proof commands already known to execute real tests and say so explicitly in milestone artifacts.
- **Misdiagnosing the ambiguous-match failure as a design-system issue** — T03 evidence points toward seeded launch/root-tab/runtime-path issues, not the Bento layout itself.

## Open Risks

- The remaining S04 blocker may be a **seeded UI entry-path** problem, where the ambiguous-match test scenario no longer lands on the expected review surface after app launch.
- R020 is still exposed because targeted selector/discovery quirks can create misleading green output even after real regressions remain.
- The mobile/web Bento systems are aligned in palette and primitives, but there is still a risk of **interaction-level inconsistency** if one side adds extra statuses/cards or divergent hierarchy language.
- Web route proof appears stronger for static seeded snapshots than for visual verification in a browser; S04 may need explicit local browser verification if the user later asks for visual confirmation.
- The relaunch/recovery path from S01 remains a milestone-level caveat adjacent to S04 proof; a premium refresh does not itself retire that risk.

## Key Technologies, Frameworks, and Services

- **SwiftUI** — primary iOS UI framework for the refreshed mobile surfaces.
- **Next.js App Router / React server components style routes** — web companion route structure under `web-companion/app/(app)/...`.
- **CSS custom properties / design-token layer** — web Bento token system in `globals.css`.
- **Hosted live continuity adapter seam** — `LiveSyncBackendClient` on mobile and `live-people.ts` on web, already established in S01.

## Skills Discovered

### Installed / already available in this environment

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI / iOS UI | `swiftui` | installed |
| Frontend visual system work | `frontend-design` | installed |
| React / Next.js performance and patterns | `vercel-react-best-practices` | installed |
| Tailwind / design systems (potentially relevant for future web work, not core to current CSS-based companion) | `tailwind-design-system` | installed |

### Promising external skills found (not installed)

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Tailwind CSS | `josiahsiegel/claude-plugin-marketplace@tailwindcss-advanced-layouts` | available — install with `npx skills add josiahsiegel/claude-plugin-marketplace@tailwindcss-advanced-layouts` |
| Tailwind CSS | `giuseppe-trisciuoglio/developer-kit@tailwind-css-patterns` | available — install with `npx skills add giuseppe-trisciuoglio/developer-kit@tailwind-css-patterns` |

Note: no external skill discovery was needed for shadcn/ui in this slice because the current web companion uses custom CSS primitives rather than shadcn. Available shadcn-related skill results were low-signal/low-install compared with the direct SwiftUI and Next.js results above.

## Verification Implications for S04

- **Most trustworthy integrated proof:** `bash scripts/verify-s01-live-continuity.sh`
- **Most relevant mobile regression surfaces:**
  - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
  - `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
- **Most relevant web regression surfaces:**
  - `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - `web-companion/src/__tests__/people-live-continuity.test.js`
- **Most likely debugging entry for remaining red proof:**
  1. inspect `UITestSeeder.seedAmbiguousMatchReview`
  2. confirm launch/root-tab navigation lands on the expected draft review surface
  3. only then adjust UITest expectations or navigation logic

## Sources

- Bento palette, restraint rules, and cross-platform design constraints (source: `DESIGN_DIRECTION.md`)
- Mobile Bento token/primitives foundation (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Refreshed mobile truth-surface composition (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web Bento shell and routes on existing continuity seams (source: `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`)
- Existing proof surfaces and current S04 blocker details (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`, `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md`, `AllMyCircles/App/UITestSeeder.swift`)
