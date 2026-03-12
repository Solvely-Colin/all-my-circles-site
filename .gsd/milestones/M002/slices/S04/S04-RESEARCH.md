# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports closing the remaining milestone proof story for **R019**, **R020**, and the assembled cross-slice presentation of already-validated **R021**. The slice is not starting from zero: a substantial Bento token/component layer already exists on iOS (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`) and the web companion already has a parallel Bento shell and primitive set (`bento-shell.tsx`, `bento-primitives.tsx`, `globals.css`). The practical S04 job is therefore less “invent a new design system” and more “finish aligning the touched M002 flows into one coherent premium system, then prove those refreshed flows truthfully across mobile + web + live continuity.”

The highest-risk execution issue is not visual implementation but proof credibility. S01 and S03 both recorded that targeted `xcodebuild -only-testing` can report success with `Executed 0 tests`, and the broad iOS UI surface is still held back by `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`. That means S04 research should treat the current **truthful** proof anchor as `scripts/verify-s01-live-continuity.sh`, while any milestone-close mobile UI proof must either (a) repair the relaunch recovery path and use selectors that actually execute or (b) explicitly replace brittle selector-based proof with stronger truthful commands and artifacts.

## Recommendation

Take S04 as a **design-system completion + assembled-proof** slice, not a broad redesign. Reuse the existing Bento primitives and finish the premium refresh on the concrete M002 surfaces that users actually touched in S02/S03:

- iOS capture launcher and draft review
- iOS people recall and saved person detail
- iOS sync status surface
- web companion people overview, person detail, and circles overview

Then close the slice with a proof package that is explicit about what is real:

1. **Visual coherence proof**: verify all touched mobile/web surfaces use the shared Bento token language rather than ad hoc styles.
2. **Flow proof**: show assembled flow coverage across import/review/match/save/detail/sync/web continuity.
3. **Truthful verification**: lean on `scripts/verify-s01-live-continuity.sh` for live continuity, and treat any remaining iOS UI-targeting quirks as a first-class milestone-close risk to retire or document honestly.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS premium card/section styling | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` + `BentoTheme.swift` | Already encodes palette, spacing, radii, tone semantics, and shared surface structure across current M002 screens. |
| Web premium shell/layout | `web-companion/components/bento-shell.tsx` | Already provides the topbar, app frame, hero shell, and route-level composition for touched web surfaces. |
| Web status/list/pill primitives | `web-companion/components/bento-primitives.tsx` | Keeps people/circles/detail routes on one component language instead of route-specific markup drift. |
| Truthful live continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy executed integration seam recorded by prior slices; use it rather than inventing a fake browser-only proof story. |
| Review trust surface separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust from match trust with stable identifiers; S04 should style and verify this, not redesign the logic boundary. |

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: **M002/S04**
  - Real slice implication: S04 must show materially premium, calm, intentional Bento treatment on the actual surfaces touched by S02/S03, not only in documentation or mockups.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Support implication: S04 must preserve and prove live hosted mobile→backend→web continuity while presenting refreshed surfaces.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Support implication: S04 is where milestone-close proof needs to retire or truthfully replace the lingering UI-proof caveats from S01/S03.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Support implication: S04 should visually reinforce the S03 trust model without collapsing import trust and match trust into one noisy surface.

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm editorial light theme, graphite dark theme, deep evergreen accent, restrained support/warm tones, calm premium hierarchy, no neon/AI-gradient styling.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — shared iOS design tokens for palette, spacing, radii, confidence tones, and status tones. This is the mobile source of truth for Bento styling.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS card/section/field surface primitives. Prefer extending these over adding screen-local style wrappers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already partly refreshed Bento launcher. Good foundation for S04 premium polish on capture entry hierarchy.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already structured into hero, identity, encounter, import-trust, match-trust, diagnostics, and finalize sections with stable identifiers. S04 should refine tone/hierarchy, not change the semantic sectioning unless proof benefits.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — current People/Recall surface with Bento cards and explicit recovery/recall/results sections. Important because it contains the unresolved recovered-draft row used by the failing relaunch UI test.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already strongly Bento-aligned and likely close to final; use as a quality bar for other mobile surfaces.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync status page already uses Bento cards and field surfaces but likely still needs premium hierarchy tuning to feel equal to capture/detail surfaces.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — authoritative signal that relaunch recovery still matters; `testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still the known red path from S01.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — real mobile recall proof surface for People tab / result navigation / no-match diagnostics.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — real mobile sync-state proof surface for local-only / healthy / attention-needed states.
- `web-companion/app/globals.css` — web token layer already mirrors the design direction: warm paper canvas, restrained shadows, emerald/amber halos, display/body font separation, pill/card/panel system.
- `web-companion/components/bento-shell.tsx` — shared web frame for top-level app chrome and hero composition.
- `web-companion/components/bento-primitives.tsx` — shared web cards, pills, panels, timeline, and section headers. Extend here before inventing page-local components.
- `web-companion/app/(app)/people/page.tsx` — web people overview already expresses the intended Bento shell plus sync and search/read-model hierarchy.
- `web-companion/app/(app)/people/[id]/page.tsx` — web person detail is aligned to the read-model seam and should be kept tied to `getPersonDetail`, not turned into a static design exercise.
- `web-companion/app/(app)/circles/page.tsx` — web circles page already continues the same shell and is part of the S04 coherence story.
- `web-companion/app/layout.tsx` — confirms the app-wide Bento shell is already the root route pattern.

## Constraints

- **Local-first boundary remains non-negotiable.** S04 cannot introduce UI assumptions that require backend connectivity before capture or local review remains useful.
- **Use touched real surfaces only.** The requirement is a Bento refresh for M002 surfaces, not a repo-wide restyle. Screens outside capture/people/sync/web companion are not needed for slice success.
- **Preserve stable accessibility/test identifiers.** SwiftUI uses `.accessibilityIdentifier(...)` extensively in current UITests; visual work must not casually rename identifiers like `recoveredDraftRow`, `draftFinalizeButton`, `peopleRecallQueryField`, `syncStatusBadge`, etc.
- **Do not collapse trust models.** S03 explicitly separated import trust and match trust in `DraftReviewView`; S04 styling should reinforce that separation, not blur it into one generic “confidence” area.
- **Web route structure should stay on App Router shared layout patterns.** Existing pages already use shared route-level layout/components; keep structural chrome in layout/shell components rather than page-local duplication.
- **Proof must be truthful about execution.** The repo has a known false-green risk where targeted `xcodebuild -only-testing` can show success with `Executed 0 tests`.

## Common Pitfalls

- **Treating S04 as a cosmetic pass only** — avoid screenshot polish disconnected from real capture/review/detail/sync flows. Every style change should land on a real user path already covered by M002 behavior.
- **Breaking UITest selectors during visual cleanup** — preserve the existing accessibility identifiers and stable text anchors, especially around review, recovery, recall, and sync states.
- **Overusing colored pills/highlights** — the design direction explicitly warns against “too many colored pills” and loud accenting. Current surfaces already use many pills; S04 should prune and prioritize emphasis.
- **Restyling with new one-off components** — both iOS and web already have Bento primitives. Adding screen-specific bespoke wrappers will fragment the system and make proof harder.
- **Claiming R020 is closed with selector-only greens** — if a command reports `Executed 0 tests`, it is not milestone proof. S04 must use actually executed tests or clearly replace that proof surface.
- **Losing the recovery-row contract while fixing relaunch** — `PeopleHomeView` is already the stable recovery entrypoint from M001/S01 decisions; fixing relaunch should strengthen it, not replace it with a less testable path.

## Slice-Specific Risks and Unknowns

- **Unresolved relaunch regression remains the highest mobile proof risk.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` still depends on a stable unfinished scanned-draft recovery anchor surfacing after restart.
- **Selector/discovery quirk may still compromise milestone-close commands.** S01 and S03 both recorded successful invocations that reported `Executed 0 tests`, so S04 must define proof commands carefully.
- **Visual parity may currently be uneven across mobile surfaces.** `PersonDetailView` appears highly polished already; `SyncStatusView` and parts of `CaptureHomeView` may still lag in premium hierarchy and hero discipline.
- **Web shell is coherent, but route-specific content may still read as “dashboard cards” rather than one assembled milestone story.** S04 should check whether people overview/detail/circles feel like one product family rather than separate demos.
- **Design motion quality is not yet evidenced.** The design direction emphasizes premium calm, but current research did not reveal explicit motion/transition strategy for either SwiftUI or web companion surfaces.

## Proof and Verification Implications

### Most trustworthy current proof surface
- `bash scripts/verify-s01-live-continuity.sh`
  - This remains the highest-signal integrated proof because it executes real mobile hosted contract checks, web hosted continuity checks, and a smoke phase separately.

### Mobile proof surfaces to preserve/improve
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - Must either be repaired for truthful relaunch execution or replaced by stronger milestone proof plus honest caveat handling.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - Good proof surface for refreshed People recall/result/detail flow.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - Good proof surface for refreshed sync states and failure visibility.

### Web proof surfaces to preserve
- existing web continuity tests under `web-companion/src/__tests__/*` via `npm test` / `npm run test:e2e`
  - S01 established these as truthful node-based proof surfaces despite the `test:e2e` name.

### Practical S04 proof recommendation
Use a milestone-close proof bundle that combines:
- live continuity script execution
- actually executed mobile UI tests for recall/sync and, if fixed, capture relaunch
- visual artifact checks/screenshots for touched Bento surfaces
- explicit written acknowledgment if any selector shape still returns 0 executed tests

## Technology / Framework Research Notes

### SwiftUI
Relevant facts for this slice:
- SwiftUI’s `accessibilityIdentifier(_:)` is the correct stable hook for UI tests and should be preserved during refactors.
- Existing iOS screens already use these identifiers correctly, so S04 should maintain them while refining layout/material/tone.
- The current Bento token approach is compatible with semantic/dark-mode-aware color usage because `BentoTheme` uses light/dark values centrally.

### Next.js App Router
Relevant facts for this slice:
- Shared route-segment UI belongs in `layout.tsx` and shared components rather than duplicated page markup.
- This matches the current `web-companion/app/layout.tsx` + `BentoAppFrame` pattern already in use.
- Any S04 web refinement should continue to centralize app chrome and shared shell behavior instead of page-by-page divergence.

## Skill Discovery

Installed/available skills directly relevant to this slice:

- **Installed:** `frontend-design`
  - Relevant because S04 is primarily a premium UI refresh and should avoid generic styling.
- **Installed:** `design-motion-principles`
  - Relevant if S04 includes hover/transition/motion polish or an audit of premium-feel motion quality.
- **Installed:** `swiftui`
  - Relevant to iOS view refinement and verification strategy.

Promising external skills discovered via `npx skills find` (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | Promising; 8.1K installs |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | Promising; 2.9K installs |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | Promising; 7.9K installs |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | Promising; 2.9K installs |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | Promising; 8K installs |

Suggested install commands if the user later wants them:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Recommended Execution Focus for S04

1. **Audit visual completeness of the touched M002 surfaces**
   - Mobile: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`
   - Web: people overview, person detail, circles overview, shared shell/primitives

2. **Normalize hierarchy, emphasis, and restraint**
   - One hero surface per screen
   - Fewer competing pills
   - Stronger distinction between neutral/support/warning/danger semantics
   - Ensure sync/failure states feel premium but still explicit

3. **Repair or truthfully replace the remaining mobile proof gap**
   - Prioritize the relaunched recovered-draft anchor in `PeopleHomeView` / recovery flow.
   - Avoid claiming success from selector shapes that still execute 0 tests.

4. **Assemble milestone-close proof around real seams**
   - Live continuity script
   - Mobile UI tests that actually execute
   - Web tests on existing node runner
   - Optional screenshot/artifact evidence for Bento parity

## Open Risks

- The relaunch recovery test may reveal state restoration issues deeper than view styling, which would turn part of S04 into proof-hardening rather than pure UI refresh.
- Shared Bento components could still be insufficient for one or two surfaces, but extending them centrally is safer than introducing ad hoc style code.
- Without deliberate motion/interaction polish, the slice may meet “Bento” structurally but still miss the user’s “premium, calm, intentional” bar.

## Sources

- Visual direction, palette, and anti-pattern guidance from `DESIGN_DIRECTION.md`.
- iOS shared token system from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`.
- Current mobile Bento surfaces and stable identifiers from:
  - `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
  - `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
  - `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
  - `AllMyCircles/Features/People/Views/PersonDetailView.swift`
  - `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- Current mobile proof constraints from:
  - `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - prior slice summaries for S01/S03 (preloaded context)
- Current web Bento system and route structure from:
  - `web-companion/app/layout.tsx`
  - `web-companion/app/globals.css`
  - `web-companion/components/bento-shell.tsx`
  - `web-companion/components/bento-primitives.tsx`
  - `web-companion/app/(app)/people/page.tsx`
  - `web-companion/app/(app)/people/[id]/page.tsx`
  - `web-companion/app/(app)/circles/page.tsx`
- App Router shared-layout guidance from Context7 Next.js docs (`/vercel/next.js`, query: App Router server components styling patterns for shared layout and route components).
- SwiftUI accessibility identifier guidance from Context7 Apple SwiftUI docs (`/websites/developer_apple_swiftui`, query: accessibility identifiers forms cards scroll view semantic colors dark mode).
