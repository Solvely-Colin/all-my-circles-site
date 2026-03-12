# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports the remaining active milestone-close proof requirements **R019** and **R020**. The slice does not need to invent a new product surface; the repo already contains a partially established Bento system on both iOS and web. The real work is to turn that partial refresh into a coherent, milestone-level proof across the exact M002 flows touched in S01–S03: capture entry, draft review, recovered draft / people recall, person detail / merged continuity, sync status, and the web companion’s people/circles continuity surfaces.

The strongest implementation path is to **reuse and extend the existing Bento tokens and primitives instead of adding a second design layer**. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` already encode the palette, spacing, and emphasis rules from `DESIGN_DIRECTION.md`, and the main M002 mobile surfaces already use them. On web, `web-companion/app/globals.css`, `components/bento-primitives.tsx`, and `components/bento-shell.tsx` provide an equivalent shell. S04 therefore looks less like “introduce Bento” and more like “close the gaps, normalize hierarchy, and assemble truthful proof that the milestone now feels and verifies like one system.”

The main risks are not conceptual design risk but **proof integrity and cross-surface coherence**. S01 left one real iOS relaunch regression and a targeted `xcodebuild -only-testing` selector/discovery quirk. S04 must avoid claiming that green targeted selectors alone retire R020. The milestone-close proof should lean on **actually executed suites plus the already trustworthy hosted continuity script** (`scripts/verify-s01-live-continuity.sh`) and explicitly call out which mobile UI commands truthfully execute tests. Design-wise, the current mobile/web refresh is directionally aligned but still somewhat surface-by-surface; S04 should make hero hierarchy, status tones, card emphasis, and trust/attention surfaces feel intentionally shared rather than merely similar.

## Recommendation

Take a **token-and-proof-first assembly approach**:

1. **Keep the existing Bento foundation** as the only design system for S04.
2. **Audit the touched M002 surfaces** for hierarchy consistency rather than rewriting layouts wholesale.
3. **Use the existing truth surfaces** from S01–S03 for milestone proof: persisted sync diagnostics, draft match/import trust state, saved detail merge/source summaries, and the live web continuity seam.
4. **Close R024 with visible consistency**, then close S04 proof with an assembled verification story that is explicit about what executes for real and what remains fragile.

Concretely, the best execution target is:
- iOS: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, and likely the import entry screens that wrap `DraftReviewView`
- web: `app/(app)/people/page.tsx`, `app/(app)/circles/page.tsx`, shared bento shell/primitives, and companion render/test seams
- verification: `AdditionalIngestionSourcesUITests`, `ContextualRecallUITests`, `AccountSyncStatusUITests`, `CaptureReviewFlowUITests`, web companion tests, and `scripts/verify-s01-live-continuity.sh`

The slice should **not** hand-roll a separate “milestone showcase” UI disconnected from shipped product routes. The proof should come from the actual routes and views users touch.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS premium styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already mirrors `DESIGN_DIRECTION.md` palette and hierarchy; extending it keeps S04 coherent and low-risk. |
| Shared web Bento shell | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` + `app/globals.css` | Already provides the warm editorial shell, hero framing, pills, metrics, and list/panel patterns for the companion routes. |
| Milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal proof surface already established in S01; runs real mobile/web phases and reports failures separately. |
| Match / trust review truth | `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState` projected via `DraftReviewView` | S03 intentionally made persisted state authoritative; S04 should style and verify these surfaces, not recreate matching UI logic. |
| Saved merged-history proof | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView` | Already provides source continuity and merge outcome summaries intended for user-visible inspection. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual north star: warm editorial paper in light mode, graphite + muted emerald in dark mode, restrained accents, one strong hero per screen, fewer louder pills, structure over decoration.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — current iOS token source. Palette values line up closely with the design direction and already encode neutral/support/success/warning/danger semantics.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared card, section, confidence badge, and field-surface primitives. This is the pattern S04 should expand rather than introducing ad hoc `RoundedRectangle` styling per screen.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses a Bento hero plus launcher cards. Strong example of one emphasized hero and quieter entry tiles.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — critical S04 mobile proof surface. Already separates identity, encounter, import trust, match trust, diagnostics, and finalize readiness into Bento sections. Best place to finish premium hierarchy and trust-surface clarity.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already includes Bento hero, recovery section, recall field/filter chips, recent/results states. Also directly relevant to the unresolved relaunch recovery proof from S01 via `recoveredDraftRow`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — current saved-memory truth surface for encounter timeline, merge continuity, source captures, and circle memberships. S04 should use this as the premium “memory ledger” surface rather than flattening it.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already translated sync status into Bento hero/details/failure/retry sections. S04 should preserve failure visibility here and ensure it feels like part of the same system.
- `web-companion/app/globals.css` — current web token layer. Mirrors the design doc well: warm canvas/elevated/subtle surfaces, restrained green/support/warm accents, halo usage limited to shell, typographic hierarchy, cards/pills/panels/timelines.
- `web-companion/components/bento-shell.tsx` — shared app frame/topbar/hero shell for web routes. Reuse for any additional companion surface refresh work.
- `web-companion/components/bento-primitives.tsx` — shared headers, panels, pills, metric cards, list cards, status cards, timeline. S04 should extend here before styling route-local bespoke elements.
- `web-companion/app/(app)/people/page.tsx` — assembled web people overview already wired to existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams. Good example of “refresh without bypassing the real read-model seam.”
- `web-companion/app/(app)/circles/page.tsx` — similar Bento composition for circles. Preserves `protectAppRoute`, `getCircles`, and `getSyncPanel` seam.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest current mobile UI proof for S02/S03 touched capture flows; these tests execute real imported-source and ambiguous-match UI surfaces.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — includes the still-important relaunch recovery proof path. Currently the scan-relaunch test is the historical blocker called out in S01.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — verifies people recall and navigation to detail, hitting `recentPeopleSectionHeader`, `peopleRecallResultsHeader`, and person-detail encounter visibility.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — verifies Local only / Up to date / Needs attention states through the actual sync UI identifiers.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — authoritative web contract proof for companion people/detail/sync continuity on seeded seam.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative web live-path proof for hosted continuity selection and structured failure behavior.

## Constraints

- **S04 directly owns R024 but must support R019 and R020 without over-claiming proof.** The milestone cannot close on cosmetic changes alone; assembled proof must speak to real backend continuity and trustworthy execution.
- **Do not replace the existing runtime seams.** Mobile continuity is still environment-selected via `AMC_SYNC_RUNTIME` and web continuity via `live-continuity` / `AMC_WEB_CONTINUITY_RUNTIME=live`; S04 should style around them, not bypass them.
- **Local-first remains non-negotiable.** Visual refresh cannot make account-backed sync look like a prerequisite for useful capture or recovery.
- **Failure visibility is a preserved contract.** `SyncStatusViewModel.failureSummary`, `failurePhaseLabel`, `failureCodeLabel`, import diagnostics, and ambiguous match attention state must stay visible and legible.
- **The product already has a Bento token base.** New design work should extend shared primitives rather than proliferating per-view bespoke colors, radii, and shadows.
- **Targeted `xcodebuild -only-testing` remains fragile.** S01 and S03 both record that some targeted invocations can report success with `Executed 0 tests`; S04 proof must rely on commands known to execute tests for real.
- **The unresolved relaunch recovery path still matters.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is a milestone-close credibility issue because S04 is supposed to assemble the milestone proof, not ignore the standing caveat.

## Common Pitfalls

- **Treating Bento as “already done” because tokens exist** — The palette/primitives exist, but S04 still needs consistency across touched flows. Audit hero emphasis, section order, CTA tone, and quiet/supporting surfaces on each route.
- **Restyling with route-local one-offs** — If a screen needs a new pattern, add it to `BentoCard.swift` or `bento-primitives.tsx` / `globals.css` instead of duplicating pill/card/panel code.
- **Claiming R020 from green selector commands alone** — Some targeted test commands can still false-green with 0 executed. Prefer broader class-name invocations or full suites that are known to execute, plus the continuity script.
- **Weakening trust surfaces in the name of polish** — The import trust card and match trust card separation from S03 is intentional. Do not collapse them into one generic “review summary” just because it looks simpler.
- **Overusing accent color or colorful pills** — The design direction explicitly warns against AI-startup color noise. Use evergreen/warm/support as semantic accents, not as wallpaper.
- **Building milestone proof on screenshots rather than executable routes/tests** — S04 must prove shipped surfaces, not a prototype-only artifact.

## Open Risks

- The unresolved iOS relaunch recovery regression may still block a clean milestone-close story if `recoveredDraftRow` is not stable enough under real relaunch execution.
- Web/mobile Bento surfaces may drift subtly because iOS and CSS token layers are manually duplicated rather than generated from one source of truth.
- Expanding premium styling on review/detail flows could accidentally obscure diagnostics, source provenance, or merge warnings if visual hierarchy is not handled carefully.
- Milestone-close verification could still be undermined if S04 relies on selector-targeted `xcodebuild` outputs that do not truly execute tests.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed project/user skill) | available |
| Web UI design | `frontend-design` (installed skill) | available |
| Design systems / tokens | `tailwind-design-system` (installed skill; conceptually relevant even without Tailwind usage) | available |
| Motion / interaction audit | `design-motion-principles` (installed skill) | available |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discovered via `npx skills find`; not installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discovered via `npx skills find`; not installed |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | discovered via `npx skills find`; not installed |
| Design system patterns | `wshobson/agents@design-system-patterns` | discovered via `npx skills find`; not installed |
| Postgres / backend contract | `neondatabase/agent-skills@neon-postgres` | discovered via `npx skills find`; not installed |
| Supabase/Postgres practices | `supabase/agent-skills@supabase-postgres-best-practices` | discovered via `npx skills find`; not installed |

## Active Requirements This Slice Owns or Supports

- **R024 — Bento-guided premium UI refresh for M002 surfaces** (**primary owner: S04**)  
  Research target: how to make the already-touched mobile and web surfaces materially feel like one premium Bento system instead of a partial theme pass.
- **R019 — Production-ready backend continuity** (**supporting slice: S04**)  
  Research target: how S04 milestone proof should verify the refreshed surfaces still ride the real hosted continuity seam instead of regressing to seed-only assumptions.
- **R020 — Stable full-surface verification for capture, recall, and sync** (**supporting slice: S04**)  
  Research target: what verification caveats still exist, which proof surfaces are actually trustworthy, and what constraints S04 must respect when assembling milestone-close evidence.

## Implementation Implications for S04

### 1. The repo is already halfway through a Bento migration

This is not greenfield design work. Mobile capture, people, circles, person detail, and sync views already use Bento primitives. Web people/circles pages already use the Bento shell. S04 should therefore focus on:
- tightening consistency across touched flows
- removing remaining “generic default” feeling where present
- ensuring the proof story includes these real refreshed routes

### 2. The best iOS proof surfaces are user-adjacent and already instrumented

Strong identifiers already exist on key S04 paths:
- capture: `quickAddEntryLink`, `emailSignatureEntryLink`, `draftFinalizeButton`, match/trust identifiers in `DraftReviewView`
- people/recovery/recall: `recoveredDraftRow`, `peopleRecallQueryField`, `peopleRecallResultsHeader`
- sync: `syncStatusBadge`, `syncPendingCountLabel`, `syncFailurePhaseLabel`, `syncFailureCodeLabel`
- detail: `personDetailView`, `personDetailMergeOutcome`, `personDetailSourceCaptureRow_*`

That means S04 should prefer **truthful, UI-testable refinement** over visual-only changes that might destabilize identifiers.

### 3. Web companion routes are intentionally server-rendered around the current seam

`people/page.tsx` and `circles/page.tsx` are async route components that fetch from `getRecentPeople`, `getSyncPanel`, `getCircles`, and `searchPeople` after `protectAppRoute`. This follows current Next.js App Router best practice for colocated server-side data fetching and means S04 should keep visual work inside the current component shell instead of moving data ownership into client-only presentational wrappers.

### 4. The design-source SVGs provide a stronger visual benchmark than the current shipped screens in some areas

The SVGs in `screens/` point to a few still-useful guidance cues:
- one clear hero area per screen
- larger quiet blocks with stronger typography
- circles/trust/premium states expressed with restrained accent chips
- “context stays with the person” and “draft-first UX” as visual hierarchy anchors

S04 should mine these references for composition and hierarchy, not copy them literally.

### 5. The biggest milestone-proof landmine remains the relaunch test and selector reliability

S01’s forward intelligence is still the key warning: do not trust class-path-only selector commands. Milestone-close proof should combine:
- `scripts/verify-s01-live-continuity.sh`
- executing mobile UI suites known to run for capture/recall/sync/additional-ingestion
- web companion contract/live continuity tests
- explicit note of any remaining caveat if the relaunch regression is not fully retired

## Relevant Documentation Notes

- SwiftUI docs confirm `accessibilityIdentifier(_:)` is the correct modern identifier modifier for test hooks. The repo already uses it extensively; S04 should continue that pattern and avoid deprecated `accessibility(identifier:)` shapes.
- Next.js App Router guidance supports the current pattern of async server route components that fetch directly on the server. That matches the current companion route architecture and argues against unnecessary clientification of S04 web work.

## Sources

- Design direction, palette, typography, and component principles (source: `DESIGN_DIRECTION.md`)
- Existing iOS Bento token and primitive implementation (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Current touched mobile surfaces for capture, people, detail, and sync (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Current web Bento shell and route composition (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Current web continuity seam and proof surfaces (source: `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, `web-companion/lib/auth/session.ts`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`, `scripts/verify-s01-live-continuity.sh`)
- Current mobile UI proof surfaces and existing fragility (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, plus S01/S03 inlined summaries)
- Installed and discovered skill candidates (source: system `<available_skills>` plus `npx skills find "SwiftUI"`, `"Next.js"`, `"Playwright"`, `"design system"`, `"Postgres"`, `"Supabase"`)
- SwiftUI testing/accessibility identifier guidance (source: Apple SwiftUI docs via Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router server-component/data-fetching guidance (source: Next.js docs via Context7 `/vercel/next.js`)
