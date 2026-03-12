# S04 — Research

**Date:** 2026-03-11

## Summary

S04 directly owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and supports the milestone-close proof work for **R019 — production-ready backend continuity**, **R020 — stable full-surface verification for capture/recall/sync**, and the already-validated-but-still-assembly-sensitive **R021 — higher-quality capture review, enrichment, and draft confidence handling**. The slice is not greenfield: most of the Bento foundation and much of the touched surface refresh have already landed in code. The real remaining research need is to define the truthful completion boundary: which surfaces are authoritative, where proof is already trustworthy, and where the slice can still fail even if the UI looks polished.

The strongest recommendation is to treat S04 as **assembly work on top of existing truth surfaces**, not as a broad redesign. The shared Bento token systems already exist on iOS and web, and the mobile/web refreshed screens already largely compose against them. The slice should preserve the store-owned and read-model-owned semantics from S01-S03 — imported-source trust, match trust, merge continuity, sync attention, and live continuity errors — while closing the companion refresh and milestone-close evidence around those surfaces. The biggest execution risk is not styling quality; it is accidentally breaking proof surfaces or overstating R020 despite the still-open relaunch regression and the `-only-testing` discovery quirk.

## Recommendation

Take a **truth-surface-preserving Bento assembly** approach:

1. keep `RelationshipMemoryStore`, `CaptureFlowViewModel`, `PeopleOrganizationViewModel.PersonDetailSnapshot`, `SyncStatusViewModel`, and `web-companion/lib/data/people.ts` / `live-people.ts` as the only authority for runtime meaning
2. compose the UI strictly through the shared Bento primitives already added on both platforms
3. preserve stable accessibility identifiers and test-facing semantics while improving hierarchy, spacing, and shell consistency
4. anchor proof to the already trustworthy surfaces: `scripts/verify-s01-live-continuity.sh`, the web continuity tests, `PeopleOrganizationViewModelTests`, and `AdditionalIngestionSourcesUITests`
5. explicitly document that S04 can strengthen milestone proof presentation, but it cannot truthfully claim R020 is fully retired unless the relaunch regression and selector quirk are actually resolved by execution

Do **not** hand-roll a new visual harness, snapshot suite, or shadow data layer. The repo already has the right seams and token foundations.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx` | These already encode the approved warm-paper / graphite / evergreen / warm-support direction from `DESIGN_DIRECTION.md`; new one-off styles would fragment the visual system. |
| Premium review/detail/status composition | Existing refreshed SwiftUI screens and web route shells | The touched M002 surfaces already moved onto Bento composition; S04 should finish and verify them, not invent parallel screen architecture. |
| Continuity proof | `scripts/verify-s01-live-continuity.sh` | S01 established this as the highest-signal truthful proof surface for hosted continuity with phase-level localization. |
| Saved-detail truth | `PeopleOrganizationViewModel.PersonDetailSnapshot` and companion read-model functions like `getPersonDetail` | S03 explicitly moved detail truth to projected snapshots/read models; deriving new UI-only summaries would weaken trust and regress inspectability. |
| Live/seed web runtime selection | `web-companion/lib/data/people.ts` + `web-companion/lib/data/live-people.ts` | The runtime seam is already explicit and tested; bypassing it in pages would undercut R019 and web proof. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI token contract for canvas/elevated/subtle surfaces, ink hierarchy, evergreen/support/warm accents, and semantic status tones. It matches the palette in `DESIGN_DIRECTION.md` almost exactly.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable SwiftUI primitives for card, section, confidence badge, and field surfaces. This is the intended composition layer for touched iOS screens.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already rebuilt around a single hero plus grouped capture entry cards. Reuse this pattern for “one hero/status moment per screen.”
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — strongest S04 mobile reference because it preserves the core S02/S03 trust split: identity, encounter, import trust, match trust, diagnostics, finalize. Any restyling must preserve these sections and IDs.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — shows the intended premium list/recovery/recall hierarchy and keeps recovery and recall on real state, not decorative copy.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative mobile detail surface for circle memberships, encounter continuity, source continuity, and merge outcome visibility.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — demonstrates the correct S04 pattern for status dashboards: visual polish without hiding failure phase/code/summary/retry surfaces.
- `web-companion/app/globals.css` — mirrored Bento CSS variables and base shell/card/list/timeline primitives. This is the only sane place for cross-route visual consistency on the companion.
- `web-companion/components/bento-shell.tsx` — root app frame and hero shell. It provides the warm shell and shared topbar/navigation structure that the refreshed pages should stay inside.
- `web-companion/components/bento-primitives.tsx` — reusable web section/status/metric/list/pill/timeline primitives. These are the intended building blocks for the people, detail, and circles routes.
- `web-companion/app/(app)/people/page.tsx` — already composes sync panel, metrics, recent people, search results, and continuity notes through the Bento shell while staying on `getRecentPeople`, `getSyncPanel`, and `searchPeople`.
- `web-companion/app/(app)/people/[id]/page.tsx` — uses `getPersonDetail` and groups timeline entries without bypassing the read-model seam. Important pattern: presentation logic is allowed, truth derivation is not.
- `web-companion/app/(app)/circles/page.tsx` — keeps circles hierarchy and retry visibility on the same people data seam instead of introducing a circles-only backend path.
- `web-companion/lib/data/people.ts` — authoritative companion seed/live runtime selector and read-model boundary. S04 must leave this authoritative.
- `web-companion/lib/data/live-people.ts` — authoritative live continuity adapter with structured failure codes like `sync.live.config_missing` and `sync.live.continuity_unavailable`. Companion pages should surface its outcomes, not swallow them.
- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — already defines the honest S04 closeout posture: preserve proof surfaces, run continuity/mobile/web verification, and keep the unresolved R020 caveat explicit.

## Constraints

- **R024 is scoped to touched M002 surfaces, not the entire app.** The required touched surfaces are already clear from S04 plan/task artifacts: mobile capture/review/people/detail/circles/sync and web layout/people/detail/circles.
- **Local-first remains non-negotiable.** Nothing in S04 should make premium UI depend on backend availability; sync/live continuity are additive and inspectable, not prerequisites.
- **Do not bypass the proven hosted boundary.** S01 forward intelligence is explicit: the supported live continuity seam is still intentionally narrow around contact/source-capture continuity.
- **Do not collapse trust surfaces.** S03 made import trust and match trust separate on purpose. A prettier combined summary card would regress product trust and testability.
- **Preserve stable accessibility identifiers.** The mobile UI proof depends on IDs such as `draftMatchSectionTitle`, `draftMatchKeepSeparateAction`, `draftFinalizeButton`, `personDetailSource_*`, `syncFailureCodeLabel`, etc.
- **The web companion must stay on existing session/read-model seams.** Route code should continue using `protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getCircles`, and `getSyncPanel`.
- **Proof must remain truthful about repo reality.** `web-companion/package.json` now defines `lint`, but it is effectively a mapped continuity contract check, not a full eslint pipeline. That is acceptable if reported honestly.

## Common Pitfalls

- **Overstating R020 because screens look polished** — Avoid claiming full verification hardening unless the relaunch regression and selector quirk are actually retired in execution.
- **Introducing page-local styling hacks** — Reuse Bento tokens/primitives. Adding bespoke CSS/SwiftUI modifiers per page will make the cross-surface system drift immediately.
- **Breaking test IDs during layout changes** — The mobile proof surfaces are identifier-driven. ScrollView/card rewrites are acceptable only if identifiers stay stable.
- **Re-deriving saved detail state in views** — Use `PersonDetailSnapshot` and `getPersonDetail`; don’t recompute merge/source logic in UI code.
- **Bypassing `people.ts` for convenience in web routes** — Even a cleaner-looking route would violate the continuity seam and weaken R019 proof.
- **Trying to fix proof with snapshot tests or new fake harnesses** — S04 should close on real runtime surfaces, not on visual-only proxies.

## Open Risks

- The pre-existing ambiguous-match path remains fragile. `CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate` is still the highest-signal mobile red path mentioned in T02/T03 artifacts.
- The seeded ambiguous-match UI launch path may still fail to land directly on the expected review surface even though the underlying Bento view compiles and other import UI flows pass.
- The older S01 relaunch regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) is still an active milestone caveat and can undermine any claim that R020 is fully retired.
- The `xcodebuild -only-testing` discovery quirk can produce false confidence if a command reports green with `Executed 0 tests`.
- The companion web proof is contract-heavy and node-runner-based, not browser-E2E-heavy. Future agents can easily misread `npm run test:e2e` as meaning a separate browser harness exists when it still maps through the existing runner.

## Active Requirements This Slice Owns or Supports

### R024 — Bento-guided premium UI refresh for M002 surfaces
**Primary owner: S04**

Research implications:
- The token contract is already in place and strongly aligned with `DESIGN_DIRECTION.md`.
- The slice should measure success by coherent hierarchy, one hero/status moment per screen, calmer grouped sections, and cross-surface consistency.
- The work is implementation-constrained by existing truth surfaces and test IDs; visual polish cannot come from semantic churn.

### R019 — Production-ready backend continuity
**Support only**

Research implications:
- S04 must preserve the live/seed selection seam and keep web/mobile proof anchored to `scripts/verify-s01-live-continuity.sh` and existing web continuity tests.
- UI refresh work should not alter the supported continuity boundary or imply broader live-entity support than S01 actually proved.

### R020 — Stable full-surface verification for capture, recall, and sync
**Support only, caveat-heavy**

Research implications:
- S04 can improve milestone-close evidence packaging and preserve executing proof surfaces.
- S04 cannot by itself assume R020 is closed. The relaunch regression and selector-discovery quirk remain explicit constraints.
- If execution still depends on selector commands that return `Executed 0 tests`, the slice summary must say so plainly.

### R021 — Higher-quality capture review, enrichment, and draft confidence handling
**Support only**

Research implications:
- S04 must preserve the richer review/detail surfaces from S03: confidence, import diagnostics, match guidance, merge outcome, and multi-source continuity.
- Any visual consolidation that erases the distinction between these trust surfaces would functionally regress the already-validated requirement.

## Skill Discovery

Installed relevant skills already available in system context:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI / iOS UI refresh | `swiftui` | installed |
| Frontend visual refresh / premium UI composition | `frontend-design` | installed as `debug listing` skill set in system prompt |
| Next.js / React performance and composition discipline | `vercel-react-best-practices` | installed |

Promising non-installed skills found via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Supabase / Postgres backend patterns | `supabase/agent-skills@supabase-postgres-best-practices` | available — install with `npx skills add supabase/agent-skills@supabase-postgres-best-practices` |

Notes:
- No extra skill discovery was needed for SwiftUI/Next.js fundamentals because the repo already has installed relevant skills and S04 is mostly composition/verification, not unfamiliar framework work.
- Supabase is only tangential here unless future S04 work expands backend continuity beyond the current live read-model seam.

## Implementation Guidance for S04 Execution

1. treat `DESIGN_DIRECTION.md` as already translated into tokens; only extend tokens if a real missing primitive appears
2. finish web route polish and proof using `BentoShell` + `bento-primitives`, not inline route-local design systems
3. for mobile, prefer preserving current Bento structures and fixing proof breakage over further visual churn
4. if ambiguous-match mobile proof remains red, debug the seeded launch/runtime path first before changing store behavior or visual code
5. close the slice with a milestone summary that distinguishes:
   - what is visually refreshed and assembled
   - what is executed proof
   - what remains an explicit R020 caveat

## Sources

- Bento palette, restraint rules, and one-hero-per-screen direction are explicitly defined in `DESIGN_DIRECTION.md` (source: local repo design direction)
- The authoritative S04 scope, truthful proof boundary, and caveat language are defined in `.gsd/milestones/M002/slices/S04/S04-PLAN.md` (source: local slice plan)
- Shared SwiftUI Bento token/primitives foundation is implemented in `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` (source: local app code)
- Shared web Bento shell/token foundation is implemented in `web-companion/app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` (source: local companion code)
- Mobile touched surfaces already refreshed onto Bento composition live in `CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `CirclesHomeView.swift`, and `SyncStatusView.swift` (source: local app code)
- Companion pages already stay on the existing read-model seam in `web-companion/app/(app)/people/page.tsx`, `people/[id]/page.tsx`, and `circles/page.tsx` using `web-companion/lib/data/people.ts` / `live-people.ts` (source: local companion code)
- Highest-signal proof caveats remain the S01 relaunch regression and the `-only-testing` selector quirk, as reiterated in S01 and S03 forward intelligence plus S04 task artifacts (source: preloaded slice summaries and local S04 task summaries)
