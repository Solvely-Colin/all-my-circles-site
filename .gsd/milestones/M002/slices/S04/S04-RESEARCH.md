# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024 directly** and materially supports the still-active proof gap on **R019** and **R020**. The repo is already partially refreshed with a real Bento token system and multiple touched surfaces on both iOS and web, but the milestone context makes clear that S04 is not just “more styling.” It must prove that the assembled M002 product feels coherent across capture, review, people detail, sync, and companion surfaces **and** that the final proof is truthful about the remaining verification caveats inherited from S01/S03.

The strongest approach is to treat S04 as two linked tracks: **(1) design-system consolidation around the existing Bento primitives and touched flows, and (2) assembled milestone proof that explicitly distinguishes real executed integration proof from still-fragile targeted UI selectors.** The codebase already has the right raw materials: `BentoTheme` and shared SwiftUI primitives on mobile, shared shell/primitives/tokens on web, and real flow surfaces for capture/import review, people home/detail, sync status, and web people/circles/detail routes. What is still risky is inconsistency, over-restyling, and pretending R020 is fully closed when the Xcode `-only-testing` selector/discovery quirk and scan-draft relaunch regression are still documented as real.

## Recommendation

Take S04 as a **coherence-and-proof slice**, not a greenfield redesign.

1. **Reuse and tighten the existing Bento system** instead of inventing a second styling layer.
   - Mobile already uses `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and confidence/status tones.
   - Web already mirrors the same palette and shell structure in `globals.css`, `bento-shell.tsx`, and `bento-primitives.tsx`.
2. **Focus on the M002-touched user journeys**, not broad visual churn.
   - iOS capture launcher/import/review flows
   - iOS people home/recovery/recall/detail
   - iOS sync status
   - web people overview/detail/circles companion routes
3. **Preserve inspectable truth surfaces while refreshing visuals.** The imported-source trust card, match-trust card, merge outcome summary, source continuity rows, and sync failure details are product trust surfaces, not decorative copy.
4. **Close the milestone with honest assembled proof.** Prefer one durable integrated proof path built around `scripts/verify-s01-live-continuity.sh` plus real executed iOS/web/UI checks on the refreshed surfaces. If targeted Xcode selectors still return `Executed 0 tests`, S04 should explicitly replace them with truthful command shapes or record the caveat in milestone-close evidence instead of masking it.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Mobile Bento styling | `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge` | The palette, spacing, status tones, and card semantics already encode the design direction from `DESIGN_DIRECTION.md`. Reusing them keeps touched surfaces coherent and avoids drift. |
| Web Bento styling | `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx` | The web companion already mirrors the same warm-paper / evergreen / support / warm token system. Extending this is much safer than page-specific CSS. |
| Milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | S01/S03 both call this the most trustworthy executed integration proof because it runs real mobile and web continuity checks with phase-level visibility. |
| Review trust presentation | `DraftReviewView` separate “Import trust” and “Match trust” sections | S03 deliberately separated source uncertainty from duplicate-match uncertainty. S04 should style and verify these surfaces, not collapse them. |
| Saved continuity inspection | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView` and web detail page | The saved-memory truth surface already exists and is designed for visual inspection without store spelunking. |
| Sync attention-state UI | `SyncStatusViewModel` + `SyncStatusView` and web `syncPanel` read-model | Failure visibility is a product requirement. Existing sync surfaces already expose the diagnostics S04 must preserve visually. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — the authoritative mobile token map. It already matches `DESIGN_DIRECTION.md` almost exactly: warm paper canvas, elevated/subtle neutrals, evergreen primary accent, muted support blue, warm ochre, and semantic success/warning/danger colors in both light and dark mode.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — the core mobile component pattern. One emphasized hero card per screen plus quieter section/field surfaces follows the design direction’s “one premium hero area per screen” rule.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already a Bento-styled launcher for all M002 capture inputs, including email signature, LinkedIn, phone contacts, business card, and event badge. S04 should treat this as a primary proof surface for R024 because it assembles M001 + S02 capture entrypoints in one place.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most important mobile review surface for M002. It contains the assembled trust model: processing state, validation, identity fields, encounter blockers, imported-source provenance/confidence/diagnostics, match candidates, ambiguous review guidance, workflow diagnostics, and finalize CTA state. This is the highest-value mobile Bento proof surface.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento hierarchy for recovery, recall, recent people, and recall results. It is also directly relevant to the unresolved relaunch regression because the recovery row (`recoveredDraftRow`) is the user-facing re-entry point for unfinished drafts.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — strong S03 carry-forward surface that exposes merged-history truth, source continuity, encounter timeline, and membership toggles. S04 should ensure this feels premium without reducing the legibility of those diagnostics.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — existing Bento sync surface with hero, details, failure summary, and retry card. This is important because S04 supports R019/R020 by keeping real continuity/failure state inspectable as part of the premium refresh.
- `web-companion/components/bento-shell.tsx` — shared app frame and shell for companion routes. The halo, editorial display typography, and restrained top bar already encode the intended Bento atmosphere.
- `web-companion/components/bento-primitives.tsx` — shared web panel/list/pill/status/timeline primitives. These should remain the only styling vocabulary for touched companion routes.
- `web-companion/app/globals.css` — authoritative web tokens and layout rules. The variables mirror `BentoTheme` and `DESIGN_DIRECTION.md`, which is a major asset for S04 because it means cross-surface visual coherence is already feasible without translation work.
- `web-companion/app/(app)/people/page.tsx` — web people overview route using the read-model seam and Bento shell. It assembles recency, search, sync visibility, and cross-route navigation into one page and is a natural milestone-proof surface.
- `web-companion/app/(app)/people/[id]/page.tsx` — web person detail route already visualizes merged identity, timeline continuity, source captures, and circle presence. This is the best web analog to iOS `PersonDetailView`.
- `web-companion/app/(app)/circles/page.tsx` — web circles route that already shares the Bento shell and sync status context; useful for proving touched surfaces remain coherent across routes.
- `DESIGN_DIRECTION.md` — still the authoritative non-code design contract. Importantly, the current implementation mostly follows it already: restrained neutrals, one deep accent, one warm support color, minimal blue usage, quiet typography, semantic hierarchy, and avoidance of flashy AI gradients.

## Constraints

- **S04 directly owns R024.** This slice must prove the M002-touched mobile and web surfaces visibly follow the Bento direction, not just claim token files exist.
- **S04 supports active R019 and R020.** It cannot close the milestone with visual polish alone; final proof must include live continuity and truthful verification status.
- **Do not overstate UI-test health.** S01 and S03 both explicitly record that targeted `xcodebuild -only-testing` can still report success with `Executed 0 tests`, and S01 still documents a real relaunch regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`.
- **Local-first trust boundaries stay intact.** The milestone context forbids making backend availability a prerequisite for first useful capture, so any S04 proof or refresh must keep offline/recovery/attention-state surfaces legible.
- **Design refresh must stay attached to real product surfaces.** `DESIGN_DIRECTION.md` and milestone context both reject screenshot-only polish or cosmetic churn detached from reusable components.
- **Imported-source and match trust remain separate.** S03 made this an explicit UX decision. S04 should not collapse them into one generic review box for visual neatness.
- **Web companion remains seam-bound.** The web routes still read through the existing people/circles/detail/sync panel contracts. S04 should refresh within those seams rather than inventing a new dashboard data layer.

## Common Pitfalls

- **Mistaking “already Bento-ish” for milestone complete.** The repo already has substantial Bento work, but S04 still needs assembled evidence across the full touched journey, not just proof that token files exist.
- **Breaking trust surfaces in pursuit of cleanliness.** `DraftReviewView` is intentionally dense because it exposes confidence, blockers, provenance, matching, and finalize readiness. Simplifying it by hiding diagnostics would damage R010/R021 behavior even if it looks cleaner.
- **Creating mobile/web token drift.** The current SwiftUI and web tokens are closely aligned. Ad hoc palette or spacing changes on one side would make S04 weaker, not stronger.
- **Using too many colorful pills/cards.** `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and toy-like cards. The existing pattern of one hero plus quieter sections should be preserved.
- **Replacing truthful proof with false-green targeted selectors.** Because `-only-testing` can still succeed with `Executed 0 tests`, S04 proof should call out actual executed surfaces and use broader/class-level commands when needed.
- **Ignoring the People recovery surface.** The unresolved relaunch regression lives exactly where the assembled milestone needs trust: resume an unfinished draft after restart. S04 should treat `PeopleHomeView` recovery as both a UX and proof-critical surface.
- **Over-indexing on static web screenshots.** This milestone needs proof of live continuity, sync visibility, imported-source review quality, and merged-memory detail—not just attractive browser pages.

## Open Risks

- The biggest milestone-close risk is **proof honesty**, not raw styling: if S04 claims R020 is retired without replacing the fragile selector shape or fixing the relaunch regression, M002 closeout will be misleading.
- The second biggest risk is **coherence drift**: mobile and web already each look Bento-aligned in places, but the assembled journey may still feel inconsistent in hierarchy, density, or emphasis if S04 touches screens screen-by-screen instead of system-first.
- `DraftReviewView` may still be visually busy even with Bento styling because it is carrying many trust responsibilities. S04 may need careful hierarchy tuning rather than major structural changes.
- The People recovery / relaunch path remains fragile and is directly adjacent to milestone proof; if it stays red, S04 must explicitly define the truthful replacement proof boundary.

## Requirement Notes

### Active requirements this slice owns or supports

- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - **Primary owner:** S04
  - Research target: identify the actual touched surfaces, shared design-system constraints, and where consistency/proof could still fail.
  - Current status from code: partially implemented in both mobile and web; S04 must convert that into milestone-level coherent proof.

- **R019 — Production-ready backend continuity**
  - **Supporting slice:** S04
  - Research target: ensure final assembled proof uses the real hosted seam already established by S01 and does not regress into seed-only screenshots or seed-only claims.
  - Constraint: stay on the proven hosted contact/source-capture boundary; do not claim full hosted entity coverage beyond what S01 proved.

- **R020 — Stable full-surface verification for capture, recall, and sync**
  - **Supporting slice:** S04
  - Research target: identify what truthful verification surface should be used at milestone close given the still-documented selector/discovery quirk and relaunch failure.
  - Constraint: final proof must explicitly distinguish actually executed tests from selector-success/0-test artifacts.

### Table stakes already implied by milestone context

- **Assembled proof must be end-to-end, not slice-local.** The milestone definition of done and S04 roadmap language require proving the assembled M002 flows as one real system across touched mobile and web surfaces.
- **Design proof must involve real M002 flows.** The refresh has to be visible on capture/import/review/memory/sync/companion surfaces that were materially changed in S01–S03.
- **Failure visibility remains part of “premium.”** The product cannot become visually calmer by hiding sync failures, import diagnostics, or match ambiguity. Premium here means more intentional hierarchy, not less truth.

### Likely omissions / advisory candidate clarifications

These are not new binding requirements, but they are worth making explicit during S04 execution:

- **Candidate clarification: authoritative milestone proof command set.** S04 should likely standardize one milestone-close command list that explicitly marks which commands execute real tests and which remain caveated.
- **Candidate clarification: primary touched-surface list.** The slice should probably state which exact mobile and web screens count as M002 proof surfaces so the refresh does not sprawl.
- **Candidate clarification: visual acceptance rubric.** Since R024 has a premium-feel judgment component, S04 may benefit from a short rubric anchored in `DESIGN_DIRECTION.md` (restrained hierarchy, single hero emphasis, semantic color, calm density, preserved diagnostics).

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| Premium web/mobile UI styling | `frontend-design` | installed |
| SwiftUI app surfaces | `swiftui` | installed |
| Next.js / App Router companion routes | `vercel-react-best-practices` | installed |
| SwiftUI deeper implementation guidance | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — promising if extra SwiftUI design-system refinement is needed; install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js App Router patterns | `wshobson/agents@nextjs-app-router-patterns` | available — promising if companion-route composition or proof routes need restructuring; install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright/browser test patterns | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — potentially useful only if S04 adds browser-level visual verification beyond the existing node/web proof; install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Milestone roadmap/context/decisions/requirements for M002, especially S04, R019, R020, and R024 (source: preloaded milestone context in prompt)
- S01 summary, including hosted continuity proof, unresolved relaunch regression, and targeted selector `Executed 0 tests` caveat (source: preloaded slice summary in prompt)
- S02 summary, including imported-source review/detail surfaces and note that full Bento refresh remained deferred to S04 (source: preloaded slice summary in prompt)
- S03 summary, including persisted match/review/detail truth surfaces and reminder that Bento proof remains S04 work (source: preloaded slice summary in prompt)
- `~/.gsd/agent/extensions/gsd/templates/research.md` (source: local template)
- `~/.gsd/agent/skills/frontend-design/SKILL.md` (source: local installed skill guidance)
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` (source: local repo)
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` (source: local repo)
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` (source: local repo)
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` (source: local repo)
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` (source: local repo)
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` (source: local repo)
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` (source: local repo)
- `web-companion/components/bento-shell.tsx` (source: local repo)
- `web-companion/components/bento-primitives.tsx` (source: local repo)
- `web-companion/app/globals.css` (source: local repo)
- `web-companion/app/(app)/people/page.tsx` (source: local repo)
- `web-companion/app/(app)/people/[id]/page.tsx` (source: local repo)
- `web-companion/app/(app)/circles/page.tsx` (source: local repo)
- `DESIGN_DIRECTION.md` (source: local repo)
- Skill discovery results from `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, and `npx skills find "Playwright"` (source: local command output)
