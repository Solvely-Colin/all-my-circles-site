# S04: Bento refresh and assembled milestone proof — Research

**Date:** 2026-03-11

## Summary

S04 primarily owns **R024** and supports **R019** and **R020**. The codebase already contains a meaningful Bento foundation on both platforms, so this slice should not invent a new design system. Instead, execution should treat S04 as an **assembly and proof-hardening slice**: reuse the existing `BentoTheme` / `BentoCard` SwiftUI primitives and the web `bento-shell` / `bento-primitives` CSS-token stack, then finish the milestone by refreshing the remaining touched surfaces and documenting the truthful proof boundary.

The biggest delivery risk is not visual implementation complexity. The biggest risk is **claiming milestone completion more strongly than the current executable surfaces allow**. S01 and S03 both explicitly record unresolved verification fragility: the relaunch recovery regression and the Xcode `-only-testing` false-green / `Executed 0 tests` selector quirk. S04 research therefore needs to stay anchored to the already trustworthy proof surfaces: `scripts/verify-s01-live-continuity.sh`, the imported-source review/detail tests, and the web continuity contracts. The visual refresh must preserve the stable accessibility identifiers and persisted trust/diagnostic seams underneath them.

A second important constraint is that the Bento refresh has already partially landed in code. `CaptureHomeView`, `PeopleHomeView`, `DraftReviewView`, `CirclesHomeView`, `PersonDetailView`, and `SyncStatusView` all reference `BentoTheme` tokens and Bento wrappers. The web companion likewise already uses a tokenized shell, hero layout, card primitives, and warm editorial palette. That means S04 should be treated as a **consolidation / gap-check / proof-slice**, not a greenfield styling effort. Research should focus on whether the existing system is coherent across mobile and web, where the proof seams are preserved, and what caveats must remain explicit at milestone close.

## Recommendation

Take an **incremental assembly approach**:

1. **Do not hand-roll a second Bento layer.** Reuse the current shared primitives on both platforms.
2. **Treat persisted diagnostics and trust-state UI as untouchable truth surfaces.** Styling may wrap them, but must not flatten or hide them.
3. **Use S04 to verify coherence, not to broaden backend scope.** The authoritative hosted boundary is still the S01-supported contact/source-capture continuity seam.
4. **Keep milestone-close language conservative.** If mobile targeted suites still fail or report 0 executed tests, S04 must say so plainly rather than implying R020 is retired.

In practice, the strongest implementation path is:
- keep `BentoTheme.swift` as the iOS source of truth for palette, spacing, radii, and status semantics
- keep `web-companion/app/globals.css` as the web token source of truth mirroring the same palette/hierarchy
- preserve all review/detail/sync identifiers and data seams already used by S02/S03 proof
- use the hosted continuity script plus executing web/mobile regression surfaces as the final assembled milestone proof boundary

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-platform Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | The palette and hierarchy already match `DESIGN_DIRECTION.md`; replacing them would create churn and risk divergence. |
| Shared SwiftUI card/section/field hierarchy | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | These wrappers are already used across capture, people, circles, and sync flows, so they are the stable composition layer for S04. |
| Shared web app-frame and page-shell layout | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | They already provide the warm hero/card/pill/list hierarchy the route pages consume. |
| Hosted milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | This is still the highest-signal truthful proof surface because it executes real hosted mobile + web continuity phases and reports failures separately. |
| Saved merge/source continuity projection | `PeopleOrganizationViewModel.PersonDetailSnapshot` rendered by `PersonDetailView.swift` | S03 intentionally moved the truth surface out of raw store internals; S04 should style this projection, not re-derive detail state in the view. |
| Imported-source + ambiguous-match trust separation | `DraftReviewView.swift` sections for Import trust, Match trust, Diagnostics, and Finalize | This separation is a key S03 trust decision and a testability surface; collapsing it would regress both UX and proof clarity. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI token layer for warm paper / graphite / evergreen palette, status tones, confidence fills, spacing, and radii. Reuse as-is; do not fork token meanings screen-by-screen.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — good example of Bento hero + details + attention + retry composition while preserving identifiers such as `syncStatusBadge`, `syncFailureCodeLabel`, and `syncRetryButton`.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already embodies the S03 trust model with separate sections for identity, encounter context, import trust, match trust, diagnostics, and finalize readiness. S04 should preserve these sections and IDs.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — renders saved person truth through `PersonDetailSnapshot`, including merge outcome, encounter history, source captures, and membership toggles. This is the right surface for milestone-close detail proof.
- `web-companion/app/globals.css` — web token layer mirrors the design-direction palette and already includes halo backgrounds, hero cards, pills, panels, timeline styles, and responsive shell layout.
- `web-companion/components/bento-shell.tsx` — reusable app frame and hero shell pattern for all refreshed routes. Follow this instead of route-local hero markup.
- `web-companion/components/bento-primitives.tsx` — shared card/list/pill/panel/timeline primitives; route pages should compose these rather than inventing custom card markup per page.
- `web-companion/app/(app)/people/page.tsx` — good example of preserving the existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams while applying Bento composition.
- `web-companion/app/(app)/circles/page.tsx` — confirms the web refresh is supposed to stay on `protectAppRoute`, `getCircles`, and `getSyncPanel`, not bypass data seams.
- `web-companion/lib/data/people.ts` — authoritative fake/seed/live selection layer; research confirms the supported seed snapshot still carries sync failure visibility, people detail continuity, and circles hierarchy for the web proof surfaces.
- `web-companion/lib/data/live-people.ts` — authoritative structured live-read failure surface (`sync.live.config_missing`, `sync.live.fetch_failed`, etc.). S04 must not replace these with cosmetic-only errors.
- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — explicit slice contract already says S04 owns final-assembly proof and must keep the unresolved R020 caveats visible.
- `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md` — indicates the refresh is materially in place already, but also records that mobile milestone-close proof remained partial because ambiguous imported-draft / seeded ambiguous-review paths were still red.
- `.gsd/milestones/M002/slices/S04/S04-UAT.md` — currently just a doctor-generated placeholder. If S04 is being finalized for real, this needs to be replaced with actual human/UAT checks.

## Active Requirements This Slice Owns or Supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: `M002/S04`
  - Research target: confirm the touched mobile and web surfaces actually share one coherent Bento system, not ad hoc restyles.

### Supported
- **R019 — Production-ready backend continuity**
  - Support role: S04 must prove the Bento refresh did not break the already-validated hosted continuity seam.
  - Research target: keep proof anchored to `scripts/verify-s01-live-continuity.sh` and the existing live people adapter seams.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Support role: S04 must not overstate milestone proof if the remaining relaunch or targeted-selector caveats are still open.
  - Research target: identify which verification commands are truthful vs. known-fragile, and preserve all identifiers/data seams used by those tests.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 materially touches the same review/detail surfaces.
  - Research target: make sure Bento work does not collapse import trust, match trust, diagnostics, or finalize readiness into a flatter but less truthful UI.
- **R010 — Failure visibility for sync and data confidence**
  - Already validated, but S04 styling changes could accidentally weaken it.
  - Research target: verify sync failure summaries, retry counts, ambiguous-match attention states, and imported-source diagnostics remain first-class.

## Constraints

- **Do not broaden the hosted runtime claim.** S01’s proven live boundary is still intentionally narrow: contact continuity plus supported source-capture continuity. S04 should not imply full hosted coverage for circles/events/encounters as independent entities.
- **Preserve stable accessibility identifiers.** `DraftReviewView`, `PersonDetailView`, and `SyncStatusView` expose identifiers that existing tests depend on; Bento work must wrap rather than rename/remove them.
- **Do not replace durable diagnostics with styling cues.** Structured web live-continuity errors, sync failure codes, match attention states, and imported-source diagnostics remain the authoritative inspection surfaces.
- **Do not trust green `xcodebuild` output alone when it reports 0 executed tests.** S01 and S03 both recorded this as a known false-proof surface.
- **Keep the local-first boundary intact.** S04 is a design/proof assembly slice, not a reason to push runtime logic out of local/persisted seams into remote-only UI assumptions.
- **Use the existing App Router / route renderer shape on web.** The repo’s truthful web proof surfaces are node-runner tests over route/page modules, not browser-only E2E.
- **UAT artifact is currently incomplete.** `S04-UAT.md` is still placeholder content and should not be treated as a finished acceptance artifact.

## Common Pitfalls

- **Flattening trust surfaces into one “summary” hero** — Avoid combining import trust, match trust, diagnostics, and finalize readiness into one visually pretty but semantically vague block. S03 explicitly separated these for trust and proof reasons.
- **Breaking tests by renaming identifiers during styling work** — Preserve existing `accessibilityIdentifier` hooks in SwiftUI and semantic text structure / test IDs in the web routes.
- **Claiming R020 closure because some targeted commands are green** — Avoid relying on commands that report `Executed 0 tests`; use the continuity script and actually executing suites as the truthful proof boundary.
- **Re-deriving saved detail state in view code** — Use `PersonDetailSnapshot` projections rather than recomputing merge/source continuity in the UI layer.
- **Creating a separate design system for web vs iOS** — The repo already has mirrored tokens on both platforms; divergence here will undermine the “assembled milestone proof” goal.
- **Treating S04 as purely visual** — This slice is also responsible for milestone-close truthfulness. A premium surface with inaccurate proof language is a failed outcome.
- **Leaving placeholder UAT in place** — A doctor-generated placeholder is not a real human verification artifact and weakens milestone-close evidence.

## Open Risks

- The strongest remaining risk is **milestone-close proof drift**: the UI may look assembled and premium while R020 still has unresolved relaunch / ambiguous-review / selector-execution gaps.
- The mobile ambiguous-match path documented in `S04-SUMMARY.md` suggests the S03/S04 proof surface may have regressed or at least drifted from test expectations. That is a real product-proof risk, not just a cosmetic issue.
- Because S04 visual code is already present, future work may mistakenly assume the requirement is fully done. Research indicates the **design system is largely landed**, but the **truthful milestone proof is still partial**.
- The web companion is in stronger shape than the mobile proof surfaces, which creates an imbalance: there is a temptation to let passing web continuity and nice visuals overshadow still-red iOS milestone-close tests.
- If `S04-UAT.md` remains placeholder content, the human-verification part of the slice remains materially weak even if code and automated checks are acceptable.

## Skill Discovery

### Installed skills directly relevant to this slice

- **frontend-design** — already installed; directly relevant for premium UI composition and visual refinement on web surfaces.
- **swiftui** — already installed; directly relevant for Bento refresh work across SwiftUI screens.
- **vercel-react-best-practices** — already installed; relevant to the Next.js / React companion runtime and route composition.
- **design-motion-principles** — installed, but only secondarily relevant if motion/interaction polish is part of further S04 refinement.

### Additional promising skills discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Implementation Constraints for Execution

- Prefer the existing Bento token systems over further palette experimentation. `DESIGN_DIRECTION.md` is already reflected in code: warm editorial paper, restrained evergreen accent, support blue, warm ochre, limited hero emphasis.
- iOS refresh work should remain semantic-first: `SF Pro`, strong hierarchy, restrained fills, one hero card per screen, minimal multi-color iconography.
- Web refresh work should keep using the current CSS custom-property stack and App Router composition instead of introducing Tailwind, CSS-in-JS, or another parallel styling mechanism mid-slice.
- Verification should end with the already-established script/test chain plus explicit notation of remaining red paths. If visual/UAT work is performed, it should supplement rather than replace the executable proof boundary.
- Replace `.gsd/milestones/M002/slices/S04/S04-UAT.md` placeholder content before claiming slice completion.

## Suggested Research-to-Execution Checklist

1. Audit all touched mobile surfaces for identifier preservation after Bento composition.
2. Audit web routes for continued use of `protectAppRoute`, `getRecentPeople`, `getCircles`, `getSyncPanel`, and `getPersonDetail`-style seams rather than route-local fake data.
3. Re-run `scripts/verify-s01-live-continuity.sh` first whenever S04 changes touch shared data or shell code.
4. Treat any `xcodebuild` success with 0 executed tests as non-proof.
5. Confirm `DraftReviewView` still keeps:
   - Import trust
   - Match trust
   - Diagnostics
   - Finalize readiness
   as visibly separate sections.
6. Confirm `PersonDetailView` still keeps:
   - merge outcome
   - encounter history
   - source captures
   - circle membership
   in the saved-detail projection.
7. Replace placeholder UAT with actual human checks before closing the slice.

## Sources

- Bento visual direction, palette, and component rules (source: `DESIGN_DIRECTION.md`)
- Research file template and artifact shape (source: `~/.gsd/agent/extensions/gsd/templates/research.md`)
- Installed frontend-design skill guidance for distinctive but disciplined UI work (source: `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`)
- Existing SwiftUI Bento token layer and status semantics (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- Existing sync surface using Bento composition while preserving diagnostics hooks (source: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing web Bento shell/primitives and mirrored CSS-token system (sources: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- S04 slice contract and expected proof boundary (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- Current S04 closeout status and still-open mobile proof caveats (source: `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`)
- Current placeholder UAT artifact indicating incomplete human verification documentation (source: `.gsd/milestones/M002/slices/S04/S04-UAT.md`)
- Existing route/data seams and structured live-continuity failure surfaces (sources: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`)
