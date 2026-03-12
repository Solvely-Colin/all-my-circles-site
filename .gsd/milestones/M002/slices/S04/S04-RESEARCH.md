# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** and supports **R019**, **R020**, and **R021**. The slice is not just a cosmetic pass. It needs to prove that the already-shipped M002 behavior across mobile and web now reads as one coherent Bento system while preserving the milestone’s truthful integration boundary: live continuity remains real, conservative matching remains inspectable, and the lingering M001/M002 proof caveat around iOS UI execution is either retired or explicitly replaced with stronger milestone-close proof.

The codebase is already partway through the Bento refresh. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` already underpin `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`. On web, `globals.css`, `bento-shell.tsx`, and `bento-primitives.tsx` already drive `/people`, `/people/[id]`, and `/circles`. That means S04 should focus on **closing visual inconsistencies, extending shared primitives only where real seams exist, and assembling milestone proof**, not inventing a second design system.

Primary recommendation: treat S04 as an **assembly and proof slice** with three parallel concerns tied together by shared tokens and verification surfaces: (1) tighten the existing Bento primitives and hierarchy on touched mobile/web screens, (2) explicitly cover the assembled flows that matter for M002 closeout, and (3) define a truthful verification contract that does not pretend the targeted Xcode selector quirk is solved if it is not. If the relaunch UI test can be fixed cheaply, fix it. If not, S04 must replace that weak proof with a stronger, explicit milestone-close command set and documented rationale.

## Recommendation

Take a **proof-first Bento completion** approach:

1. **Reuse existing Bento infrastructure instead of re-skinning ad hoc.**
   - iOS already has `BentoTheme.swift` and `BentoCard.swift` primitives.
   - Web already has `globals.css`, `bento-shell.tsx`, and `bento-primitives.tsx`.
   - S04 should extend these shared surfaces only when multiple touched screens need the same pattern.

2. **Limit visual refresh work to the actual M002 surfaces.**
   The touched, milestone-relevant surfaces are:
   - Mobile capture launcher: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
   - Mobile review flow: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
   - Mobile people/recall/recovery: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
   - Mobile person detail: `AllMyCircles/Features/People/Views/PersonDetailView.swift`
   - Mobile sync: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
   - Web people overview/detail/circles: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`

3. **Use the already-persisted trust/diagnostic surfaces as the visual content model.**
   S03 established that truth lives in persisted draft match state and projected saved-detail summaries, not in view-local heuristics. S04 should style and verify:
   - draft import trust separately from draft match trust
   - sync attention state separately from healthy state
   - source continuity and merge outcome as visible saved-memory artifacts

4. **Close the milestone with truthful proof, not selector theater.**
   The highest-confidence executable integration surface remains `scripts/verify-s01-live-continuity.sh`. For R020 support, S04 should either:
   - repair `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`, or
   - explicitly adopt a stronger milestone-close proof contract using commands that execute real tests and browser/web verification, while documenting that targeted class-path selectors are still unreliable on this generated project setup.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared Bento tokens on iOS | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already encodes the milestone palette, spacing, radii, and status/confidence semantics from `DESIGN_DIRECTION.md`. |
| Shared iOS surface structure | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`) | Prevents per-screen styling drift and keeps touched flows visually coherent. |
| Shared Bento shell and primitives on web | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | Already provide the warm editorial shell, cards, pills, panels, and timeline treatment used by the current companion routes. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | It is the most truthful integrated proof surface in the milestone and reports mobile/web/smoke phases separately. |
| Deterministic mobile proof data | `AllMyCircles/App/UITestSeeder.swift` | Seed scenarios already exist for recall, sync states, and ambiguous matching; reuse them instead of inventing brittle manual setup. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative design brief: warm editorial light theme, graphite dark theme, restrained evergreen accent, warm support color, low-noise hierarchy, and “one premium hero area per screen.”
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical mobile token layer; already mirrors the design brief’s palette and uses semantic status/confidence tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — the existing reusable mobile shell for cards, sections, confidence badges, and field surfaces; this is the right place for any shared visual refinements.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero + launcher sections; S04 should refine hierarchy and entry-card consistency here rather than replacing the structure.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the key M002 review surface. It already separates **Identity**, **Encounter context**, **Capture source**, **Possible existing matches**, **Diagnostics**, and **Finalize**. This is the main trust surface for R021 + R024.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already contains Bento hero/recovery/recall/recent/results sections and the `recoveredDraftRow` anchor required by the lingering relaunch proof gap.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already surfaces saved-memory truth: identity, circles, encounter timeline, merge continuity, and imported source captures. This should be treated as the authoritative saved-detail showcase for S04 proof.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` + `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — expose the current sync-state hero, details, failure summary, retry CTA, and inspectable diagnostics. S04 should preserve failure visibility, not flatten it into generic “healthy” chrome.
- `web-companion/app/globals.css` — canonical web tokens and shell styling. It already implements the warm paper + evergreen/amber atmosphere from the design brief with CSS custom properties.
- `web-companion/components/bento-shell.tsx` — shared web topbar and hero shell. Good seam for any cross-route hierarchy cleanup.
- `web-companion/components/bento-primitives.tsx` — shared route-level cards/pills/timeline primitives. Extend here instead of route-local one-offs.
- `web-companion/app/(app)/people/page.tsx` — current people overview shows sync state, metrics, recent people, search results, and continuity status. This is the web counterpart to the mobile People/Sync surfaces.
- `web-companion/app/(app)/people/[id]/page.tsx` — current person-detail route already exposes identity, grouped timeline, source continuity, and circle presence from `getPersonDetail`.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still contains the unresolved relaunch recovery test. This is the most likely S04 execution-risk hotspot for R020 support.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — current recall proof surface. Note: it expects `personDetailEncounterHistorySection`, but `PersonDetailView.swift` currently does not expose that identifier in the read file excerpt; verify whether this test is already brittle or relying on another hidden anchor.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — current sync-state UI proof surface using seeded sync scenarios.

## Constraints

- S04 owns **R024** and must visibly improve the touched M002 surfaces; documentation-only or token-only work is insufficient.
- S04 supports **R019** and **R020**, so the slice-close proof must still include real hosted continuity and honest verification of mobile/web touched flows.
- The product remains local-first. UI polish must not assume network presence or hide local-only/needs-attention states.
- `DESIGN_DIRECTION.md` explicitly rejects neon-heavy, gradient-heavy, toy-like, or over-pill-heavy styling. The current tokens already reflect this; avoid backsliding into louder visuals.
- The review UI’s content architecture is already decided by S03: import trust and match trust stay separate. S04 should not collapse those cards for aesthetic neatness.
- The supported hosted proof boundary from S01 is still the contact/source-capture seam. Do not claim broader live continuity coverage than the repo actually proves.
- The generated Xcode project still has a targeted `-only-testing` discovery quirk that can return `Executed 0 tests`. Any milestone-close proof contract must account for that explicitly.

## Common Pitfalls

- **Mistaking “already Bento” for “done.”** — The primitives exist, but S04 still needs coherence passes and assembled proof. Check hierarchy, tone usage, spacing, CTA consistency, and cross-surface alignment instead of assuming the requirement is already satisfied.
- **Over-styling trust surfaces.** — `DraftReviewView` and `SyncStatusView` carry diagnostics and attention state. Preserve legibility and semantics; do not bury warnings inside muted premium chrome.
- **Adding route-local primitives on web.** — Use `bento-primitives.tsx` and `bento-shell.tsx` first. Route-local custom markup will make the Bento system drift immediately.
- **Breaking UI tests while polishing labels or structure.** — Existing UITests rely heavily on accessibility identifiers like `recoveredDraftRow`, `draftFinalizeButton`, `syncStatusBadge`, `peopleRecallResultsHeader`, and `personDetailEvent`. Preserve these or update tests in lockstep.
- **Pretending selector-based proof is fixed when it is not.** — If the Xcode selector issue persists, document and route around it with truthful proof. Do not cite green `Executed 0 tests` commands as evidence.
- **Letting the web shell outrun the data seam.** — Companion pages must continue reading from `getRecentPeople`, `getSyncPanel`, `searchPeople`, and `getPersonDetail`. S04 is a presentation/proof slice, not a web-model rewrite.

## Open Risks

- The unresolved relaunch regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` may still block any claim that the older M001 UI-proof caveat is fully retired.
- There may already be hidden mismatch between UI tests and current identifiers. Example: `ContextualRecallUITests` expects `personDetailEncounterHistorySection`, but `PersonDetailView.swift` currently exposes `personDetailView`, `personDetailName`, encounter rows, and `personDetailEvent` rather than that exact section identifier.
- Web proof is currently node-test based rather than browser-E2E based. S04 milestone proof should not overstate browser execution unless a real browser verification step is added.
- Because many touched mobile screens already use the same Bento primitives, seemingly small token or primitive edits can ripple across all tabs and destabilize both visual balance and UITest assumptions.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed / available in system skill list |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `vercel-react-best-practices` | installed / partially relevant because the companion uses App Router-style route files |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser verification | `playwright-dev` | installed, but mainly relevant if S04 adds or debugs browser verification tooling rather than route code |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Bento visual direction, palette, typography, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Mobile token system and shared Bento primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Touched mobile M002 surfaces already using Bento patterns (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Sync-state content model and failure visibility surfaces (source: `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`)
- Existing mobile proof surfaces and the remaining relaunch risk (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Deterministic seeded scenarios for recall, sync states, and ambiguous matching (source: `AllMyCircles/App/UITestSeeder.swift`)
- Web Bento shell/primitives and current companion route composition (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`)
- Highest-confidence milestone continuity proof surface (source: `scripts/verify-s01-live-continuity.sh`)
