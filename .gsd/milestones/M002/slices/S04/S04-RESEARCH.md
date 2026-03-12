# S04 — Research

**Date:** 2026-03-12

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019** and the already-validated-but-still-fragile proof surfaces around **R021**. This slice should not invent new product behavior. Its job is to assemble the milestone into one coherent premium system across the touched iOS and web surfaces while preserving the truthful runtime seams, trust-state separation, and diagnostics established in S01-S03.

The strongest approach is to treat S04 as a **composition and proof-hardening slice**, not a visual rewrite. The design direction is already explicit: warm editorial paper in light mode, graphite/emerald restraint in dark mode, one dominant hero/status moment per screen, and premium feel coming from hierarchy, spacing, materials, and restraint rather than gradients or color noise. The implementation should therefore centralize shared Bento tokens/primitives first, then recompose the touched mobile and web screens around those primitives while keeping existing accessibility IDs, persisted truth surfaces, and continuity contracts intact.

The main execution risk is not visual implementation; it is **verification honesty**. S04 inherits two real caveats from prior slices: the unresolved relaunch regression and the `xcodebuild -only-testing` selector quirk that can report green with `Executed 0 tests`. Slice closeout must therefore stay anchored to the already-executing proof surfaces: `scripts/verify-s01-live-continuity.sh`, the executing imported-source UI/detail tests, and the web continuity contract/live tests. If mobile targeted verification stays red or ambiguous, S04 must still ship the refresh honestly and record the exact boundary instead of pretending R020 is retired.

## Recommendation

Take a **shared-system-first Bento refresh** approach:

1. Build or extend shared Bento tokens/primitives on both platforms from the existing design-direction palette.
2. Refresh only the **M002-touched** mobile and web screens named in the plan.
3. Preserve all existing truth surfaces from S01-S03:
   - imported-source diagnostics
   - match-trust vs import-trust separation
   - saved source/merge continuity projections
   - sync attention/failure/retry state
4. Keep browser/web continuity on the existing `people.ts` / `live-people.ts` seam and keep mobile views as projections of persisted/store-owned state rather than creating view-local interpretation layers.
5. Close the slice with **truthful assembled proof**, explicitly separating what is proven for R024 and continuity support from what remains open under R020.

This is the right approach because the repo already has the right architectural seams. S04 does not need a new design framework or a parallel verification harness; it needs disciplined reuse of the existing boundaries with a higher-quality visual composition layer.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface premium styling | Existing Bento direction in `DESIGN_DIRECTION.md` plus shared Bento token files/primitives | Keeps iOS and web visually aligned without ad hoc per-screen styling drift |
| Mobile truth-state rendering | `CaptureFlowViewModel`, `PeopleOrganizationViewModel.PersonDetailSnapshot`, `SyncStatusViewModel`, and store-owned diagnostics | Avoids re-deriving trust or merge state in views and preserves prior proof surfaces |
| Web continuity rendering | `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` through existing route composition | Prevents the refresh from bypassing the proven continuity seam |
| Final milestone proof | `scripts/verify-s01-live-continuity.sh` plus existing targeted mobile/web tests | Already the highest-signal truthful proof boundary in the repo |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm paper light theme, graphite/dark theme, evergreen accent, restrained support/warm tones, one premium hero area per screen, and premium feel via spacing/hierarchy rather than loud color.
- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — explicit slice boundary, touched files, proof commands, and honesty rules around the relaunch regression and selector quirk.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — codifies the design-direction palette for SwiftUI with mirrored light/dark tokens and semantic confidence/status tones.
- `web-companion/app/globals.css` — mirrored CSS token contract for the same Bento palette, shell treatment, card hierarchy, typography, and status tones on the companion web app.
- `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md` — establishes the truthful S04 proof boundary: hosted continuity script, executing imported-source UI surface, people-detail projection tests, and existing web continuity tests only.
- `.gsd/milestones/M002/slices/S04/tasks/T02-SUMMARY.md` — confirms the correct visual-system pattern: build low-level shared primitives first and migrate existing status/field components onto them without changing semantics or IDs.
- `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md` — warns that mobile Bento work can compile and still leave verification red because the real blocker is the ambiguous-match/review path, not the visual layer itself.
- `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md` — confirms the correct web pattern: preserve App Router/data seams and layer premium composition around them; local `server.mjs` may mirror the shell for truthful browser verification but must not become a new source of truth.
- `.gsd/milestones/M002/slices/S04/tasks/T05-SUMMARY.md` — defines the milestone-close truth boundary: hosted continuity and assembled web proof green; mobile ambiguous-review and historical relaunch/selector caveats still open.

## Constraints

- S04 directly owns **R024** and supports **R019** and **R021**, but it does **not** get to claim R020 closed unless the known mobile relaunch/selector issues are actually retired by execution.
- The refresh must stay attached to real product surfaces and reusable components, per M002 context and D032; no screenshot-only polish or one-off preview scaffolding.
- Mobile views must continue projecting persisted/store-owned truth from `RelationshipMemoryStore`, `CaptureFlowViewModel`, and `PeopleOrganizationViewModel` rather than introducing view-local matching, source, or continuity logic.
- Web routes must remain on the established continuity seam via `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts`; the Bento refresh cannot bypass those contracts.
- Existing accessibility identifiers and semantic hooks used by UI proof surfaces must be preserved through the visual refresh.
- The repo’s truthful proof surface for hosted continuity remains `bash scripts/verify-s01-live-continuity.sh`; S04 should treat that as authoritative before relying on noisy targeted selector output.

## Common Pitfalls

- **Confusing visual completeness with proof completeness** — A Bento refresh can look finished while the mobile proof boundary is still red. Keep the closeout language tied to executed verification, not to appearance.
- **Breaking stable UI hooks during layout recomposition** — Replacing `List` with `ScrollView`/cards is fine, but only if IDs and semantic anchors like draft trust/match/finalize hooks remain intact.
- **Collapsing trust surfaces into one “pretty” summary** — Import trust, match trust, merge continuity, and sync attention must remain separate inspectable surfaces because that separation is part of S03’s validated behavior.
- **Creating page-local web data logic during refresh** — Route modules should keep composing around the existing read-model/session seam instead of re-fetching or reshaping continuity data ad hoc.
- **Using selector-only green output as proof** — `Executed 0 tests` is not real verification in this repo. Always check whether tests actually ran.

## Open Risks

- The ambiguous-match mobile path can keep S04’s targeted mobile regression red even when the Bento implementation is correct.
- The historical `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` regression remains an open milestone caveat and can still complicate milestone-close proof language.
- Web/browser verification can drift from route truth if `server.mjs` falls behind the App Router composition, so any local verification mirror must stay deliberately aligned.
- If new Bento wrappers introduce subtle semantic or hierarchy drift, the UI may feel more premium while actually weakening inspectability or accessibility.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| Web/mobile UI refresh | `frontend-design` | installed |
| Shared component/system work | `building-components` | installed |
| SwiftUI app surfaces | `swiftui` | installed |
| React/Next performance/layout discipline | `vercel-react-best-practices` | installed |
| SwiftUI design system | `wshobson/agents@mobile-ios-design` | available |
| SwiftUI UI patterns | `dimillian/skills@swiftui-ui-patterns` | available |
| iOS HIG design | `wondelai/skills@ios-hig-design` | available |

## Sources

- Bento palette, restraint rules, typography, hero/card guidance, and “one premium hero area per screen” rule (source: `DESIGN_DIRECTION.md`)
- Slice ownership, touched files, verification list, and proof-boundary caveats (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- SwiftUI Bento token implementation already mirrors the design-direction palette and semantic tones (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- Web global CSS already mirrors the same Bento token hierarchy and shell/card primitives (source: `web-companion/app/globals.css`)
- Truthful S04 verification boundary and caveat policy (source: `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md`)
- Shared-primitives-first implementation pattern for the refresh (source: `.gsd/milestones/M002/slices/S04/tasks/T02-SUMMARY.md`)
- Mobile refresh risk is primarily verification-path fragility, not Bento compilation/layout correctness (source: `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md`)
- Web refresh must preserve route/data seams and may mirror the shell in `server.mjs` only for local verification (source: `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md`)
- Final assembled milestone proof boundary: hosted continuity/web green, mobile ambiguous-review + relaunch/selector caveats still open (source: `.gsd/milestones/M002/slices/S04/tasks/T05-SUMMARY.md`)
