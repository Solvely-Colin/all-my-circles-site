# M002 / S04 — Research

**Date:** 2026-03-12

## Summary

S04 owns the final assembly layer for M002: it must close the milestone with a coherent Bento-guided refresh across the touched mobile and web flows, while also producing truthful integrated proof that the already-built S01–S03 capabilities work together as one system. From `REQUIREMENTS.md`, the slice **owns R024** and **supports R019, R020, and R021**. That means this slice is not just visual polish. It must preserve and visibly express the real hosted continuity work from S01, the imported-source flows from S02, and the conservative matching/detail trust surfaces from S03.

The codebase is already partway through a Bento transition. On iOS, `BentoTheme.swift`, `BentoCard.swift`, and the touched views (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`) already use the new palette/tokens. On the web companion, the shared shell and primitives (`components/bento-shell.tsx`, `components/bento-primitives.tsx`, `app/globals.css`) are also in place, and the people/circles/detail routes already consume them. So S04 is likely **not** about inventing a design system from scratch; it is about tightening consistency, extending the Bento treatment to any remaining touched surfaces, and making milestone-close proof truthful about what is actually executed versus what is still selector-fragile.

The main execution risk is that the design layer looks “done” while milestone proof remains caveated. S01 and S03 both record that targeted `xcodebuild -only-testing` commands can still false-green with `Executed 0 tests`, and S01 still carries the unresolved relaunch regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`. Therefore, S04 research should steer implementation toward a **truthful assembled-proof contract** that explicitly distinguishes: (1) real executed hosted continuity proof via `scripts/verify-s01-live-continuity.sh`, (2) real executed mobile UI proof paths that still work, and (3) any remaining unresolved selector/relaunch caveat that must be retired or honestly documented.

## Recommendation

Treat S04 as a two-track slice:

1. **Bento consolidation across the actual M002 flow chain**
   - iOS: capture launcher → imported-source/scan review → people recall/result navigation → person detail/merge continuity → sync status.
   - Web: people overview → person detail → circles overview, all on the existing live/seed data seams.
   - Focus on consistency of hero hierarchy, section framing, pills/badges, spacing, and trust-state presentation instead of adding new visual motifs.

2. **Assembled milestone proof using already-authoritative seams**
   - Use `scripts/verify-s01-live-continuity.sh` as the top integration proof for hosted continuity.
   - Use the stable UI anchors already present in touched views and UITests to prove the Bento-refreshed surfaces still expose the real trust/continuity states.
   - Do not rely on class-path `-only-testing:AllMyCirclesUITests/Capture/...` commands as a primary proof surface until the 0-executed quirk is retired or replaced.

In short: **finish the design system by composition, not reinvention; finish the proof story by truthfulness, not by chasing superficially green selectors.**

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS Bento styling for cards, sections, pills, and field surfaces | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | The palette and component rules already encode the design direction from `DESIGN_DIRECTION.md`; duplicating styles per-screen will drift fast. |
| Web Bento shell and companion layout framing | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | These already wrap people/circles/detail routes in a shared hierarchy and should remain the only source of shell-level composition. |
| Hosted continuity milestone proof | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy multi-phase proof surface because it runs real mobile and web tests and reports phases separately. |
| Match/review trust state rendering | `DraftReviewView` persisted trust surfaces (`draftMatchSectionTitle`, ambiguous message, candidate cards, finalize CTA state) | S03 deliberately separated import trust from match trust. S04 should style and verify those surfaces, not collapse them back together. |
| Saved merged-history/detail truth | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView` | S03 moved truthful inspection away from raw store internals; S04 should preserve that projection boundary. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual intent: warm editorial paper in light mode, graphite/emerald in dark mode, restrained accents, one hero area per screen, and avoidance of flashy AI gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token source for palette, spacing, radii, confidence tones, and status tones; this should remain the only place tokens change.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — core iOS primitives: `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`; reuse these before adding any new wrapper types.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already expresses the Bento launcher pattern: one emphasized hero, then sectioned entry points with subtle cards. Good reference for any remaining touched capture surface cleanup.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most important mobile M002 truth surface. It already exposes separate sections for Identity, Encounter context, Capture source (import trust), Possible existing matches (match trust), Diagnostics, and Finalize with stable accessibility identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — good example of Bento composition plus recovery/recall/result sections; also owns the `recoveredDraftRow` anchor that S01 flagged as fragile after relaunch.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merged continuity, encounter timeline, source captures, and memberships in Bento sections. This is the best mobile destination surface for “assembled milestone proof.”
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — preserves failure visibility (R010 support) while already adopting Bento hero/detail/retry framing.
- `web-companion/app/(app)/people/page.tsx` — route-level example of Bento shell + metrics + list/status cards on top of the established `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — route-level example of carrying merged identity/timeline/source continuity into the Bento shell without bypassing `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — extends the same shell to circles and explicitly calls out seam preservation; good pattern for milestone-close consistency checks.
- `web-companion/app/globals.css` — already mirrors the design-direction palette in CSS custom properties and card/shell patterns. Prefer refining this file over route-local styling.
- `scripts/verify-s01-live-continuity.sh` — phase-separated continuity proof command; should likely be reused or wrapped for S04 assembled proof instead of replaced.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the still-red relaunch-recovery proof and the fixed quick-add happy path. Important because S04 must not accidentally claim proof it does not have.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — stable people/recall/result navigation proof using current accessibility identifiers.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — stable sync-state visibility proof across local-only/healthy/needs-attention scenarios.
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — useful milestone-close proof for circle/detail/timeline anchors on touched People surfaces.

## Constraints

- **S04 owns R024 and supports R019/R020/R021.** Any design work must stay attached to the real touched M002 surfaces and preserve live continuity and trust-state behavior.
- **Local-first remains non-negotiable.** S04 cannot introduce a design-only flow that assumes hosted connectivity as a prerequisite for capture or review.
- **Do not bypass proven seams.** Mobile truth remains at store/view-model boundaries; web truth remains `getRecentPeople`, `getCircles`, `getSyncPanel`, `searchPeople`, and `getPersonDetail`.
- **Hosted continuity proof is intentionally narrow.** Per S01, the proven live boundary is contact/source-capture continuity, not arbitrary new hosted entity coverage.
- **Targeted Xcode selector behavior is still unreliable.** S01/S03 both record that some `-only-testing` invocations can report success with `Executed 0 tests`.
- **One relaunch regression remains active.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` still fails because the unfinished scanned draft is not exposed through a stable relaunch recovery anchor.
- **Web companion “e2e” is node-runner based in this repo.** `web-companion/package.json` maps both `test` and `test:e2e` to `node scripts/run-tests.mjs`; do not assume browser E2E semantics.
- **Accessibility identifiers are part of the proof contract.** Apple’s SwiftUI guidance confirms `accessibilityIdentifier(_:)` is the right stable mechanism for UI tests; changing identifiers casually will break milestone proof.

## Common Pitfalls

- **Mistaking existing Bento adoption for finished consistency** — Several touched surfaces already use Bento primitives, but consistency still depends on shared hero/section/field semantics. Audit for drift in copy hierarchy, pill tone semantics, and spacing before adding new components.
- **Re-styling at the route/screen level instead of token level** — On both iOS and web there is already a token/primitives layer. Styling directly inside each page/view will create divergence between people, circles, capture, and sync.
- **Collapsing import trust and match trust into one visual area** — S03 explicitly separated these to preserve user trust and inspectability. S04 should reinforce that distinction visually, not blur it.
- **Claiming full UI-proof hardening based on targeted green selectors** — The repo still has false-green `Executed 0 tests` behavior. Proof language and commands must prioritize actually executed suites.
- **Assuming the web proof surface is browser automation** — The truthful executable web contract is node tests over the shared data/render seams, not Playwright browser proof.
- **Breaking stable accessibility anchors during visual cleanup** — `recoveredDraftRow`, `draftReviewProcessingState`, `draftMatchSectionTitle`, `peopleRecallResultsHeader`, `syncStatusBadge`, and person-detail anchors are already used by tests.
- **Overusing accent tones** — The design direction explicitly warns against too many colored pills and loud color usage. Hero emphasis should be selective.

## Open Risks

- The biggest milestone-close risk is not missing styling—it is ending S04 with a polished UI and an still-ambiguous proof story around R020.
- The recovery-row relaunch bug may require a real product/state fix, not just a selector fix, because S01 identified the root issue as unstable relaunch-state exposure.
- The mobile and web Bento layers can drift if token changes happen independently in SwiftUI and CSS without a deliberate cross-surface audit.
- If S04 adds new wrapper components on top of current Bento primitives without strong need, the design system may become duplicated before M003 expands the web workspace.

## Active Requirement Targeting

### R024 — Bento-guided premium UI refresh for M002 surfaces (owned)
Research focus for execution:
- Verify which M002-touched mobile surfaces are already Bento-themed and which still need cleanup or consistency passes.
- Verify which web routes are in the milestone-close proof path (`/people`, `/people/[id]`, `/circles`) and whether they all use the same shell/primitives/tokens.
- Ensure the design refresh is attached to real reusable primitives/tokens (`BentoTheme`, `BentoCard`, `bento-shell`, `bento-primitives`, `globals.css`) rather than ad hoc one-off styling.

### R019 — Production-ready backend continuity (supporting)
Research focus for execution:
- Preserve the environment-selected live/seed seams on both mobile and web.
- Use `scripts/verify-s01-live-continuity.sh` as the authoritative integrated proof starting point.
- Avoid making any visual change that depends on broader hosted entity support than S01 actually proved.

### R020 — Stable full-surface verification for capture, recall, and sync (supporting)
Research focus for execution:
- Prefer proof surfaces that actually execute: continuity script, real UI suites, and stable identifiers.
- Explicitly plan around the current selector-discovery quirk and unresolved relaunch regression.
- If S04 cannot retire every caveat, it must truthfully replace weak proof with stronger executed proof rather than pretending the caveat is gone.

### R021 — Higher-quality capture review, enrichment, and draft confidence handling (supporting)
Research focus for execution:
- Preserve the separate source-confidence and match-confidence sections in `DraftReviewView`.
- Keep saved merge/source continuity legible in `PersonDetailView`.
- Use design to clarify trust state, not hide uncertainty.

## Implementation Constraints from Docs / Libraries

### SwiftUI
- Apple’s SwiftUI API supports `accessibilityIdentifier(_:)` directly for test targeting; this aligns with the existing mobile proof pattern and reinforces keeping these anchors stable.
- SwiftUI semantic styles and reusable view composition are the intended way to systematize UI. That matches the existing `BentoTheme` + primitive-view approach.

### Next.js App Router
- Next.js App Router encourages shared layout composition by route segment. The current web companion already follows this pattern with shell/primitives; S04 should continue improving shared layouts/components, not scatter per-page structure.
- Route-level pages can remain mostly structural/server-rendered while shared shell/primitives carry styling consistency. That matches the current `BentoShell` model.

## Skills Discovered

Installed skills already directly relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI / iOS UI | `swiftui` | installed |
| Frontend visual systems | `frontend-design` | installed |
| Web design systems / components | `building-components` | installed |
| Motion / interaction polish | `design-motion-principles` | installed |
| React / Next.js performance/patterns | `vercel-react-best-practices` | installed |

Promising non-installed skills discovered during research (do not install automatically):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available |
| Playwright / browser testing | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available |

Suggested install commands if the user wants them later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Sources

- Design direction and token intent came from local project docs and code:
  - `DESIGN_DIRECTION.md`
  - `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
  - `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
  - `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
  - `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
  - `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
  - `AllMyCircles/Features/People/Views/PersonDetailView.swift`
  - `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
  - `web-companion/components/bento-shell.tsx`
  - `web-companion/components/bento-primitives.tsx`
  - `web-companion/app/(app)/people/page.tsx`
  - `web-companion/app/(app)/people/[id]/page.tsx`
  - `web-companion/app/(app)/circles/page.tsx`
  - `web-companion/app/globals.css`
- Proof and seam constraints came from local tests/scripts:
  - `scripts/verify-s01-live-continuity.sh`
  - `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`
  - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - `web-companion/src/__tests__/people-live-continuity.test.js`
  - `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
- SwiftUI accessibility identifier guidance (source: Apple SwiftUI docs via Context7, `accessibilityIdentifier(_:)`).
- Next.js App Router shared layout guidance (source: Next.js docs via Context7, `layout` / nested layout patterns).
