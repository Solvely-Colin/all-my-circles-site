# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** and supports closeout proof for **R019**, **R020**, and the already-validated **R021** trust/review surfaces. The repo is already partway through a Bento refresh on both iOS and web: shared Bento tokens/primitives exist, major mobile surfaces (`CaptureHomeView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, `DraftReviewView`) already use them, and the web companion already has a Bento shell plus card/pill/panel primitives. The real S04 work is therefore **not inventing a design system from scratch**. It is finishing the refresh coherently across the assembled M002 path and proving that the refreshed path is the same path backed by the live continuity/runtime seams from S01 and the trust/match/detail seams from S02/S03.

The biggest milestone risk is not raw styling effort. It is that S04 could close cosmetically while leaving the proof story fuzzy: targeted `xcodebuild -only-testing` still has the known false-green/0-executed selector quirk, and S01 still carries the unresolved capture relaunch regression. That means S04 research should bias toward: (1) using the already-shipped stable identifiers and persisted truth surfaces for verification, (2) styling only the touched, real user flows instead of screenshot polish, and (3) producing milestone-close proof that clearly separates **executed trustworthy coverage** from **known selector limitations**.

## Recommendation

Take a **finish-and-consolidate** approach:

1. **Reuse the existing Bento primitives and token vocabulary** on both platforms instead of creating a second visual layer.
2. **Target the real assembled M002 path**: capture launcher/import entry → draft review with import trust + match trust → saved person detail/merge continuity → sync status → web people overview/detail continuity surfaces.
3. **Close the design requirement through consistency**, not novelty: the mobile and web surfaces should share tone mapping, spacing rhythm, badge semantics, section hierarchy, and trust-state presentation.
4. **Close proof truthfully** by leaning on the strongest executed surfaces already in the repo:
   - `scripts/verify-s01-live-continuity.sh` for live continuity
   - real mobile UI tests that already execute (`AdditionalIngestionSourcesUITests`, seeded sync UI checks, recall UI checks when they actually execute)
   - web node tests on the continuity/read-model seams
5. Treat the unresolved iOS selector/discovery quirk and relaunch regression as milestone-close risks to retire or explicitly truthfully replace; do not hide them behind targeted commands that can report success with 0 executed tests.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already defines palette, spacing, radius, confidence tones, status tones, section cards, and field surfaces used by M002 screens. |
| Shared web Bento shell | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` + `app/globals.css` | Already provides app frame, hero shell, cards, pills, panels, list cards, timelines, and the matching warm visual language. |
| Trust-state rendering for review | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Already separates import trust from match trust with stable IDs and tone mapping; S04 should refine, not replace, this structure. |
| Saved-memory truth surfaces | `PeopleOrganizationViewModel.PersonDetailSnapshot` consumers in `PersonDetailView.swift` and web detail page | Already projects merge outcome and source continuity; styling should stay attached to these real persisted seams. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | Strongest executed integration proof in the milestone and the most trustworthy regression signal from prior slices. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative iOS token set: canvas/elevated/subtle surfaces, semantic status colors, spacing, radius, and confidence tones. Reuse this instead of sprinkling literal colors across S04 surfaces.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS card/section/field/badge primitives. S04 should extend within this layer if new wrappers are needed.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bentofied launcher with hero card, entry grids, and unfinished-draft summary. Good template for any remaining touched capture entry surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most important mobile M002 review screen. It already encodes the correct trust hierarchy: header → validation → identity → encounter → import trust → match trust → diagnostics → finalize. Preserve this information architecture.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento sections for recovery, recall, recent people, and results. Important because S01’s unresolved relaunch regression depends on the recovery row (`recoveredDraftRow`) being a stable anchor.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already exposes merge continuity and source captures with stable IDs. This is the best mobile proof surface for S03→S04 assembly.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already refreshed with Bento hierarchy and stable sync diagnostics IDs. This is the mobile face of R019/R010 support during S04 proof.
- `web-companion/components/bento-shell.tsx` — app-wide web frame with halo/background/topbar navigation. Use as the shell for all S04-touched companion routes.
- `web-companion/components/bento-primitives.tsx` — small, reusable primitive library for headers/status cards/metrics/list cards/pills/panels/timeline. Avoid route-local card variants unless a gap is proven.
- `web-companion/app/globals.css` — authoritative web token layer. It already mirrors the warm palette and card geometry of the iOS Bento system.
- `web-companion/app/(app)/people/page.tsx` — existing Bento people overview wired to `getRecentPeople`, `getSyncPanel`, and `searchPeople`. This is the clearest web surface to polish and verify for continuity.
- `web-companion/app/(app)/people/[id]/page.tsx` — existing Bento detail route showing merged profile, encounter continuity, and source continuity on the read-model seam.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest current mobile UI proof for M002 capture/import/review/match surfaces with real identifiers.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — stable seeded sync-status proof surface for the mobile Bento sync screen.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — recall/detail proof surface, but still affected by the broader selector/discovery fragility called out by S01/S03.
- `scripts/verify-s01-live-continuity.sh` — phase-separated live continuity proof entrypoint; should remain part of milestone-close assembled verification.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Scope should include the actual M002 touched surfaces, not a broad app-wide redesign.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must prove the refreshed mobile/web surfaces still ride the real hosted continuity seam from S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must either retire the remaining caveats or close the milestone with stronger truthful proof that does not depend on broken selector assumptions.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 should preserve and highlight these trust surfaces visually rather than flattening them.

## Constraints

- The product remains **local-first**. S04 cannot visually imply that account/backend access is required before useful capture.
- S01’s proven hosted continuity boundary is intentionally **narrow**: contact continuity plus supported source-capture continuity, not a blanket guarantee over all entities.
- The M002 review flow already depends on **separate trust surfaces** for import trust vs match trust (Decision D047). S04 should not collapse them into one generic card just for aesthetics.
- The People recovery row is a real proof dependency for the unresolved relaunch issue. Styling changes must preserve the stable recovery affordance and identifier (`recoveredDraftRow`).
- UI verification cannot rely on class-path `-only-testing` selectors that may report `Executed 0 tests` on this setup.
- Web companion pages are App Router pages rendered through existing data seams; S04 should not introduce a route-local data model that bypasses `getRecentPeople`, `getSyncPanel`, `searchPeople`, or `getPersonDetail`.
- Global web styling already lives in `web-companion/app/globals.css`; per Next.js App Router guidance, truly global styles should stay there, while route-specific complexity should remain structurally small.

## Common Pitfalls

- **Cosmetic churn without system reuse** — Avoid route-local one-off styling. Extend `BentoTheme`, `BentoCard`, `bento-primitives`, and `globals.css` token classes instead.
- **Collapsing trust states for visual simplicity** — Do not merge import diagnostics and ambiguous-match guidance into one undifferentiated panel. S03 established that they are separate trust surfaces for both UX and testability.
- **Breaking UI proof hooks during polish** — Stable accessibility identifiers and `data-testid`-style hooks are part of the proof surface. Use `accessibilityIdentifier(_:)` on SwiftUI views and keep existing IDs intact when refactoring layout.
- **Over-claiming verification** — A green targeted `xcodebuild -only-testing` line is not enough if it executed 0 tests. S04 proof must explicitly distinguish real executed coverage from selector quirks.
- **Styling against fake product seams** — Web/mobile polish should stay attached to the actual live/seed-selectable continuity seams, not mock-only demo data created just for screenshots.
- **Introducing a second token vocabulary** — The iOS and web sides already have aligned warm/calm token systems. New names and ad hoc colors would increase drift instead of reducing it.

## Open Risks

- The unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` failure from S01 can still undercut milestone-close R020 proof if S04 does not either fix it or replace it with stronger truthful coverage.
- The targeted `xcodebuild -only-testing` discovery quirk remains a milestone-level risk because it can make proof look greener than it is.
- The current Bento system is coherent but still relatively primitive. If S04 touches too many surfaces, the refresh could spread thinly rather than making the M002 path feel materially premium.
- The web companion is visually warm already, but the current pages are still somewhat descriptive about seams/contracts. S04 should improve polish without turning the web into documentation about itself.
- If mobile and web tone mapping drift (e.g. warning/success/support semantics), users may see the same continuity/trust state rendered differently across surfaces.

## Implementation Notes for S04

### Best candidate surfaces to finish
1. **Mobile capture launcher** — already refreshed; likely needs consistency polish only.
2. **Mobile draft review** — highest-value S04 surface because it assembles S02 + S03 capabilities and trust presentation.
3. **Mobile person detail** — key proof surface for merge continuity and saved-source richness.
4. **Mobile sync status** — key supporting surface for visible continuity/failure state.
5. **Web people overview** — strongest web companion milestone overview surface.
6. **Web person detail** — strongest web proof surface for saved merged/source continuity.
7. **Optionally circles web page** — if needed to maintain shell consistency, but not at the expense of the core M002 proof path.

### Specific code-level opportunities
- Extract additional iOS primitives only if repetition is obvious across `CaptureHomeView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, and `DraftReviewView`.
- Preserve current status-tone semantics:
  - active/support for connected/live/working states
  - success for healthy/proven/high-confidence states
  - warning for ambiguity/attention-needed review
  - danger for failure/blocking states
- Consider adding minor typographic hierarchy or badge/hero refinements, but do not destabilize identifiers or section order in the UI-test-heavy views.
- On web, prefer improving composition within `BentoShell`, `BentoPanel`, `BentoListCard`, and `BentoTimeline` before adding new primitive types.

## Verification and Proof Guidance

Use a milestone-close proof stack that is honest about signal strength:

### Highest-trust executed proof
- `bash scripts/verify-s01-live-continuity.sh`
  - proves live mobile/backend/web continuity on the supported seam
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
  - strongest executed mobile review/import/match UI proof surface for M002
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
  - stable mobile sync diagnostics UI proof surface
- `cd web-companion && npm test -- --runInBand people-sync-continuity people-live-continuity`
  - strongest web continuity/read-model regression path already established by S01

### Useful but caveat-prone proof
- `ContextualRecallUITests` targeted runs, if they truly execute tests in the current environment
- broader `AllMyCirclesUITests` runs, if S04 attempts to retire the remaining relaunch regression

### What proof should explicitly say
- Which commands executed real tests
- Which commands are still subject to the known selector/discovery quirk
- Whether the relaunch recovery regression was actually fixed, remained open, or was replaced by stronger truthful proof

## Skill Discovery

Directly relevant technologies for this slice are **SwiftUI**, **Next.js App Router**, and **design tokens / component systems**.

### Installed or already-available skills from system context
- **SwiftUI** — installed skill: `swiftui` (available locally)
- **Frontend design** — installed skill: `frontend-design` (available locally)
- **Building components / design systems** — installed skill: `building-components` (available locally)
- **Vercel React / Next.js best practices** — installed skill: `vercel-react-best-practices` (available locally)

### Promising external skills discovered (not installed)
- SwiftUI: `avdlee/swiftui-agent-skill@swiftui-expert-skill` — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- SwiftUI: `twostraws/swiftui-agent-skill@swiftui-pro` — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- Next.js: `wshobson/agents@nextjs-app-router-patterns` — install with `npx skills add wshobson/agents@nextjs-app-router-patterns`
- Next.js: `sickn33/antigravity-awesome-skills@nextjs-best-practices` — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`
- Design tokens: `dylanfeltus/skills@design-tokens` — install with `npx skills add dylanfeltus/skills@design-tokens`

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | local `swiftui` skill | installed / available |
| Web visual refresh | local `frontend-design` skill | installed / available |
| Components / design system | local `building-components` skill | installed / available |
| Next.js / React performance patterns | local `vercel-react-best-practices` skill | installed / available |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discovered, not installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discovered, not installed |
| Design tokens | `dylanfeltus/skills@design-tokens` | discovered, not installed |

## Source Notes from Docs

- SwiftUI docs confirm using **`accessibilityIdentifier(_:)`** as the modern testing hook rather than the deprecated `accessibility(identifier:)`. This matters because S04 polishing must preserve or add identifiers without regressing UI testability.
- Next.js App Router docs reinforce that **global CSS belongs in the root layout import path** and remains application-wide; that matches the repo’s existing `app/layout.tsx` + `app/globals.css` pattern and argues against scattering global visual tokens elsewhere.

## Sources

- Bento research template and output structure (source: `~/.gsd/agent/extensions/gsd/templates/research.md`)
- Local frontend design guidance emphasizing bold, intentional UI direction (source: `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`)
- Local building-components guidance for token reuse, accessibility, and composable primitives (source: `/Users/solvely/.agents/skills/building-components/SKILL.md`)
- iOS Bento token system and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Core mobile M002 surfaces (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Core web Bento shell and route surfaces (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`)
- Current milestone proof surfaces (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, `scripts/verify-s01-live-continuity.sh`)
- SwiftUI accessibility identifier guidance (source: Apple SwiftUI docs via Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router global CSS/layout guidance (source: Next.js docs via Context7 `/vercel/next.js`)
