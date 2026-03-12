# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the remaining active milestone-close work for **R019**, **R020**, and **R024**. In practice, that means this slice is not just a visual pass. It must assemble the already-shipped runtime seams from S01-S03 into one truthful, premium-feeling product surface across iOS and web **without breaking the proof surfaces those earlier slices established**. The strongest recommendation is to treat S04 as a composition-and-proof slice, not a styling slice: preserve the existing persisted trust and diagnostics contracts, restyle only through the shared Bento primitives, and close using the already-executing hosted continuity + targeted ingestion/detail/web verification surfaces.

The codebase already contains most of the visual system foundation S04 needs. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` now provide the warm-paper / graphite / evergreen token contract from `DESIGN_DIRECTION.md`. On web, `web-companion/app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` mirror that same hierarchy. The main execution risk is no longer “how do we style this?”; it is **accidentally weakening truth surfaces or overstating verification**. The biggest open proof risks remain the known relaunch UI regression and the Xcode selector/discovery quirk where green commands can still report `Executed 0 tests`.

## Active requirements this slice owns/supports

### R024 — Bento-guided premium UI refresh for M002 surfaces
- **Primary owner:** S04
- This slice is the milestone’s actual owner for the Bento refresh.
- Scope is explicitly cross-surface: touched mobile flows plus relevant companion web routes.
- Requirement is only satisfied if the shipped, user-facing flows visibly follow the Bento direction, not if tokens merely exist on disk.

### R019 — Production-ready backend continuity
- **Supporting slice:** S04 (primary owner was S01)
- S01 established the live continuity seam and proof command.
- S04 must assemble and re-prove that continuity in the refreshed product surfaces without regressing to seeded-only or styling-only evidence.
- Research implication: any S04 UI changes must stay on the existing `RelationshipMemoryStore` / sync / web read-model seams.

### R020 — Stable full-surface verification for capture, recall, and sync
- **Supporting slice:** S04 (primary owner was S01)
- S04 does not fully solve the old relaunch regression by assumption; it must either retire it by execution or continue stating the caveat honestly.
- Research implication: S04 should rely on executing proof surfaces already known to run truthfully, and must not treat selector-only green output as sufficient proof.

## Recommendation

Take a **preservation-first Bento assembly** approach:

1. **Reuse the shared Bento system already in the repo** rather than introducing new one-off view wrappers or page-local styling.
2. **Style around persisted truth surfaces** from S02/S03 instead of deriving new presentation-only state.
3. **Keep the web companion on existing render/data seams** (`protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getCircles`, `getSyncPanel`, `live-people`) and keep iOS on existing view-model/store projections.
4. **Close on truthful proof** using `scripts/verify-s01-live-continuity.sh`, the executing additional-ingestion/detail tests, and existing web continuity tests/lint.
5. **Explicitly retain the R020 caveat** unless the red relaunch path is directly retired under real execution.

This is the lowest-risk path because the design system primitives already exist, the touched screens already reference them, and the remaining milestone risk is mainly around verification honesty and seam preservation.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento token contract | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | They already mirror the palette and hierarchy from `DESIGN_DIRECTION.md`; new parallel tokens would drift fast. |
| Shared iOS premium card/section styling | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Gives one card, section, badge, and field-surface language across capture, people, detail, and sync. |
| Web companion framing and premium shell | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Already provide the hero, status, metric, list, pill, and timeline composition S04 needs. |
| Hosted continuity regression proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal existing integration proof; already splits mobile/web/smoke phases. |
| Saved detail truth surface for merge/source continuity | `PeopleOrganizationViewModel.PersonDetailSnapshot` as rendered by `AllMyCircles/Features/People/Views/PersonDetailView.swift` | S03 made this the authoritative saved-memory projection; re-deriving view-local summaries would risk inconsistency. |
| Imported-source and ambiguous-match trust rendering | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Already preserves separate import-trust vs match-trust sections with stable IDs used by proof surfaces. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm editorial light theme, graphite dark theme, evergreen primary accent, restrained support/warm accents, one hero area per screen, premium via spacing/material rather than loud gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI token contract. Mirrors the design-direction palette closely, including canvas/elevated/subtle surfaces and semantic status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`). S04 should compose these, not replace them.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already refreshed into Bento composition. Good pattern for “one hero + grouped entry surfaces” with stable entry accessibility identifiers.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — key proof-sensitive screen. Preserves import trust, match trust, diagnostics, and finalize sections as distinct Bento surfaces with stable IDs like `draftSourceProvenanceValue`, `draftReviewOverallConfidence`, and finalize hooks.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — shows how recall, recovery, and recent/results sections can be Bento-styled while still depending on `PeopleOrganizationViewModel` and `CaptureFlowViewModel` truth.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — primary saved-memory truth surface for S04. Merge outcome, source captures, encounter timeline, and circle memberships are all projected here and already wrapped in Bento sections/cards.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — simple pattern for calmer Bento grouping on organization surfaces.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — refresh pattern for operational state: hero + details + failure section + retry section, all driven by `SyncStatusViewModel` rather than view-local state.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — authoritative mobile sync copy/state derivation. If S04 changes sync UI wording/hierarchy, it should still project these properties instead of inventing new status logic in the view.
- `web-companion/app/globals.css` — authoritative web Bento token + shell CSS. Already includes color variables, hero shell, panels, metrics, timeline, list rows, and restrained transitions.
- `web-companion/components/bento-shell.tsx` — app frame + hero shell for companion routes. This is the route-level shell contract to preserve.
- `web-companion/components/bento-primitives.tsx` — reusable web section/status/metric/list/pill/timeline primitives.
- `web-companion/app/(app)/people/page.tsx` — reference pattern for overview composition using `getRecentPeople`, `getSyncPanel`, and `searchPeople` in parallel via `Promise.all`.
- `web-companion/app/(app)/people/[id]/page.tsx` — reference pattern for detail composition using `getPersonDetail` and grouped timeline rendering while staying on the read-model seam.
- `web-companion/app/(app)/circles/page.tsx` — reference pattern for circles hierarchy + sync status while staying on `getCircles` / `getSyncPanel`.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — lightweight semantic contract around continuity surfaces; useful for protecting preserved sync/account/detail semantics during the refresh.
- `scripts/verify-s01-live-continuity.sh` — the best assembled runtime verification surface because it runs real mobile hosted contract tests and web continuity tests by phase.

## Constraints

- **Do not bypass runtime seams.** Web routes must continue to read via `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts`; iOS surfaces must continue to project `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and `RelationshipMemoryStore` truth.
- **Do not collapse trust surfaces.** S03 explicitly separated import/extraction trust and match/merge trust; S04 must preserve that separation visually and semantically.
- **Preserve accessibility/test identifiers.** `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView` contain proof-sensitive identifiers. Restyling must not silently remove them.
- **R020 is still caveated.** The old relaunch test remains an open issue, and selector-only `xcodebuild -only-testing` can still return false confidence with `Executed 0 tests`.
- **One hero/status moment per screen.** `DESIGN_DIRECTION.md` explicitly warns against many competing highlights; the visual system should rely on hierarchy, not saturated card spam.
- **Web local verification still depends on the lightweight server.** `web-companion/server.mjs` mirrors the Bento shell for browser/UAT; if it drifts from App Router composition, local browser proof becomes misleading.
- **Use restrained motion.** Current web CSS includes small hover transitions; there is no broad motion system. S04 should avoid adding flashy animation that conflicts with the calm/product-led direction.

## Common Pitfalls

- **Using green `xcodebuild` output that executed 0 tests as proof** — Always inspect whether tests actually ran. If not, lean on the hosted continuity script and explicitly document the selector caveat.
- **Re-deriving presentation state in views/pages** — `SyncStatusViewModel`, `PersonDetailSnapshot`, and persisted draft match/import state already encode the authoritative logic. Duplicating it in UI code risks semantic drift.
- **Restyling by replacing tested hierarchy hooks** — `DraftReviewView` and detail surfaces already have stable IDs and semantic sections. Replacing those with new wrappers or different labels can weaken regression proof.
- **Adding more colored pills/cards instead of stronger hierarchy** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and toy-like card spam. Use color as emphasis, not wallpaper.
- **Letting web local server styling diverge from route composition** — because browser/UAT uses the lightweight local server, stale `server.mjs` output can make a correct route refresh look unverified or vice versa.
- **Overstating completion of R020** — S04 may materially improve milestone-close proof without actually retiring every historical UI-test caveat. The closeout language must distinguish “executing proof surfaces passed” from “all old caveats eliminated.”

## Open Risks

- The highest open milestone risk is still **verification honesty**, not design implementation difficulty. If S04 claims full UI-proof retirement while the relaunch regression or selector quirk remains, the milestone proof becomes untrustworthy.
- The lightweight local web server may lag behind the App Router composition, which would make browser/UAT evidence stale unless both stay aligned.
- Because `DraftReviewView` is now dense and proof-sensitive, visual tweaks can accidentally weaken the clarity of source trust vs match trust even if tests still pass.
- Web companion routes currently emphasize content hierarchy well, but some pages still rely heavily on pills and stacked cards; over-expansion of those patterns could drift away from the “premium, calm, intentional” direction.
- There is still a known mobile ambiguous-match / relaunch proof fragility in S04 task history. Any claim that the mobile refresh is fully proven should verify against the actual executing targeted suites, not just compile success.

## Skill Discovery

Installed skills already directly relevant:
- `frontend-design` — available; directly relevant for the Bento refresh across web/mobile-facing UI.
- `design-motion-principles` — available; relevant if motion/transition polish is added or audited.
- `swiftui` — available; directly relevant for the iOS SwiftUI surfaces.
- `vercel-react-best-practices` — available; directly relevant for the Next.js/App Router companion routes.
- `playwright-dev` — available; only secondarily relevant if local browser verification or Playwright-related proof surfaces need changes.

Promising external skills found via `npx skills find` (do not install automatically):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | found — 8.1K installs |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | found — 2.9K installs |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | found — 7.9K installs |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | found — 2.9K installs |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | found — 8K installs |
| Playwright | `microsoft/playwright-cli@playwright-cli` | found — 6K installs |

Suggested install commands if the user wants them later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Notes from installed skills

### `frontend-design`
- Strongly supports committing to a clear aesthetic direction instead of generic UI cleanup.
- For S04, that maps cleanly to the existing design direction: refined, editorial, calm, premium, and restrained rather than loud.
- Important implication: S04 should avoid default SaaS styling or excessive repeated metrics/pills.

### `vercel-react-best-practices`
- Relevant rules for S04 web routes are mostly about keeping server data fetching parallel and avoiding unnecessary client complexity.
- The current route pattern already follows a good approach by using `Promise.all` in route-level render helpers and keeping pages server-rendered/simple.
- Recommendation: preserve that pattern; do not move companion pages toward client-side fetching just to support the visual refresh.

### `design-motion-principles`
- The skill is audit-oriented and expects user confirmation before a full audit workflow, so it should not be fully invoked automatically here.
- Still useful as a reminder that, if S04 adds motion, it should bias toward subtle Jakub/Emil-style restraint for a productivity/product surface.
- Accessibility implication: any new transitions should remain mild and reduced-motion friendly.

## Sources

- Bento/premium direction, palette, hierarchy, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- SwiftUI Bento token and primitive contract (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Proof-sensitive mobile review/detail/sync surfaces (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`)
- Web Bento shell, tokens, and companion route composition (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/layout.tsx`)
- Executing continuity and contract proof surfaces (source: `scripts/verify-s01-live-continuity.sh`, `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, S01/S02/S03 summaries, and `S04-PLAN.md`)
- Skill availability and external skill discovery (source: installed skill manifests plus `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Playwright"`)
