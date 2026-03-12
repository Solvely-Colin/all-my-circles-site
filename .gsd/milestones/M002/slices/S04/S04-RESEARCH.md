# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the final assembly work for **R024** and supports milestone-close proof for **R019**, **R020**, and **R021**. The codebase is already partway through a Bento refresh: mobile has a shared `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` system, and the touched M002 flows already use those primitives across capture, people, detail, and sync. The web companion also already has a Bento shell, primitives, shared CSS tokens, and refreshed people/circles/detail routes. This means S04 should **not** invent a new design system or re-theme the whole app. It should instead tighten the existing mobile/web Bento system into one coherent milestone surface, close obvious visual/structural inconsistencies, and produce truthful assembled proof across the real seams that now exist.

The highest risk is not raw UI implementation difficulty; it is **truthfulness of milestone proof**. S01 explicitly left an unresolved relaunch UI regression and a still-fragile `xcodebuild -only-testing` selector/discovery path that can report green with `Executed 0 tests`. S03 confirmed that fragility still exists. So S04 research should steer execution toward proof surfaces that are known to execute for real: `scripts/verify-s01-live-continuity.sh`, the newer S02/S03 targeted test bundles that actually run, and broader/full-scheme UI commands only when their execution count is confirmed. For design work, the main constraint is to keep Bento attached to real persisted truth surfaces — review state, match state, sync attention, source continuity, and person detail projections — rather than screenshot polish.

## Recommendation

Take a **tightening-and-proof** approach:

1. **Treat the current Bento primitives as the canonical system** on both mobile and web.
2. **Focus S04 implementation on the exact touched milestone surfaces**:
   - mobile capture launcher/review/import flows
   - mobile people recall/recovery/detail flows
   - mobile sync status flow
   - web people overview, person detail, and circles pages
3. **Use existing persisted/view-model truth surfaces as the styling boundary**, especially:
   - `ContactDraft` projected through `DraftReviewView`
   - `PeopleOrganizationViewModel.PersonDetailSnapshot`
   - `SyncStatusViewModel`
   - web `getRecentPeople`, `getPersonDetail`, `getCircles`, `getSyncPanel`, and live continuity adapters
4. **Do not claim milestone-close proof from selector-targeted commands unless execution is verified.** Prefer proof scripts and known-running suites, and explicitly separate “green compile/selector surface” from “executed proof”.
5. **Use S04 to make the cross-surface Bento language more coherent**, not broader: consistent hero structure, status tones, card hierarchy, pill semantics, spacing rhythm, and premium restraint across mobile + web.

## Active requirements this slice owns/supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research target: ensure the refresh is visibly present on all milestone-touched surfaces, is componentized, and stays attached to real product flows instead of mockups.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports this by proving the refreshed assembled flows still ride the real hosted continuity path rather than seeded-only stand-ins.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports this by assembling milestone-close proof, but must account for the still-fragile targeted `xcodebuild -only-testing` behavior and remaining relaunch regression.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 needs to preserve and present those trust surfaces clearly through the Bento refresh.

## What already exists and should be reused

### Mobile Bento system
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
  - Central color, spacing, radius, confidence, and status-tone tokens.
  - Palette closely matches `DESIGN_DIRECTION.md` recommendations.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
  - Shared card, section, confidence badge, and field-surface primitives.
  - Already encodes the “one stronger hero + quieter secondary surfaces” direction.

### Mobile touched surfaces already on Bento primitives
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
  - Bento hero + launcher grid for M002 import/capture entrypoints.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
  - Core M002 review surface with separate import trust, match trust, diagnostics, and finalize readiness sections.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
  - Recovery, recall, recent people, and empty/results states already in Bento structure.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
  - Merged-history/source continuity/detail projection already rendered with Bento cards/sections.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
  - Sync attention and retry path already refreshed with Bento hierarchy.

### Web Bento system
- `web-companion/components/bento-shell.tsx`
  - Shared app frame + hero shell for route-level consistency.
- `web-companion/components/bento-primitives.tsx`
  - Shared web card/panel/pill/list/timeline primitives.
- `web-companion/app/globals.css`
  - Shared Bento tokens, materials, shadows, radii, hero layout, pills, timeline, lists, and dark/light theme palette.

### Web touched routes already on Bento shell
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`

These already express the M002 read-model/seam work in a Bento shell. S04 should tighten consistency, not replace them.

## Existing code and patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative mobile Bento tokens; extend here if new tones/spacing are truly needed instead of scattering constants.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared mobile card/section/field surfaces; reuse to preserve hierarchy and avoid ad hoc rounded rectangles.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — strongest M002 truth surface on mobile; keeps import trust, match trust, diagnostics, and finalize readiness separate.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — authoritative mobile read-model projection for recent people, recall, and saved detail snapshots.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merge continuity and source continuity; best candidate for final premium tightening.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — stable sync/status/failure summary projection; styling should remain a projection of this truth, not invent new state.
- `web-companion/lib/data/people.ts` — canonical web people/circles/detail/sync seam; keep route refreshes dependent on this data boundary.
- `web-companion/lib/data/live-people.ts` — authoritative live web continuity adapter with structured errors; useful for milestone-close continuity proof and failure-state presentation.
- `web-companion/app/(app)/people/page.tsx` — current assembled people workspace surface; good place to judge Bento coherence against mobile People and Sync screens.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route already follows persisted merged-history/source continuity; should remain grounded in `getPersonDetail` rather than UI-only summaries.
- `web-companion/app/(app)/circles/page.tsx` — circle hierarchy route already aligned to shared shell; useful for proving shared tokens/components across multiple web surfaces.

## Key implementation constraints

- **Local-first remains a hard constraint.** S04 cannot restyle in a way that implies account-first operation or hides local-only states.
- **Hosted continuity proof is intentionally narrow.** S01 only truthfully proved the hosted boundary for contact/source-capture continuity plus matching web reads; do not overclaim circles/events/encounters as independently live-synced if they are not proven.
- **R020 is still not fully retired.** The targeted class-path selector issue and the capture relaunch regression remain real milestone risks.
- **Design work must stay attached to reusable components and real surfaces.** `DESIGN_DIRECTION.md` explicitly warns against screenshot-only polish and loud/generic AI aesthetics.
- **The web companion uses shared data seams and a lightweight Next App Router shell.** Route rendering should continue to depend on `protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getCircles`, and `getSyncPanel` instead of bypassing those seams for prettier pages.

## What the design direction implies for S04

From `DESIGN_DIRECTION.md`, the intended direction is:
- restrained neutral foundation
- one deep accent color
- one warm support color
- premium through spacing, material quality, and hierarchy
- no loud gradient-heavy or over-pill-heavy UI
- one hero surface per screen, not many competing highlights

The current Bento implementation already approximates this well. S04 should therefore focus on:
- reducing duplicate emphasis where multiple adjacent hero-ish cards compete
- tightening section rhythm between hero / primary section / secondary sections
- ensuring support/warning/danger tones mean the same thing across capture, sync, and detail flows
- keeping circles visually important but not louder than the person/trust content
- preserving legibility of diagnostics and failure states within the calmer premium system

## Verification realities for this slice

### Truthful proof surfaces already known to execute
- `bash scripts/verify-s01-live-continuity.sh`
  - Highest-trust integration proof for mobile/backend/web continuity.
  - Reports mobile, web, and smoke phases separately.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - S02/S03 real mobile proof for imported-source review, ambiguous matching, and keep-separate behavior.
- `AllMyCirclesTests/Matching/ContactDraftMatchingTests.swift`
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
- web node-based continuity tests under `web-companion/src/__tests__/...`

### Fragile / caveated proof surfaces
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - `testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still called out as red from S01.
- Class-path targeted `xcodebuild -only-testing:AllMyCirclesUITests/Capture/...`
  - Still capable of false-green `Executed 0 tests` output.
- More generally, selector-targeted `xcodebuild -only-testing` invocations in this generated project can be misleading unless execution count is checked.

### Implication for S04 proof strategy
S04 should likely present milestone proof as a combination of:
- continuity script execution
- web continuity/route contract execution
- targeted mobile suites known to execute for imports/matching/detail/sync/recall where possible
- explicit documentation of any remaining non-retired UI-proof caveat if the relaunch regression remains unresolved

If S04 attempts to retire R020 more fully, the relaunch recovery anchor in `PeopleHomeView` / `CaptureReviewFlowUITests` is the highest-risk area to investigate first.

## Common pitfalls

- **Overclaiming proof from green `xcodebuild` output** — always confirm tests actually executed and did not return `Executed 0 tests`.
- **Restyling around truth instead of from truth** — keep UI hierarchy driven by persisted draft match state, sync status snapshots, and detail projections.
- **Adding more Bento variants than necessary** — use the existing mobile/web token systems and primitives instead of proliferating one-off card styles.
- **Making warning/danger tones too decorative** — these tones carry actual trust/failure meaning in capture review and sync status.
- **Creating divergence between mobile and web Bento language** — S04’s job is assembled coherence, not separate aesthetic explorations.
- **Letting premium UI suppress inspectability** — failure codes, diagnostics, merge outcomes, and source continuity need to remain easy to inspect.

## Open risks

- The still-red relaunch recovery UI path may block any claim that full capture/recall/sync UI proof is fully retired.
- If S04 adds new styling wrappers around existing controls, it could accidentally break accessibility identifiers that the current UI suites depend on.
- The web companion pages are on a stable Bento shell, but route-level polish could drift from the mobile visual language if new local CSS patterns are introduced outside `bento-primitives.tsx` / `bento-shell.tsx`.
- Because the live hosted proof boundary is narrower than the overall relationship-memory model, milestone-close writeups must avoid implying broader real-backend coverage than S01 actually proved.

## Don’t hand-roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Mobile design tokens and tone mapping | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already aligned with `DESIGN_DIRECTION.md` and used across touched M002 surfaces. |
| Mobile premium card/section surfaces | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Keeps hierarchy consistent and avoids ad hoc SwiftUI styling drift. |
| Mobile review truth surface | `DraftReviewView` + persisted `ContactDraft` match/import state | S03 already separated trust surfaces correctly; S04 should style this, not replace it. |
| Web shared Bento layout and primitives | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Already define the web companion’s premium language and should remain the shared surface. |
| Web continuity data | `web-companion/lib/data/people.ts` and `live-people.ts` | Preserve real seam selection, structured errors, and truthful route contracts. |
| Cross-surface continuity verification | `scripts/verify-s01-live-continuity.sh` | Highest-signal truthful proof surface currently available. |

## Skills discovered

Installed skills already relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend/web UI | `frontend-design` | installed |
| Playwright/tooling | `playwright-dev` | installed |
| React / Next.js performance patterns | `vercel-react-best-practices` | installed |

Promising not-installed skills discovered during research:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

Only the SwiftUI and Next.js entries look directly relevant to S04 core work. Playwright is secondary unless S04 expands browser-based verification beyond the existing node/web proof surface.

## Relevant library guidance

### SwiftUI
Context7 docs reinforce a few useful constraints:
- Materials and presentation backgrounds should be used **sparingly** for hierarchy, not everywhere.
- `background(_:in:)` and shaped materials are appropriate for premium card/sheet treatment.
- Custom foreground styles can disable vibrancy, so strong branded color usage should remain selective.

This fits the repo’s current Bento approach: warm surfaces, restrained gradients, and selective hero emphasis rather than frosted-glass overload.

### Next.js App Router
Context7 docs confirm:
- global CSS in App Router should remain truly shared/app-wide
- layouts are the right place for consistent shared structure
- route-level styling should stay compositional rather than route-bespoke when a shared shell exists

That supports keeping the web refresh centered on `app/layout.tsx`, `bento-shell.tsx`, `bento-primitives.tsx`, and shared CSS tokens rather than inventing route-specific styling systems.

## Research conclusion

S04 is less a greenfield design slice and more a **coherence + proof-hardening slice**. The core technical/design direction is already established in code. The work now is to:
- finish making the touched mobile and web surfaces feel like one premium Bento product,
- preserve the already-built trust/continuity/read-model seams,
- and produce milestone-close evidence without relying on known false-green test selector paths.

The most likely implementation win is to tighten shared Bento semantics and remove inconsistencies. The most likely proof risk is still the unresolved iOS relaunch recovery path and misleading targeted UI selectors.

## Sources

- Bento direction, palette, restraint rules, and token guidance (source: `DESIGN_DIRECTION.md`)
- Existing mobile Bento tokens and components (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- M002 touched mobile surfaces and truth projections (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`)
- Known UI-proof caveats and remaining relaunch regression surface (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, plus preloaded S01/S03 summaries)
- Existing web Bento shell, primitives, and routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Web continuity and structured live adapter constraints (source: `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, `web-companion/src/support/renderPeopleSyncCompanion.ts`)
- SwiftUI material/background guidance (source: Apple SwiftUI docs via Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router shared layout/global CSS guidance (source: Next.js docs via Context7 `/vercel/next.js`)
