# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close proof and the remaining premium-design assembly work. From the preloaded roadmap/context plus current code, the slice directly owns **R024** and supports **R019**, **R020**, and **R021**. The codebase already has a meaningful Bento token/component foundation on both iOS and web, plus real S01/S02/S03 behavioral seams to style. The real risk is not “can Bento be added?” — it already has been added in several places — but whether S04 can turn those partial refreshes into a coherent, milestone-level proof across the exact touched surfaces while avoiding cosmetic churn and false-green verification.

The strongest execution path is to treat S04 as an **assembly-and-proof slice**, not a broad redesign. Reuse the existing shared Bento tokens/components (`BentoTheme`, `BentoCard`, web `bento-shell` and `bento-primitives`) and focus on the surfaces that now represent M002 truth: mobile capture/review, people/recovery/recall, person detail, sync status, plus the companion people/circles/detail routes. The biggest proof risks are still the known iOS UI-test selector/relaunch caveats from S01 and the fact that targeted `xcodebuild -only-testing` commands can still report `Executed 0 tests`. S04 should therefore close with a proof package that clearly separates: real executed integration proof, truthful UI assertions on refreshed surfaces, and any remaining selector-discovery caveat that is being retired or explicitly replaced.

## Recommendation

Take a **reuse-first Bento completion pass**:

1. **Do not invent a second design system.** Extend the existing Bento primitives and tokens where needed.
2. **Use the persisted S03 truth surfaces as the design backbone**: `DraftReviewView` import/match trust cards and `PersonDetailSnapshot`-driven saved detail sections are now the authoritative UX surfaces.
3. **Limit visual work to the milestone-touched surfaces** already in flow for M002: capture launcher/import entry, draft review, people home/recovery/recall, person detail, sync status, and web companion people/circles/detail.
4. **Make milestone proof explicit and assembled**: pair the existing `scripts/verify-s01-live-continuity.sh` integration proof with truthful mobile/web UI verification that checks the Bento-guided hierarchy is actually present on those surfaces.
5. **Avoid depending solely on fragile targeted Xcode selectors**. Prefer broader or class-name execution shapes that are known to run real tests, and document which commands actually executed tests.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile visual language | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the exact palette, spacing, radius, confidence, and status tones from `DESIGN_DIRECTION.md`. Extending it preserves coherence. |
| Shared web Bento shell/layout | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` + `web-companion/app/globals.css` | Already gives the companion routes a warm premium frame, hero treatment, pills, metrics, list cards, and timeline primitives. |
| M002 continuity proof | `scripts/verify-s01-live-continuity.sh` | This is still the highest-signal real integration proof surface across mobile/backend/web. S04 should build on it instead of replacing it. |
| Mobile review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust vs match trust with stable identifiers. S04 should style and verify this surface, not redesign the information architecture. |
| Saved merge/source inspection | `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` → `PersonDetailView.swift` | Saved-person detail now exposes truthful merge/source continuity. That is the right place to prove premium UX on real M002 data. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual brief. The shipped palette in code already matches its recommended warm-paper + evergreen + restrained support/warm accents.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile token source of truth; maps directly to the design brief’s light/dark palette, confidence bands, status tones, spacing, and radii.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable mobile shell primitives: emphasized hero cards, sections, confidence badges, and field surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important mobile M002 review surface; already structured into header, validation, identity, encounter, import trust, match trust, diagnostics, and finalize sections with stable identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — recovery/recall/recent-results shell and the recovery anchor (`recoveredDraftRow`) that also matters for the lingering S01 relaunch regression.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — premium-friendly detail screen with hero, identity, memberships, encounter timeline, merge continuity, and source continuity sections.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and a good proof surface for “failure visibility remains premium and legible.”
- `web-companion/app/globals.css` — web token layer with halo background, card hierarchy, hero styling, pills, and dark-mode equivalents; includes `prefers-color-scheme` support already.
- `web-companion/components/bento-shell.tsx` — companion frame/topbar/hero wrapper; good place to centralize any remaining shell polish.
- `web-companion/app/(app)/people/page.tsx` — assembled overview route already combining recency, search, and sync context on the existing read-model seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — assembled person detail route showing merged profile, timeline, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — supporting companion route proving the Bento system applies across multiple touched web surfaces, not just one screen.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still the authoritative home of the unresolved relaunch-draft regression; S04 must account for it in milestone proof.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — best current mobile UI proof for imported-source review, match trust UI, and finalize blockers.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — best mobile proof that refreshed recall and person-detail flows still execute end to end.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — proof surface for sync-status UI and explicit failure visibility.

## Constraints

- **S04 directly owns R024** and must visibly prove a Bento-guided premium refresh on real touched surfaces, not just document a style system.
- **S04 supports R019**, so final milestone proof must continue to exercise the real hosted continuity path rather than regressing to seed-only storytelling.
- **S04 supports R020**, but the S01 forward intelligence still applies: some targeted `xcodebuild -only-testing` shapes can succeed with `Executed 0 tests`, so proof commands must be chosen carefully.
- **S04 supports R021**, so any refresh must preserve the trust-surface separation added in S03; do not collapse import diagnostics and match diagnostics into a visually cleaner but less truthful card.
- The product remains **local-first**; premium UI work cannot make account/backend state a prerequisite for core capture or review.
- The visual direction explicitly avoids generic AI styling: no neon-green-as-brand, no loud gradients, no too-many-colored-pills, no toy-like over-rounding.
- The web companion is already using shared read-model seams (`getRecentPeople`, `getSyncPanel`, `getPersonDetail`, `getCircles`); S04 should not bypass these for styling convenience.

## Common Pitfalls

- **Treating S04 like a blank-slate redesign** — Avoid this by extending the existing Bento tokens/primitives instead of replacing them screen-by-screen.
- **Polishing only hero cards while leaving truth sections uneven** — The milestone is judged on assembled flows, so the review/detail/status content sections matter as much as the hero treatment.
- **Breaking stable UI-test identifiers during restyling** — `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView` already expose identifiers used by tests. Preserve them.
- **Relying on false-green targeted Xcode selectors** — Use proof commands that are known to execute real tests, and explicitly note where executed tests came from.
- **Collapsing S03’s separate trust surfaces for aesthetics** — Keep “Import trust” and “Match trust” distinct; that separation is a validated product trust decision, not incidental layout.
- **Overusing colored pills/cards** — The design brief specifically warns against too many colored pills and oversaturated fills. Use one strong hero, then quieter structural surfaces.
- **Web-only polish without mobile parity** — R024 is for M002 surfaces across both mobile and relevant web routes; the milestone proof must feel coherent cross-surface.

## Open Risks

- The remaining `testFixtureScanReviewRecoversDraftStateAfterRelaunch` regression may still block any claim that the broad mobile proof caveat is fully retired unless S04 either fixes it or replaces it with stronger truthful proof.
- The current Bento system is coherent but still somewhat surface-specific; if S04 needs more component variety, the risk is ad hoc one-off styling instead of extending shared primitives.
- The web companion already has a premium shell, but it may still feel more “dashboard assembled from cards” than truly matched to mobile hierarchy unless spacing, hero density, and detail rhythm are reviewed together.
- Because the route/page data is still heavily seeded in local web views for some proofs, S04 must be careful to distinguish **design proof on touched surfaces** from **live-continuity proof** and show both.

## Active Requirements This Slice Owns or Supports

| Requirement | Relationship to S04 | Research Notes |
|------------|---------------------|----------------|
| R024 — Bento-guided premium UI refresh for M002 surfaces | **Primary owner** | Must prove the touched mobile and web surfaces visibly follow the Bento direction and feel materially more premium than M001. |
| R019 — Production-ready backend continuity | Supporting | Final assembled proof should still include the real hosted continuity script and any refreshed UI around sync/continuity surfaces. |
| R020 — Stable full-surface verification for capture, recall, and sync | Supporting | Need truthful proof strategy that avoids 0-executed selector traps and addresses or explicitly replaces the S01 relaunch caveat. |
| R021 — Higher-quality capture review, enrichment, and draft confidence handling | Supporting | S04 should preserve and present S03’s richer trust cues more cohesively, not alter their semantics. |

## Skills Discovered

### Installed / already available

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend visual refinement | `frontend-design` | installed |
| Motion review | `design-motion-principles` | installed |
| Design systems / Tailwind-style token thinking | `tailwind-design-system` | installed |
| React / Next.js performance patterns | `vercel-react-best-practices` | installed |
| UI component architecture | `building-components` | installed |

### Promising not-installed skills

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js best practices | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright/browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Design systems | `wshobson/agents@design-system-patterns` | available — `npx skills add wshobson/agents@design-system-patterns` |

## Technology Notes

- **SwiftUI** is the primary mobile UI layer. The repo already has an internal Bento design system; S04 is more about consistent composition than new framework research.
- **Next.js App Router / React server components** power the web companion. Current routes are simple server-rendered pages over shared data seams; any refresh should preserve that simplicity.
- **XCTest / XCUITest** remain the mobile proof surface for capture, recall, and sync. This is a major slice risk because selector-discovery quirks are still present.
- **Node-based test execution in the web companion** is still the truthful proof surface in this repo, even where command names imply e2e.

## Suggested S04 Proof Shape

1. **Integration proof**
   - Keep `bash scripts/verify-s01-live-continuity.sh` in the final verification list.
2. **Mobile UI proof on refreshed surfaces**
   - Re-run truthful capture/import review UI tests (`AdditionalIngestionSourcesUITests`).
   - Re-run recall/detail UI tests (`ContextualRecallUITests`).
   - Re-run sync UI tests (`AccountSyncStatusUITests`).
   - If S04 touches relaunch/recovery, explicitly run `CaptureReviewFlowUITests` with a command shape known to execute real tests and report whether the relaunch case is fixed.
3. **Web route proof**
   - Re-run companion route tests around people/circles/detail/live continuity.
   - If a local dev server is used for visual verification, use browser assertions to confirm the Bento shell, sync state, and detail continuity are present on actual pages.
4. **Design proof**
   - Capture before/after or artifact-based evidence tying the refreshed surfaces back to the Bento design brief and shared token/component usage.

## Sources

- Milestone roadmap/context/requirements and S01–S03 summaries (preloaded in task context)
- `DESIGN_DIRECTION.md`
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/globals.css`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `scripts/verify-s01-live-continuity.sh`
- Skill discovery via `npx skills find "SwiftUI"`, `"Next.js"`, `"Playwright"`, and `"design system"`
