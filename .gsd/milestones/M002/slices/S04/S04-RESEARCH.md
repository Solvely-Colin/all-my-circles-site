# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019**, **R020**, and **R021**. The repo already contains the core Bento implementation on both platforms: SwiftUI has shared `BentoTheme`, `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface` primitives, while the web companion has a shared app frame, Bento shell, primitives, and global CSS tokens. The key research finding is that S04 should **not** create a new visual system. It should reuse and tighten the existing one across the exact M002-touched flows so the milestone feels coherent instead of screen-by-screen restyled.

The bigger risk is proof integrity, not styling. S01 and S03 both established that some targeted `xcodebuild -only-testing` paths can still produce misleading `Executed 0 tests` output, and S01’s relaunch recovery regression remains a truthful open issue. So S04 research should bias toward proof surfaces known to execute for real: `scripts/verify-s01-live-continuity.sh`, the imported-source/match/detail mobile suites that actually run, and the existing web continuity contract/integration suites. Milestone-close language must continue separating what is truly proven for R019/R024/R021 support from what remains open under R020.

## Recommendation

Use a **tighten-and-assemble** approach:

1. Reuse the existing Bento primitives as the canonical design system on both mobile and web.
2. Focus only on the milestone-touched surfaces:
   - mobile: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`
   - web: root shell/layout, `/people`, `/people/[id]`, `/circles`
3. Preserve all persisted trust and proof surfaces already built in S02/S03:
   - import provenance
   - import diagnostics
   - match candidates / match decision / ambiguous-review messaging
   - merge outcome summary
   - source continuity
   - sync failure summaries and retry state
4. Treat milestone proof as assembled but caveated:
   - hosted continuity script = highest-trust real integration proof
   - executing mobile import/match/detail suites = best mobile truth surface currently available
   - executing web continuity suites = best companion proof surface
   - unresolved relaunch/selector caveat under R020 must remain explicit unless direct execution proves it retired

## Active requirements this slice owns or supports

### Owned by S04
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary responsibility of this slice.
  - Research target: ensure the refresh is visibly present across all touched mobile and web flows, is componentized, and remains attached to real product state rather than mockups.

### Supported by S04
- **R019 — Production-ready backend continuity**
  - S04 supports this by re-running and preserving hosted continuity proof after the assembled refresh.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports milestone-close proof hardening, but research confirms this requirement still has real risk because the relaunch regression and selector quirk remain live caveats.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03; S04 must preserve these trust surfaces visually and semantically during the refresh.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Mobile Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already defines the palette, spacing, radii, confidence tones, and status tones for the refreshed mobile surfaces. |
| Mobile premium card and section hierarchy | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Already encodes the “one stronger hero, calmer secondary cards” pattern the design direction calls for. |
| Mobile review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust from match trust; S04 should style and preserve this, not redesign the workflow contract. |
| Mobile saved-detail truth surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView.swift` | Already projects merge outcome and source continuity correctly; avoids view-local recomputation. |
| Web Bento shell and primitives | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Already provide the shared shell, pills, panels, cards, list, and timeline language for the companion routes. |
| Web global design tokens | `web-companion/app/globals.css` | Already centralizes palette, spacing, radii, shadows, and shell layout for light/dark modes. |
| Hosted continuity regression proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal truthful integration proof because it runs mobile contract + web continuity phases separately. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative mobile Bento token source; extend here only if a genuinely reusable new tone or spacing token is needed.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI card/section/field wrappers; use these rather than local `RoundedRectangle` one-offs.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already follows the Bento launcher pattern with one hero section and calmer entry surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — strongest mobile M002 truth surface; preserves separate cards for validation, identity, encounter context, import trust, match trust, diagnostics, and finalize state.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already composes recovery, recall, recent people, and empty/result states using the shared Bento hierarchy.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already expresses merge continuity, source continuity, encounter history, and memberships in Bento sections.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already maps sync state, failure state, and retry actions onto Bento tone semantics.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — authoritative executing mobile UI proof for import entry, review trust, ambiguous match decision, and finalize gating.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — authoritative saved-detail projection proof for encounter timeline, source labels, and merge outcome summary.
- `web-companion/app/layout.tsx` — correct place for a consistent app-wide shell under the App Router.
- `web-companion/components/bento-shell.tsx` — shared web route frame and hero shell; preserve this as the top-level pattern for touched routes.
- `web-companion/components/bento-primitives.tsx` — shared web primitives; prefer extension here over route-specific component drift.
- `web-companion/app/globals.css` — central token layer for the web companion; keep route styling aligned to this file.
- `web-companion/app/(app)/people/page.tsx` — people overview already aligned to the shared shell and sync/read-model seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail already reads merged identity/timeline/source continuity from `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — circles route already shares the same Bento shell and sync panel language.
- `scripts/verify-s01-live-continuity.sh` — authoritative assembled continuity script; keep using it for milestone-close proof.

## Constraints

- **Local-first remains non-negotiable.** The visual refresh cannot imply that account or backend presence is required before the product is useful.
- **Hosted continuity proof remains intentionally narrow.** S01 truthfully proved the contact/source-capture continuity seam plus matching web reads; S04 should not overstate broader entity coverage.
- **R020 remains partially open unless direct execution proves otherwise.** The relaunch recovery regression and selector/discovery quirk are still real risks.
- **Accessibility identifiers and semantic content must remain stable.** The executing UI suites depend on IDs like `draftSourceProvenanceValue`, `draftMatchKeepSeparateAction`, `draftFinalizeButton`, `recoveredDraftRow`, `personDetailSourceCaptureRow_*`, and sync identifiers.
- **Design refresh must stay componentized.** The milestone context and design direction both reject screenshot-only polish or ad hoc decorative churn.
- **Web routes must continue using the existing data seam.** `protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getCircles`, `getSyncPanel`, and `live-people.ts` remain the truthful server-side boundary.

## Common Pitfalls

- **Treating green `xcodebuild` output as proof without checking execution** — some targeted selector paths can still report success with `Executed 0 tests`; use the hosted continuity script and known-executing suites as the real proof anchor.
- **Creating new one-off Bento variants per screen** — reuse `BentoTheme` / `BentoCard` on mobile and `bento-shell` / `bento-primitives` on web to avoid drift.
- **Collapsing trust surfaces into one “pretty” card** — S03 intentionally separated import trust from match trust; that distinction is product-critical and test-critical.
- **Making warning and danger tones purely decorative** — these colors carry actual sync and review meaning and must stay legible and semantically consistent.
- **Breaking accessibility hooks during restyling** — even small wrapper changes can invalidate executing mobile UI proof surfaces.
- **Route-specific web CSS drift** — avoid adding bespoke per-route styling outside the shared global Bento token and primitive system.

## Open Risks

- The historical relaunch recovery path from S01 may still block any claim that capture/recall/sync UI proof is fully retired under R020.
- The targeted ambiguous-review mobile UI command may still have discovery/selector fragility, so milestone-close language must not imply full mobile-proof closure unless direct execution is confirmed.
- Additional wrapper views or refactors in SwiftUI could accidentally break stable accessibility identifiers used by `AdditionalIngestionSourcesUITests`.
- The web companion already looks close to the intended Bento state, so the main risk there is overworking it and creating divergence from the shared shell rather than improving coherence.
- Because R019 proof is based on a supported seam rather than the entire relationship-memory model, milestone-close artifacts must keep that boundary explicit.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend/web UI | `frontend-design` | installed |
| Playwright/tooling | `playwright-dev` | installed |
| React / Next.js performance | `vercel-react-best-practices` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Requirement ownership/support and truthful milestone boundaries (source: preloaded `.gsd/REQUIREMENTS.md`, `.gsd/milestones/M002/M002-ROADMAP.md`, `.gsd/milestones/M002/M002-CONTEXT.md`)
- S01/S02/S03 forward intelligence and known proof caveats (source: preloaded slice summaries)
- S04 execution boundary and touched-file map (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- Mobile Bento token and primitive system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Touched mobile product surfaces (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Executing mobile proof surfaces (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`)
- Web Bento shell, primitives, global CSS, and touched routes (source: `web-companion/app/layout.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Hosted continuity proof script (source: `scripts/verify-s01-live-continuity.sh`)
- Skill discovery results (source: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Playwright"`)
