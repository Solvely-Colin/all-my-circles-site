# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and supports **R019 — production-ready backend continuity**, **R020 — stable full-surface verification for capture/recall/sync**, and **R021 — higher-quality capture review, enrichment, and draft confidence handling**. Research shows the codebase already has a meaningful Bento foundation on both iOS and web: shared color tokens, card/section primitives, refreshed capture/review/detail/sync surfaces on mobile, and a parallel Bento shell plus primitives in the web companion. S04 therefore should **assemble and prove** this system rather than invent a second visual language.

The biggest milestone-close risks are not raw component gaps but **proof cohesion** and **surface consistency**. Mobile now exposes Bento-styled capture, people, detail, circles, and sync screens, while web exposes Bento-styled people, person detail, and circles pages. However, the evidence from S01–S03 still says the most trustworthy integrated proof is the hosted continuity script plus selective UI tests, because some targeted `xcodebuild -only-testing` selectors can still report green with `Executed 0 tests`, and the known `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` regression remains the standing caveat. S04 should therefore focus on (1) tightening the touched visual system across already-updated surfaces, (2) explicitly using the persisted truth surfaces from S03 for merge/source continuity presentation, and (3) producing a milestone-close proof story that is truthful about which commands executed real tests versus which selector paths remain fragile.

## Recommendation

Take an **assembly-first Bento pass** instead of broad restyling. Reuse the existing `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoShell`, and `bento-primitives` as the only styling primitives for the milestone-touched flows. Concentrate on these user-facing surfaces:

- iOS: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`
- Web: `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, `app/(app)/circles/page.tsx`, and shared `components/bento-shell.tsx` / `components/bento-primitives.tsx`

For proof, do not rely on “looks refreshed” prose. Build the final slice around:

1. **Token/component consistency evidence** — touched surfaces should all route through the shared Bento primitives rather than ad hoc styling.
2. **Real continuity evidence** — continue using `bash scripts/verify-s01-live-continuity.sh` as the highest-signal integrated proof for hosted continuity.
3. **Truthful UI proof** — use executed UI tests with stable accessibility IDs where available, and explicitly document the remaining selector-discovery and relaunch caveats if they are not retired.
4. **Assembled milestone scenario coverage** — show that imported-source review, ambiguous match handling, saved merged history, sync attention state, and web continuity are all visible through the refreshed Bento surfaces.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS visual language for refreshed M002 screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the design-direction palette, spacing, radius, card hierarchy, and confidence/status semantics. |
| Shared web visual language for refreshed companion routes | `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx` | Already mirrors the Bento palette and shell structure across people, detail, and circles routes. |
| Saved merge/source truth surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView` | S03 established this as the authoritative user-facing detail projection; re-deriving from store internals would weaken trust and duplicate logic. |
| Imported-source + match-trust review structure | `DraftReviewView` with separate “Import trust” and “Match trust” sections | This separation is already a deliberate S03 design/UX decision and should be preserved, not collapsed for cosmetic reasons. |
| Hosted milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | S01–S03 identify this as the most trustworthy executed integration proof surface. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — source of truth for Bento intent: warm editorial light theme, graphite dark theme, controlled evergreen accent, restrained support/warm tones, premium-not-flashy hierarchy.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — tokenized iOS palette, spacing, radius, confidence/status tones mapped closely to the design direction.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared card, section, confidence badge, and field-surface patterns for iOS. Reuse instead of creating per-screen containers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero + launcher cards; good baseline for premium entry-point hierarchy.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important S04 mobile surface because it already presents separate identity, encounter, import trust, match trust, diagnostics, and finalize sections through shared Bento primitives and stable accessibility IDs.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — the recovery row, recall UI, and recent/results sections already use Bento containers and expose the `recoveredDraftRow` anchor that is central to the known S01 relaunch regression.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory detail surface for merged history, circles, encounter timeline, and source continuity; likely the highest-value “assembled proof” mobile screen.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — clean Bento sync attention surface with stable identifiers (`syncStatusBadge`, failure labels, retry button) that supports both R010 and S04 proof.
- `web-companion/app/globals.css` — shared web token layer with Bento-aligned palette, halo/background treatment, card hierarchy, pills, timeline styling, and responsive layouts.
- `web-companion/components/bento-shell.tsx` — common app frame/topbar/hero shell for touched web routes; use this as the shell contract for any further S04 refinement.
- `web-companion/components/bento-primitives.tsx` — common section header, status card, metric card, list card, pill, panel, and timeline primitives; should remain the main abstraction boundary.
- `web-companion/app/(app)/people/page.tsx` — assembled web overview for recent people, search hits, sync state, and continuity context.
- `web-companion/app/(app)/people/[id]/page.tsx` — web detail projection for merged profile, grouped encounter continuity, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — circle hierarchy page already sharing the Bento shell and sync context.
- `web-companion/lib/data/people.ts` — stable seed/live read-model seam; web refresh must not bypass these data functions.
- `web-companion/lib/data/live-people.ts` — authoritative live continuity error surface with stable codes (`sync.live.*`); keep these visible in proof rather than hiding failure modes under styling.

## Constraints

- S04 owns **R024** directly, but must not regress or obscure S01–S03’s validated behavior for **R019**, **R021**, and the failure-visibility portions of **R010**.
- The product must remain **local-first**; visual refresh cannot imply backend-required capture flows or hide local draft recovery states.
- Per D032, Bento refresh work must stay attached to **real touched surfaces and reusable components**, not screenshot polish or isolated experiments.
- Per S03 forward intelligence, the preferred truth surface is **persisted draft match state + projected person-detail snapshots**, not raw store inspection.
- Per S01/S03, targeted `xcodebuild -only-testing` remains fragile; some commands may succeed with `Executed 0 tests`. Slice proof must distinguish executed proof from selector false-greens.
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains the known unresolved broad UI regression unless S04 explicitly retires it.
- Web pages must continue to read through `protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getCircles`, `getSyncPanel`, and `searchPeople`; no visual work should bypass those seams.
- Web live continuity requires configured env/runtime (`AMC_WEB_CONTINUITY_URL` / live runtime selection) and surfaces structured `sync.live.*` errors when unavailable; those user-visible truth surfaces should remain legible in the refreshed UI.

## Common Pitfalls

- **Restyling with one-off containers** — Avoid per-screen bespoke backgrounds, radii, or pill systems. Reuse `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoShell`, and `bento-primitives` so the milestone feels assembled rather than collage-like.
- **Collapsing trust surfaces together** — `DraftReviewView` intentionally separates import trust from match trust. Merging them for compactness would undermine S03’s trust model and UI-test anchors.
- **Treating web as purely cosmetic** — The web companion is part of the milestone proof. Keep sync diagnostics, read-model continuity messaging, source continuity, and circle/detail links explicit.
- **Using selector-green output as proof** — Some targeted Xcode selectors still report 0 tests. Verify actual execution counts or pair with broader commands and the hosted continuity script.
- **Masking failure visibility to look “premium”** — Bento direction is calm and premium, not sanitized. Failure phase/code/summary and ambiguous match states should remain first-class.
- **Breaking accessibility/test anchors while polishing UI** — Many proof surfaces depend on existing accessibility identifiers like `recoveredDraftRow`, `draftMatch*`, `syncStatusBadge`, `peopleRecall*`, and `personDetail*`.
- **Duplicating token systems between Next and the node server runtime** — there is still styling overlap in `web-companion/server.mjs`; if touched, keep parity with `app/globals.css` instead of letting them drift.

## Open Risks

- The milestone may still close with an honest **R020 caveat** if S04 cannot retire the relaunch regression and selector-discovery quirk.
- The iOS Bento system currently covers many screens, but there may still be inconsistency in tone emphasis, pill density, or section hierarchy across capture/review/detail/sync that makes the app feel partially refreshed rather than fully assembled.
- Web shell quality is good, but the companion may still feel more “static dashboard” than “premium product” unless hierarchy, copy restraint, and continuity emphasis are tuned consistently across all three touched routes.
- Because both seed and live seams exist, visual proof could accidentally rely on seeded happy-paths while under-demonstrating live failure visibility. S04 should show both healthy continuity and diagnosable degraded states.
- The relaunch recovery surface remains especially fragile because it is simultaneously a UX surface, a proof anchor, and a known failing test path.

## Active Requirements This Slice Owns or Supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary S04 requirement.
  - Scope should center on the mobile capture/review/people/detail/sync flows and the web companion people/detail/circles routes already touched by M002.

### Supporting
- **R019 — Production-ready backend continuity**
  - S04 should preserve and visibly prove live mobile→backend→web continuity through refreshed surfaces, not replace proof with design-only artifacts.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must honestly assess whether milestone-close proof retires or still carries the selector/relaunch caveats.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve the separate trust cards, confidence presentation, and richer saved-memory detail introduced in S03 while making them feel coherent and premium.

## Skill Discovery

Installed and directly relevant skills already available:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend / UI design | `frontend-design` | installed |
| Motion / interaction review | `design-motion-principles` | installed |
| React / Next.js performance patterns | `vercel-react-best-practices` | installed |

Promising additional skills discovered (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Tailwind / utility CSS patterns | `josiahsiegel/claude-plugin-marketplace@tailwindcss-advanced-layouts` | available — `npx skills add josiahsiegel/claude-plugin-marketplace@tailwindcss-advanced-layouts` |

Notes:
- Tailwind-specific skills are lower priority here because the web companion is currently using custom CSS primitives rather than Tailwind.
- For actual S04 implementation, the already-installed `frontend-design` and `swiftui` skills are the strongest direct fit.

## Research Notes from Installed Skills

- `frontend-design` reinforces that the team should commit to a clear visual point of view rather than generic polish. This matches the design direction’s “premium, calm, intentional” guidance and supports using one hero per screen, restrained accenting, and composition-led quality.
- `design-motion-principles` is useful if S04 adds motion, but its main research value here is a warning: do not add gratuitous animation. If motion is introduced, it should be sparse, support hierarchy/transitions, and preserve accessibility (`prefers-reduced-motion` on web).
- The current web CSS already includes limited interactive transitions and color-scheme support; any additional motion should stay restrained and likely align more with Emil/Jakub than playful Jhey-style experimentation for this product context.

## Implementation Constraints and Verification Targets

Recommended S04 verification targets, based on the existing proof surfaces:

- `bash scripts/verify-s01-live-continuity.sh`
  - Highest-signal integrated proof for hosted continuity.
- `xcodebuild test ... -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`
  - Best real mobile review/import/match UI signal from S02/S03.
- `xcodebuild test ... -only-testing:AllMyCirclesUITests/People/ContextualRecallUITests`
  - Important for refreshed recall/people/detail surfaces, but verify real execution count.
- `xcodebuild test ... -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
  - Important for sync attention-state UI proof, but verify real execution count.
- Web tests already aligned to the real read-model seam:
  - `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
  - `cd web-companion && npm run test:e2e -- live-continuity`

If S04 attempts to retire the relaunch caveat, explicitly include:

- `xcodebuild test ... -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests`

and verify that the known `testFixtureScanReviewRecoversDraftStateAfterRelaunch` issue actually executes and passes rather than disappearing behind selector ambiguity.

## Sources

- Bento visual direction, palette, restraint guidance, and component priorities (source: `DESIGN_DIRECTION.md`)
- Shared iOS Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched surfaces and proof anchors for capture, review, recall, detail, and sync (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Shared web Bento shell, primitives, and token CSS (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web companion touched routes and continuity/read-model seam usage (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`)
- Existing UI-test and accessibility-identifier proof surfaces for sync, recall, relaunch recovery, detail, and additional ingestion (source: `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`)
- Skills discovery results from `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, and `npx skills find "Tailwind CSS"`
