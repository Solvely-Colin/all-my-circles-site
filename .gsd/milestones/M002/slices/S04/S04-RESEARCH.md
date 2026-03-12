# S04 — Research

**Date:** 2026-03-11

## Summary

S04 is the primary slice for **R024 — Bento-guided premium UI refresh for M002 surfaces**, and it also materially supports **R019 — Production-ready backend continuity**, **R020 — Stable full-surface verification for capture, recall, and sync**, and **R021 — Higher-quality capture review, enrichment, and draft confidence handling** at the assembled milestone level. Based on the current codebase, the slice is no longer greenfield design work: a meaningful Bento token system already exists on both mobile and web, and the touched M002 surfaces are partially or substantially refreshed. The real S04 challenge is to **finish assembly, keep the design system coherent across mobile and web, and prove the milestone truthfully without masking the remaining R020 caveat**.

The strongest implementation path is to treat S04 as **design-system consolidation plus integrated proof**, not as a broad visual rewrite. Mobile already has shared `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` primitives, and the critical M002 flows already sit on them: capture home, draft review, people home, person detail, circles home, and sync status. Web already has matching CSS tokens, `BentoShell`, and primitive cards/pills/panels, plus refreshed people/circles/detail routes. That means S04 should focus on: (1) tightening consistency and any remaining mismatches across touched surfaces, (2) making the assembled milestone flows visibly premium while preserving durable diagnostics and identifiers, and (3) closing with **truthful milestone proof** that explicitly separates validated live continuity/design evidence from the still-open direct mobile UI-proof instability.

## Recommendation

Take an **assembly-first approach**:

1. **Do not invent a second Bento system.** Reuse the existing mobile `BentoTheme`/primitives and web token/primitives layer.
2. **Audit touched M002 surfaces for consistency gaps** rather than redesigning unrelated screens. The critical surfaces are:
   - Mobile: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, and any import/review states surfaced via S02/S03.
   - Web: `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, `app/(app)/circles/page.tsx`, plus the shared `BentoShell` and `bento-primitives` layer.
3. **Preserve inspection surfaces while refreshing visuals.** Accessibility identifiers, structured diagnostics, match/import trust separation, and sync failure labels are part of milestone truth; they must survive any styling changes.
4. **Treat verification as part of the product work.** S04’s proof should explicitly combine:
   - hosted continuity verification via `scripts/verify-s01-live-continuity.sh`
   - web companion contract/integration verification on refreshed routes
   - targeted mobile UI verification where it actually executes
   - a written, explicit note that R020 is still partially open if the relaunch/selector instability remains unresolved

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens | `AllMyCircles/Features/Shared/Bento/*` and `web-companion/app/globals.css` | These already encode the milestone palette, spacing, radius, and tone language from `DESIGN_DIRECTION.md`. Replacing them would create avoidable drift. |
| Mobile section/card composition | `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge` | These already structure the touched SwiftUI screens and preserve consistent hierarchy with low implementation risk. |
| Web shell/layout framing | `web-companion/components/bento-shell.tsx` and `components/bento-primitives.tsx` | These already provide the premium shell and shared primitives needed for people/circles/detail without route-level duplication. |
| Milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | This is still the most trustworthy executed integration proof in M002 because it runs real hosted continuity checks with phase-level reporting. |
| Saved-memory truth surfaces | `PeopleOrganizationViewModel.PersonDetailSnapshot` and `ContactDraft` persisted match/import state | S03 already moved the trustworthy inspection surface here; S04 should style and verify these projections rather than re-deriving state in the UI. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial light theme, graphite/dark theme, restrained evergreen accent, premium calm hierarchy, no flashy gradient-heavy AI styling.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile design tokens for palette, spacing, radii, field confidence, and status tones. This is the canonical iOS token layer.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — mobile composition primitives for hero cards, sections, confidence badges, and field surfaces. Reuse these before inventing ad hoc view styling.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already uses Bento structure and preserves the critical S03 separation between import trust, match trust, diagnostics, and finalize readiness. This is a core S04 surface.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento hero/recovery/recall/recent/results sections and retains the `recoveredDraftRow`, recall field, filter, and result identifiers that UI proof depends on.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects merged history, source continuity, memberships, and merge outcome through Bento sections; this is the canonical saved-memory proof surface for S03→S04.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already provides a Bento refresh for sync status and keeps failure phase/code/summary identifiers visible.
- `AllMyCircles/App/RootView.swift` — still frames the app as a plain `TabView` with simpler capture bootstrap chrome around `CaptureHomeView`; S04 may need to examine whether the top-level shell is visually consistent enough with the refreshed child screens.
- `web-companion/app/globals.css` — web token layer mirrors the design direction with light/dark palettes, shadow, radius, display/body fonts, and reusable structural classes.
- `web-companion/components/bento-shell.tsx` — shared hero/topbar/shell framing for web routes. This should remain the route wrapper for refreshed companion surfaces.
- `web-companion/components/bento-primitives.tsx` — shared section headers, status cards, metric cards, pills, panels, and timeline primitives. Use this to keep route-level markup simple and consistent.
- `web-companion/app/(app)/people/page.tsx` — refreshed people overview route already stays on the existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — refreshed person detail route keeps source continuity and grouped timeline visible via `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — refreshed circles route preserves the existing data/session seams while matching the new Bento shell.
- `web-companion/server.mjs` — standalone HTML server version of the Bento web companion. Important for local visual smoke verification because it duplicates route concepts and tokens rather than importing the App Router components directly.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still contains the unresolved relaunch recovery proof gap (`testFixtureScanReviewRecoversDraftStateAfterRelaunch`) and is therefore a key S04 research risk surface.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — captures the real identifiers and expected People-tab recall behavior S04 must not break while polishing layout.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — validates sync states via stable text/identifier surfaces; these must survive any visual changes.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — still the key web proof contract for synced recent people, circles, person detail, search, and failure diagnostics.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative hosted web continuity proof for the live adapter seam and structured failure behavior.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the owning slice.
  - Research focus: ensure the refresh is present on real touched surfaces, uses reusable tokens/components, and does not collapse into screenshot polish.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports milestone-close proof by validating the refreshed assembled flows still sit on the real hosted mobile/backend/web continuity seam from S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports milestone-close proof, but current evidence says it cannot assume this requirement is closed. Research must plan for explicit caveat handling if direct mobile proof remains unstable.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 supports this by ensuring the improved trust/review surfaces from S02/S03 remain clear, calm, and visibly intentional in the final assembled UI.

## Constraints

- **Do not weaken local-first architecture.** S04 consumes S01/S02/S03 seams; it should not move product truth out of `RelationshipMemoryStore`, `ContactDraft`, `PeopleOrganizationViewModel`, or the hosted continuity adapters.
- **Do not replace proven runtime seams with design-only copies.** Web pages must continue reading through `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `getPersonDetail`, `getCircles`, and `searchPeople` rather than hand-built presentation fixtures.
- **Do not hide diagnostics for the sake of polish.** Failure visibility is a validated requirement and an explicit milestone constraint. Sync failure phase/code, import diagnostics, match ambiguity messaging, and merge/source continuity must remain visible.
- **Keep accessibility identifiers stable.** SwiftUI’s `accessibilityIdentifier(_:)` remains the correct testing hook; major surface changes that rename or remove identifiers will directly damage R020 proof.
- **Scope Bento work to touched M002 surfaces.** The roadmap and decisions explicitly frame Bento refresh as milestone-attached, not a product-wide unrelated redesign.
- **Truthful proof matters more than cosmetically green output.** S01/S03 forward intelligence explicitly warns that some `xcodebuild -only-testing` invocations can report success with `Executed 0 tests`.

## Common Pitfalls

- **Mistaking existing partial Bento adoption for finished milestone proof** — The design system is already present, but S04 still needs an assembled judgment: the touched flows must feel coherent across capture, review, people detail, sync, and web companion, not merely contain tokenized colors.
- **Restyling away stable test hooks** — `recoveredDraftRow`, `draftFinalizeButton`, `peopleRecallQueryField`, `syncStatusBadge`, `syncFailureCodeLabel`, and related IDs are part of the proof contract. Keep them intact.
- **Conflating import trust and match trust in the UI** — S03 made this separation a deliberate decision (`D047`). S04 should enhance hierarchy, not recombine those concepts into one blended status block.
- **Using the standalone `server.mjs` shell as if it were the only web truth** — it is useful for smoke verification, but the authoritative route/data seams remain the App Router files and web tests.
- **Claiming R020 closure based on false-green selectors** — the research evidence still says some targeted commands may return 0 executed tests. Slice proof must distinguish “command green” from “real executed UI coverage.”
- **Broadening S04 into an app-wide redesign** — the milestone requirement is about the touched M002 surfaces. Expanding beyond those routes/screens increases risk without helping milestone closure.

## Open Risks

- **R020 is still the biggest milestone-close risk.** Evidence from S01 and S03 shows two unresolved issues: the relaunch recovery UI regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`, and the targeted `-only-testing` selector/discovery quirk that can yield misleading 0-executed success.
- **Top-level mobile shell may lag behind refreshed child surfaces.** `RootView.swift` still contains simpler bootstrap framing above refreshed screens; if visual inconsistency is noticeable, S04 may need a light shell pass rather than only per-screen tweaks.
- **Web has two presentation paths.** The App Router pages and `server.mjs` both implement Bento shells. Any token or structure change risks divergence unless both are updated deliberately or one path is clearly treated as verification-only.
- **Hero-heavy styling can overcompete with diagnostics.** The design direction explicitly prefers one premium hero area per screen and restrained color use. Over-highlighting multiple panels could make trust cues noisier rather than calmer.
- **Proof could over-index on web because it is more stable.** The milestone must remain honest about mobile proof quality; S04 cannot silently substitute web continuity proof for unresolved mobile UI reliability.

## Research Findings by Requirement

### R024 — Bento-guided premium UI refresh for M002 surfaces

Current state is stronger than the roadmap implied:
- Mobile touched surfaces already use shared Bento tokens and primitives.
- Web people, person detail, and circles routes already use a coherent Bento shell and CSS token layer.
- The design direction from `DESIGN_DIRECTION.md` is already concretely encoded in both SwiftUI and web token systems.

What still needs scrutiny in S04:
- whether the **top-level mobile app shell** feels consistent with the refreshed interior screens
- whether **capture import entry/review flows** feel equally premium, not just people/sync/detail
- whether **web parity** across routes is consistent enough for “assembled milestone proof” rather than a set of individually styled pages
- whether the final evidence includes **human-judgment-ready proof artifacts** (screenshots or route/app observations) tied to the actual touched flows

### R019 — Production-ready backend continuity

S04 does not need to invent new backend wiring. Instead it must preserve and prove the S01 live seam while refreshing the UI.

Key constraints from existing code and summaries:
- live continuity is intentionally narrow and proven on the contact/source-capture boundary
- mobile uses runtime-selected live vs fake sync via launch/env configuration
- web uses seed/live runtime selection via the people data adapter seam
- the most trustworthy regression/proof command remains `scripts/verify-s01-live-continuity.sh`

S04 should therefore treat hosted continuity as a **must-run regression and milestone evidence source**, not a subsystem to refactor.

### R020 — Stable full-surface verification for capture, recall, and sync

Research conclusion: **assume this remains partially open unless S04 explicitly fixes it.**

Evidence:
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains red according to S01 summary and is still present in the suite.
- `ContextualRecallUITests` and `AccountSyncStatusUITests` show stable current identifiers/behaviors for recall and sync.
- S03 forward intelligence explicitly warns that some targeted `xcodebuild -only-testing` commands can succeed with `Executed 0 tests`.

Implication for S04:
- if the slice does not directly fix the relaunch path and selector truth issue, the final milestone proof must explicitly say so
- if the slice attempts a fix, it should focus first on the relaunch recovery anchor (`recoveredDraftRow` / People recovery surface) rather than selector cosmetics alone

### R021 — Higher-quality capture review, enrichment, and draft confidence handling

S03 already validated the core behavior. S04’s job is to make the assembled UI preserve that clarity:
- `DraftReviewView` already separates import trust, match trust, diagnostics, and finalize state
- `PersonDetailView` already surfaces merge outcome and source continuity
- the main risk is visual flattening or over-condensing these surfaces while polishing

The correct S04 design move is **hierarchy refinement, spacing, consistency, and shell quality** — not collapsing diagnostic sections into fewer cards.

## Technology / Skill Discovery

Installed skills already directly relevant:
- `frontend-design` — available and directly relevant for premium cross-surface UI composition work
- `swiftui` — available and directly relevant for mobile SwiftUI screens and architecture-sensitive UI changes
- `vercel-react-best-practices` — available and directly relevant for React/Next-style component review on web companion surfaces
- `design-motion-principles` — available if motion/interaction review becomes part of the polish pass, though motion is secondary here
- `playwright-dev` — available, but more relevant if changing Playwright tooling itself than using browser verification

Promising non-installed skills discovered (do not install automatically):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | promising, not installed |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | promising, not installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | promising, not installed |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | promising, not installed |
| React | `google-labs-code/stitch-skills@react:components` | promising, not installed |

Recommended installed skills to use during execution:
- `frontend-design` for the actual premium Bento consistency pass
- `swiftui` for any shell/view composition changes on iOS
- `vercel-react-best-practices` for route/component discipline on the web companion

## Dependency Notes / Current Docs

### SwiftUI
Relevant doc takeaways:
- `accessibilityIdentifier(_:)` remains the correct API for stable SwiftUI testing hooks; S04 should preserve or add identifiers rather than rely on visual text only.
- `NavigationStack` state control remains the right conceptual model if S04 needs to stabilize or inspect navigation/recovery flows.

### Next.js App Router
Relevant doc takeaways:
- shared route UI should live in layouts/shell-like composition rather than duplicated per-page structure
- S04’s current use of `BentoShell` aligns with the recommended shared layout pattern and should be extended rather than bypassed

## Suggested Execution Focus for S04

1. **Audit and tighten the mobile shell**
   - Check whether `RootView`’s outer Capture tab container feels visually behind the refreshed inner screens.
   - Prefer small shell alignment changes over route rewrites.

2. **Audit touched mobile screens for consistency only**
   - `CaptureHomeView`
   - `DraftReviewView`
   - `PeopleHomeView`
   - `PersonDetailView`
   - `SyncStatusView`
   - Ensure hero usage, pill density, field surfaces, and section spacing are restrained and consistent.

3. **Audit touched web routes and shared shell**
   - `people/page.tsx`
   - `people/[id]/page.tsx`
   - `circles/page.tsx`
   - `globals.css`, `bento-shell.tsx`, `bento-primitives.tsx`
   - Reduce any route-to-route drift before adding new primitives.

4. **Keep proof surfaces stable during UI work**
   - preserve accessibility IDs and test data attributes
   - preserve existing data seams
   - keep failure/import/match diagnostics visible

5. **Close with assembled proof that is explicit about caveats**
   - run `scripts/verify-s01-live-continuity.sh`
   - run web companion tests for refreshed routes
   - run mobile UI tests that genuinely execute
   - if R020 remains unresolved, write it plainly into the slice summary/evidence instead of implying closure

## Sources

- Bento visual direction and palette/token rationale (source: local file `DESIGN_DIRECTION.md`)
- Mobile Bento token and primitive system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing refreshed mobile surfaces and stable identifiers (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, `AllMyCircles/App/RootView.swift`)
- Existing refreshed web shell, tokens, and routes (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/server.mjs`)
- Mobile proof risk surfaces (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, plus preloaded S01/S03 summaries)
- Web proof surfaces (source: `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`)
- SwiftUI documentation for accessibility identifiers and navigation state (source: Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router documentation for shared layouts/shell composition (source: Context7 `/vercel/next.js`)
- Skill discovery results from installed skills list and `npx skills find` for SwiftUI, React, Next.js, and Playwright
