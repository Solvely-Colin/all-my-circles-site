# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019**, **R020**, and **R021**. The codebase is already partially prepared for the Bento refresh: iOS now has a shared `BentoTheme` plus reusable `BentoCard`/`BentoSection`/`BentoFieldSurface` primitives, and the web companion already has matching `bento-shell.tsx`, `bento-primitives.tsx`, and `app/globals.css` tokenized around the same palette. That means S04 should not invent a second design system. It should consolidate and extend the existing Bento layer across the specific M002 flows that were touched in S01–S03, then prove the assembled experience using the already-truthful continuity script plus focused UI/browser verification.

The main delivery risk is not lack of styling infrastructure; it is **inconsistent adoption**. Several core M002 views already use Bento surfaces (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, and web people/circles routes), but important entry views like `QuickAddView`, `EmailSignatureImportView`, `LinkedInImportView`, and `PhoneContactImportView` still use plain `Form` sections and default styling. If S04 only polishes the already-Bento views, the milestone will not convincingly satisfy R024 because the assembled capture → review → save → sync → web continuity path will still visibly jump between old and new visual systems.

## Recommendation

Take a **token-first, flow-completion approach**:

1. **Finish the mobile Bento system adoption** across the full M002 path rather than restyling isolated screens.
   - Highest priority mobile surfaces: `QuickAddView`, `EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`, plus any remaining rough edges in `RootView` tab entry composition.
   - Preserve existing accessibility identifiers and behavioral seams while swapping layout/styling containers.

2. **Treat the web companion as already on the right path** and refine it for consistency rather than rewrite it.
   - The web already has a shared shell, tokenized CSS, and route-level Bento composition for `/people`, `/people/[id]`, and `/circles`.
   - S04 web work should focus on consistency, hierarchy tuning, and proof artifacts, not new data architecture.

3. **Use truthful proof surfaces instead of fragile selector-only xcodebuild claims**.
   - For R019 integrated continuity: keep `scripts/verify-s01-live-continuity.sh` as the authoritative backbone.
   - For R020 milestone-close proof: explicitly separate “executed integration proof” from any still-fragile `-only-testing` selector commands that can report 0 tests.
   - For R024/R021 assembled milestone proof: add browser verification against the local web app and focused iOS test/artifact checks against the refreshed screens instead of pretending the old targeted selector caveat is gone unless it is actually retired.

## Active Requirements This Slice Owns or Supports

### Owns
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: `M002/S04`
  - S04 must prove the touched mobile and web surfaces feel coherent, premium, calm, and intentionally Bento-aligned.

### Supports
- **R019 — Production-ready backend continuity**
  - S04 must preserve and re-prove live mobile/backend/web continuity while the UI is refreshed.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must be careful not to overclaim here; it should use truthful proof and explicitly account for the still-known selector fragility from S01/S03.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S03 validated the behavior. S04’s job is to present that richer trust surface coherently and consistently across the assembled flow.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile Bento palette and spacing | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already matches `DESIGN_DIRECTION.md`; avoids ad hoc per-screen colors and spacing drift. |
| Shared mobile card/section/field surfaces | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Reuse preserves consistent hierarchy, border treatment, and rounded geometry across refreshed screens. |
| Shared web Bento shell and primitives | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx` | Already powers the web routes touched by M002 and aligns with the web token layer. |
| Web design tokens and layout language | `web-companion/app/globals.css` | Tokens, surfaces, hero treatment, pills, timelines, and grids already exist; S04 should extend this, not fork it. |
| Hosted continuity proof backbone | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy executed integration proof in the repo and should anchor S04 regression proof. |

## Existing Code and Patterns

### Mobile Bento system
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
  - Canonical iOS token layer for palette, spacing, radius, confidence tones, and status tones.
  - Strongly aligned to `DESIGN_DIRECTION.md` palette choices.
  - Constraint: currently small in scope; no typography tokens beyond local `.font(...)` calls, so screen-level text hierarchy can still drift.

- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
  - Defines `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`.
  - This is the correct place to centralize any cross-screen surface refinements (border strength, emphasis gradients, shadow/material semantics).

### Mobile screens already using Bento patterns
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
  - Good reference for Bento hero + launcher grid composition.
  - Demonstrates the intended M002 capture entry hierarchy.

- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
  - Most mature M002 mobile surface.
  - Already separates import trust, match trust, diagnostics, and finalize state into discrete Bento sections/cards.
  - S04 should preserve this structure; only visual refinement and consistency should change.

- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
  - Strong reference for hero + recovery + recall + result sections.
  - Important for milestone proof because it is the People-side recovery/recall surface tied to known S01/S03 verification caveats.

- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
  - Already projects merge continuity and source truth in Bento sections.
  - This is the correct saved-memory truth surface for S04 proof, per S03 forward intelligence.

- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
  - Already Bento-based and important for R019/R020 support proof.
  - Failure visibility is structurally sound; S04 should preserve identifiers and inspectability.

### Mobile screens still visually behind
- `AllMyCircles/Features/Capture/Views/QuickAddView.swift`
  - Still uses raw `Form` / `Section` styling and default navigation pattern.
  - This is a major visual mismatch in the assembled capture path.

- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift`
  - Functional but default-form styled.
  - Should be upgraded to Bento hierarchy so imported-source entry feels part of the same flow as review.

- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift`
  - Same issue; default form breaks the premium continuity story.

- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift`
  - Same issue; permission and fixture states should map into Bento cards/panels rather than default form sections.

- `AllMyCircles/App/RootView.swift`
  - Still has bootstrap/debug-style text stacked above `CaptureHomeView` in the Capture tab.
  - This weakens the premium first impression and likely needs cleanup or environment-gated diagnostics treatment for S04.

### Web Bento system
- `web-companion/app/globals.css`
  - Central token layer for palette, type, cards, panels, pills, grids, shell, and responsive behavior.
  - Already imports at `web-companion/app/layout.tsx`, which is the correct App Router pattern.
  - Has some hover transitions, but no reduced-motion handling yet.

- `web-companion/components/bento-shell.tsx`
  - Shared app frame and hero shell.
  - Correct abstraction for cross-route consistency.

- `web-companion/components/bento-primitives.tsx`
  - Shared headers, status cards, metric cards, pills, panels, and timeline primitives.
  - S04 should keep building on these primitives instead of route-local markup drift.

### Web routes already aligned
- `web-companion/app/(app)/people/page.tsx`
  - Good assembled overview route: sync state, recent people, search results, companion surfaces.
  - Likely main web proof entrypoint for S04.

- `web-companion/app/(app)/people/[id]/page.tsx`
  - Good detail truth surface for merged history and source continuity.

- `web-companion/app/(app)/circles/page.tsx`
  - Consistent Bento shell for circles.

### Continuity and proof surfaces
- `scripts/verify-s01-live-continuity.sh`
  - Still the highest-signal truth surface for executed hosted continuity checks.
  - S04 should incorporate this into milestone proof rather than replacing it.

- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`
  - Canonical saved-memory projection for detail snapshots, source summaries, and merge outcomes.
  - Use this as the mobile proof/read-model truth surface instead of reaching into store internals.

- `web-companion/src/support/renderPeopleSyncCompanion.ts`
  - Good integration seam for web side assembled proof because it exercises the same app-facing data functions used by routes.

## Constraints

- **Local-first remains non-negotiable.** S04 cannot accidentally make visual polish depend on network state, hosted auth, or web continuity availability.
- **Do not fork the design system.** The repo already has mobile and web Bento primitives; adding a second token vocabulary or ad hoc palette would create drift immediately.
- **Preserve existing identifiers and proof hooks.** Many screens expose stable accessibility identifiers and test ids that downstream verification depends on.
- **Do not overclaim R020.** S01 and S03 both recorded that some `xcodebuild -only-testing` invocations can still succeed with `Executed 0 tests`; milestone proof must distinguish truly executed tests from selector-only green output.
- **Web proof should stay on current App Router/global CSS patterns.** `app/layout.tsx` importing `globals.css` is already correct Next.js App Router practice.

## Implementation Constraints and Research Notes

### Design-direction alignment
`DESIGN_DIRECTION.md` recommends:
- warm editorial light theme + deep evergreen accent
- graphite/emerald dark theme
- quiet hierarchy, material restraint, large calm surfaces
- avoiding neon/AI-gradient aesthetics

The current token layers already reflect this direction closely:
- iOS: `BentoTheme.Palette.*`
- web: CSS variables in `web-companion/app/globals.css`

So S04 should focus on **coverage and consistency**, not palette reinvention.

### SwiftUI guidance relevant to S04
From Apple SwiftUI docs:
- `EnvironmentValues.accessibilityReduceMotion` should be respected for motion-heavy transitions.
- If S04 adds or refines transitions, they should degrade to minimal/opacity-only behavior when Reduce Motion is enabled.

Implication for S04:
- Subtle hero/list/card transitions are acceptable, but only if motion is restrained and optionally reduced.
- Avoid adding sweeping animated layout changes across capture/review surfaces without a reduced-motion path.

### Next.js/App Router guidance relevant to S04
From Next.js docs:
- Global CSS belongs in the App Router root layout, which this repo already does in `web-companion/app/layout.tsx`.
- This means S04 can safely refine global Bento tokens and utility classes without changing route import structure.

Implication for S04:
- Prefer token/class refinement in `globals.css` and primitive components rather than route-local inline styling.

## Common Pitfalls

- **Refreshing only hero screens** — If S04 only beautifies `CaptureHomeView` and the web hero cards, the real user flow will still fall back to plain `Form` styling in import entry screens. Fix the full path.
- **Breaking test selectors while polishing** — Many current views expose explicit accessibility identifiers. Keep them stable even if hierarchy changes.
- **Creating separate mobile and web interpretations of Bento** — The token names differ by platform, but the palette/hierarchy intent is already aligned. Don’t diverge them.
- **Using animation as proof of polish** — The design direction emphasizes restraint. Motion should support hierarchy, not become the visual identity.
- **Claiming full UI-proof retirement without evidence** — If targeted iOS commands still report 0 executed tests, say so and rely on executed proof surfaces plus browser/manual artifacts instead.
- **Leaving debug/bootstrap copy visible in premium surfaces** — `RootView.swift` currently includes fixture/ui-test/reset labels directly in the capture tab content. If those remain user-visible in normal runtime, they undercut R024.

## Open Risks

- **Mobile entry-view inconsistency risk**: The remaining plain `Form` views may make the milestone feel half-refreshed even if major screens are polished.
- **Proof honesty risk**: Pressure to declare R020 closed could cause overstatement unless S04 explicitly records which commands actually executed tests.
- **Recovery-flow fragility risk**: S01’s unresolved relaunch recovery issue still intersects with People/review surfaces that S04 will touch stylistically.
- **Token drift risk**: Minor visual tweaks in multiple screens without central primitive changes could create a subtle but real Bento inconsistency.
- **Accessibility risk**: The web token layer has transitions but no visible `prefers-reduced-motion` handling yet; any additional motion should add that support.

## Suggested S04 Research-to-Execution Plan

1. **Audit the exact touched M002 flow surfaces**
   - Mobile: `CaptureHomeView` → import/quick-add entry views → `DraftReviewView` → `PeopleHomeView` recovery/recall → `PersonDetailView` → `SyncStatusView`
   - Web: `/people` → `/people/[id]` → `/circles`

2. **Centralize any token/surface refinements first**
   - Prefer edits in `BentoTheme.swift`, `BentoCard.swift`, `bento-primitives.tsx`, and `globals.css` before per-screen styling.

3. **Convert remaining plain mobile forms to Bento sections/cards**
   - Keep form semantics where useful, but make visual containment consistent.

4. **Gate or reduce diagnostic/bootstrap copy in normal premium surfaces**
   - Especially `RootView.swift` if those labels are still visible outside explicit test/debug contexts.

5. **Assemble proof around truthful surfaces**
   - `bash scripts/verify-s01-live-continuity.sh`
   - targeted mobile/UI verification that is known to execute
   - local web runtime verification with browser assertions/screenshots
   - explicit note if any selector-based commands still show 0 executed tests

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI UI refresh | `swiftui` | installed / available |
| Frontend/UI design direction | `frontend-design` | installed / available |
| Component/design-system work | `building-components` | installed / available |
| Motion review/polish | `design-motion-principles` | installed / available (audit-focused; use only if motion work expands) |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | found via `npx skills find`; not installed |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | found via `npx skills find`; not installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | found via `npx skills find`; not installed |
| Next.js general patterns | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | found via `npx skills find`; not installed |
| Design tokens | `dylanfeltus/skills@design-tokens` | found via `npx skills find`; not installed |

### Suggested install commands (do not run automatically)
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add dylanfeltus/skills@design-tokens`

## Sources

- Existing Bento design direction and palette guidance (source: `DESIGN_DIRECTION.md`)
- Existing mobile token/surface system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing mobile touched surfaces and remaining plain-form gaps (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `QuickAddView.swift`, `EmailSignatureImportView.swift`, `LinkedInImportView.swift`, `PhoneContactImportView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`, `RootView.swift`)
- Existing web shell/primitives/token layer (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/layout.tsx`)
- Existing web M002 routes already using Bento composition (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Existing truthful continuity proof script (source: `scripts/verify-s01-live-continuity.sh`)
- SwiftUI accessibility guidance for Reduce Motion (source: Apple SwiftUI docs via Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router global CSS guidance (source: Next.js docs via Context7 `/vercel/next.js`)
