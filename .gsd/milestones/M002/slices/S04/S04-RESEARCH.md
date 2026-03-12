# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the final assembly work for **R024** and supports closeout proof for **R019** and **R020**. The codebase already contains a meaningful Bento foundation on both mobile and web: SwiftUI has shared `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` primitives, while the web companion has parallel shell/primitives plus shared CSS tokens in `web-companion/app/globals.css`. This means S04 should **not invent a second design system**. The real job is to complete the milestone by applying the existing Bento language consistently across the touched proof surfaces: mobile capture/review/people/sync and the web people/circles/detail routes.

The slice’s main risk is not raw implementation difficulty; it is **proof honesty and cohesion**. S01-S03 already delivered live continuity, imported-source review, and conservative matching, but the remaining milestone caveats are about whether the assembled product actually feels coherently premium and whether the final proof surface truthfully covers real behavior. S04 therefore needs to couple visual refresh work to stable identifiers and existing diagnostics rather than styling over them. It should treat `scripts/verify-s01-live-continuity.sh` as the highest-trust continuity proof, and explicitly call out where `xcodebuild -only-testing` still produces false-green `Executed 0 tests` output.

## Active requirements this slice owns or supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research target: ensure the refresh extends existing tokens/components instead of fragmenting them, and that the touched flows visibly feel like one system.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Supported via final assembled milestone proof.
  - Research target: keep final verification anchored to the already-proven live contact/source-capture seam, not assumed broader hosted coverage.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Supported via milestone-close proof.
  - Research target: avoid depending on known-fragile selector shapes; prefer truthful executed proof surfaces and document remaining limitations explicitly.

## Recommendation

Take an **assembly-first, token-first** approach:

1. **Reuse the existing Bento primitives** on both platforms instead of restyling screen-by-screen.
2. **Concentrate on the milestone-touched journeys**:
   - mobile capture launcher
   - mobile draft review for imports and ambiguous match handling
   - mobile people/recovery/recall/detail
   - mobile sync status
   - web people overview, person detail, and circles
3. **Close the premium-feel gap through consistency**, not by adding new ornamental complexity:
   - stronger hierarchy
   - better spacing rhythm
   - more consistent tone mapping for success/warning/danger/support states
   - clearer “hero / section / field” progression
   - premium but restrained motion/hover polish where the platform already supports it
4. **Keep verification truthful**:
   - use `scripts/verify-s01-live-continuity.sh` as the authoritative continuity regression
   - use existing UI identifiers as the proof seam
   - if targeted `xcodebuild` selectors still 0-run, say so in proof artifacts instead of pretending they are valid coverage

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already establishes palette, spacing, radius, confidence/status tone, and card/section/field primitives used by capture flows. |
| Web Bento styling | `web-companion/app/globals.css` + `components/bento-shell.tsx` + `components/bento-primitives.tsx` | Already provides route-wide tokens, shell framing, cards, pills, panels, metrics, and timeline primitives. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-trust proof surface across mobile hosted contract, web continuity, and smoke phases. |
| Mobile recovery/recall/detail truth surfaces | `PeopleHomeView`, `DraftReviewView`, `PersonDetailView`, `SyncStatusView` | These are the real user-facing seams with stable accessibility identifiers already used by tests. |
| Saved merge/source truth projection | `PeopleOrganizationViewModel.PersonDetailSnapshot` consumers in `PersonDetailView.swift` and web `getPersonDetail` consumers | S03 intentionally moved truth to persisted projections; S04 should style these surfaces, not bypass them. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — Authoritative mobile design tokens: light/dark palette, spacing, radii, field-confidence tones, and status tones. Reuse this rather than introducing ad hoc colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — Core mobile primitives for card, section, confidence badge, and field surface. This is the right layer for any global Bento refinement.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — Already partially refreshed. Good reference for hero + launcher hierarchy and for how touched M002 capture entrypoints are grouped.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — Most important mobile S04 surface. Already separates identity, encounter context, import trust, match trust, diagnostics, and finalize. S04 should refine hierarchy and polish without collapsing those trust boundaries.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Real recovery + recall + recent-people surface. Contains `recoveredDraftRow`, recall query/filter identifiers, and recent/result states used in proof.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — Real saved-memory detail surface for merge/source continuity. Critical for showing S03 outcomes in a premium system rather than raw utilitarian rows.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Existing Bento sync UI already maps healthy vs attention states; S04 can improve consistency and visual priority while preserving failure visibility.
- `web-companion/app/globals.css` — Authoritative web Bento tokens and layout utilities. Already mirrors SwiftUI palette closely.
- `web-companion/components/bento-shell.tsx` — Shared app frame and hero shell for web companion routes.
- `web-companion/components/bento-primitives.tsx` — Shared web primitives for section headers, status cards, metric cards, list cards, pills, panels, and timelines.
- `web-companion/app/(app)/people/page.tsx` — Current people overview shell for sync state, recent people, search, and companion surface links.
- `web-companion/app/(app)/people/[id]/page.tsx` — Current merged profile / timeline / source continuity detail route.
- `web-companion/app/(app)/circles/page.tsx` — Already uses Bento shell and should remain visually consistent with people routes.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — Important because one test still exposes the relaunch recovery gap; S04 proof must not overclaim here.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — Truth surface for people/recall/detail continuity on mobile.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — Truth surface for mobile sync state visibility.

## Constraints

- **Do not create a parallel design system.** Mobile and web already have Bento token layers; S04 should extend/refine them.
- **Local-first behavior remains non-negotiable.** Visual refresh cannot imply that backend connectivity is required before capture/review is useful.
- **Trust surfaces must stay separate.** S03 intentionally separated import trust and match trust in `DraftReviewView`; S04 should not recombine them for cosmetic simplicity.
- **Failure visibility must remain explicit.** Sync and ambiguous-match states need to stay legible and inspectable, not visually softened into ambiguity.
- **Hosted continuity proof is intentionally narrow.** The supported live seam is contact + source-capture continuity; do not claim circles/events/encounters have independent hosted proof beyond that boundary.
- **R020 still has known selector fragility.** Targeted `xcodebuild -only-testing` can still report success with `Executed 0 tests`; final proof must distinguish real execution from selector false-greens.
- **The recovery relaunch regression is still real until proven fixed.** `testFixtureScanReviewRecoversDraftStateAfterRelaunch` is the standing mobile caveat from S01.

## Common Pitfalls

- **Restyling individual screens ad hoc** — This will fragment the Bento language. Make token/primitives changes first, then update screens through those abstractions.
- **Hiding diagnostics to look “cleaner”** — Premium for this product means calm clarity, not reduced inspectability. Keep failure codes, attention summaries, and draft diagnostics visible.
- **Treating web as screenshot polish only** — The web companion routes already have real shell/primitives and continuity semantics. S04 should keep data seams intact while raising visual cohesion.
- **Overclaiming proof coverage** — If a command still 0-runs or a relaunch case is still red, record it truthfully instead of burying it under broader green commands.
- **Changing accessibility identifiers during visual cleanup** — Existing tests rely on stable identifiers such as `recoveredDraftRow`, `draftReviewProcessingState`, `peopleRecallQueryField`, `syncStatusBadge`, etc. Preserve them.
- **Introducing motion without fallback** — Web CSS currently has some hover transitions but no explicit `prefers-reduced-motion` handling surfaced in the touched CSS. Any new motion should include a reduced-motion path.

## Implementation constraints and research findings

### Mobile Bento system status
- SwiftUI already has a coherent token set:
  - palette: `canvas`, `elevated`, `subtle`, `border`, `inkPrimary/Secondary/Tertiary`, semantic accents and statuses
  - spacing: `xSmall`, `small`, `medium`, `large`, `xLarge`
  - radius: `medium`, `large`
- The capture/review/people/sync surfaces already consume those tokens, which is good for S04 because the main work is consistency tuning rather than invention.
- `DraftReviewView` is already structurally strong for S04 because it presents the exact trust boundaries S03 established.

### Web Bento system status
- `web-companion/app/globals.css` mirrors the Bento palette via CSS variables and includes:
  - shared fonts
  - light/dark tokens
  - shell/card/grid/list/panel/timeline primitives
  - some hover transitions (`.amc-list-item--interactive`)
- The web people/detail/circles routes are already wired through reusable shell/primitives. This lowers implementation risk and suggests S04 should focus on consistency, spacing, state emphasis, and polish rather than structural rewrites.
- There is currently **no obvious reduced-motion media query** in the touched web CSS. If S04 adds more motion, it should add `@media (prefers-reduced-motion: reduce)` guards.

### Verification constraints
- `scripts/verify-s01-live-continuity.sh` is the most authoritative cross-surface proof because it executes real tests for hosted continuity and reports phase-level status.
- Mobile targeted UI verification remains partly fragile:
  - `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still the known real regression from S01 summary.
  - Some targeted `-only-testing` invocations can still falsely report `Executed 0 tests`.
- Because of that, S04 proof should distinguish:
  - **executed continuity proof**
  - **executed UI proof**
  - **known selector/discovery limitations**

## Open Risks

- **The premium refresh could remain uneven** if S04 tweaks only capture/review while leaving people/sync/detail routes feeling like adjacent systems.
- **The milestone could still close with a proof caveat** if the relaunch recovery case remains unresolved or if proof relies too heavily on selector-fragile targeted commands.
- **Shared token drift between SwiftUI and web** could increase if S04 changes one palette/radius/spacing system without mirroring the other.
- **Web accessibility debt could grow** if extra hover/transition polish lands without reduced-motion handling.
- **“Premium” may be interpreted as more decorative instead of more intentional**; this product needs restrained, confidence-building visuals, not noisy novelty.

## Skills Discovered

Installed or already available relevant skills:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend UI design | `frontend-design` | installed |
| Component systems | `building-components` | installed |
| Motion / interaction polish | `design-motion-principles` | installed |
| Next.js / React performance patterns | `vercel-react-best-practices` | installed |

Promising external skills discovered (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Design systems | `refoundai/lenny-skills@design-systems` | available — `npx skills add refoundai/lenny-skills@design-systems` |

## Current-library guidance

### SwiftUI
Context7 guidance confirms:
- `accessibilityIdentifier(_:)` is the correct testing seam and should be preserved through any visual refactor.
- adaptive color handling should continue using context-aware/dynamic colors; the current `Color(light:dark:)` token pattern is aligned with that.

### Next.js / App Router
Context7 guidance confirms:
- global CSS should remain centralized at the app/root layout level for app-wide styling concerns.
- App Router supports current route-level server-component patterns; S04 should keep using shared global styling for the Bento shell/primitives rather than scattered page-local CSS.

## Suggested execution focus for S04

1. **Audit the touched mobile views for visual consistency**
   - `CaptureHomeView`
   - `DraftReviewView`
   - `PeopleHomeView`
   - `PersonDetailView`
   - `SyncStatusView`
2. **Move any repeated pill/badge/hero/detail-row patterns toward shared Bento primitives** if duplication is causing divergence.
3. **Align tone semantics across mobile and web**
   - success = healthy/confirmed
   - warning = attention / merge history / ambiguity requiring care
   - danger = hard blocker/failure
   - support/active = informative but non-blocking state
4. **Refine web shell cohesion** across people, detail, and circles rather than adding one-off page flourishes.
5. **Add reduced-motion-safe polish on web** if motion is introduced or expanded.
6. **Build final proof around truthful command surfaces** and explicitly annotate any remaining R020 caveat.

## Sources

- Existing Bento token layer and mobile shared primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched milestone surfaces and identifiers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Mobile UI proof seams and known caveats (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, plus preloaded S01/S03 summaries)
- Web Bento shell, primitives, and tokens (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web touched milestone routes (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Live continuity seam constraints and structured failure behavior (source: `web-companion/lib/data/live-people.ts`, `web-companion/lib/data/people.ts`, preloaded S01 summary)
- SwiftUI documentation on `accessibilityIdentifier(_:)` and adaptive color handling (source query: `SwiftUI`; library: `/websites/developer_apple_swiftui`)
- Next.js App Router documentation on global CSS and app-wide styling patterns (source query: `Next.js`; library: `/vercel/next.js`)
- Skill discovery queries used:
  - `npx skills find "SwiftUI"`
  - `npx skills find "Next.js"`
  - `npx skills find "design systems"`
