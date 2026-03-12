# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 directly owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and supports assembled proof for **R019 — Production-ready backend continuity**, **R020 — Stable full-surface verification for capture, recall, and sync**, and **R021 — Higher-quality capture review, enrichment, and draft confidence handling**. The repo is in a good position for this slice because the core Bento architecture is already present on both platforms rather than needing invention from scratch. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoConfidenceBadge` already define the tone vocabulary. On web, `BentoShell` and `bento-primitives` already establish the same warm-shell, card, pill, panel, and section pattern. The touched M002 screens and routes are already using these building blocks.

The real S04 need is convergence and truthful milestone assembly, not a greenfield design-system build. The mobile surfaces already carry the right information architecture: `DraftReviewView` separates import trust, match trust, diagnostics, and finalize readiness; `PersonDetailView` preserves merged-history and source continuity; `SyncStatusView` keeps failure visibility explicit; `PeopleHomeView` still hosts the recovery surface tied to the unresolved S01 caveat. The web companion likewise already renders people overview, person detail, and circles through the same data seams and Bento framing. So the slice should finish the premium feel by tightening consistency across these already-touched surfaces and close with proof that explicitly distinguishes executed truth from still-open R020 caveats.

## Recommendation

Treat S04 as a convergence slice across three linked tracks:

1. **Finish one coherent Bento language across mobile and web**
   - Reuse the current Bento primitives rather than introducing a new visual abstraction.
   - Standardize hero cadence, quiet section density, status tones, pill restraint, spacing rhythm, and field/card treatment across every touched M002 screen.

2. **Preserve truth surfaces while polishing**
   - Keep the S02/S03 trust architecture intact: import trust, match trust, diagnostics, source continuity, merge outcome, and sync failure visibility must remain first-class.
   - Visual improvements should clarify those seams, not flatten them into decorative summary copy.

3. **Close with caveat-aware milestone proof**
   - Anchor proof on `scripts/verify-s01-live-continuity.sh` for hosted continuity.
   - Reuse the actually executing S02/S03 mobile and web proof surfaces for import/match/detail continuity.
   - Explicitly retain the unresolved R020 caveat where selector/discovery behavior or the historical relaunch regression remain unretired by direct execution.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS Bento visual system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` | The palette, spacing, confidence, and status semantics already encode the slice’s intended design language. |
| Mobile trust-surface composition | `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`, `CaptureHomeView.swift` | These already reflect the real product and persisted truth surfaces; S04 should converge them rather than rebuild them. |
| Web Bento shell and reusable route primitives | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | They already mirror the mobile hierarchy and keep route code declarative. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | This remains the most trustworthy assembled execution signal for R019 support. |
| Persisted review and merge truth | `ContactDraft.matchCandidates` / `matchDecision` / `matchAttentionState` and `PersonDetailSnapshot.sourceCaptureSummaries` / `mergeOutcomeSummary` | These are the authoritative S03 surfaces that S04 must style and verify, not replace. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — Mobile token authority. Defines canvas/elevated/subtle surfaces, evergreen/support/warm accents, spacing scale, radii, field-confidence tones, and status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — Mobile primitive authority. Important pattern: emphasized hero cards get stronger gradient/tint treatment, while normal sections stay quiet.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — Already uses Bento hero + grouped launcher surfaces. This is the front door to S02 imports and should be part of the premium assembled proof.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — Highest-value M002 trust surface. It already separates identity, encounter context, capture source/import trust, match trust, diagnostics, and finalize state. S04 must preserve this separation.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Contains recall, recent/results, and the `recoveredDraftRow` recovery surface tied to the unresolved S01 relaunch concern. It matters both visually and operationally.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — Already projects merge continuity and imported-source truth in one screen. Strong candidate for assembled milestone proof because it expresses S03 + S04 together.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — Bento-aligned but visually lighter than other mobile screens. Likely still needs convergence polish so it does not feel like a partial migration.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Good model for “premium but inspectable” status UI. It already preserves failure summaries, codes, and retry affordances with stable identifiers.
- `web-companion/components/bento-shell.tsx` — Shared web app frame and hero shell. Reuse instead of route-specific wrappers.
- `web-companion/components/bento-primitives.tsx` — Shared web primitives for section headers, metrics, list cards, pills, panels, status cards, and timeline.
- `web-companion/app/(app)/people/page.tsx` — Good web overview proof route: sync status, recent people, search, and companion navigation already live inside Bento framing.
- `web-companion/app/(app)/people/[id]/page.tsx` — Web detail route for merged profile, encounter continuity, source continuity, and circle presence.
- `web-companion/app/(app)/circles/page.tsx` — Web circles route already uses Bento shell and preserves existing data seams, but is slightly more structural/text-heavy than the people routes.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — Mobile UI proof surface that actually exercises the refreshed M002 import and ambiguous-review flows.
- `scripts/verify-s01-live-continuity.sh` — Durable milestone integration anchor: mobile live backend contract + web live continuity integration + smoke flow.
- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — Already codifies the truthful proof boundary: preserve IDs, avoid fake screenshot proof, and keep the unresolved R020 caveat explicit.

## Constraints

- S04 owns **R024**, but the refresh must be tied to real reusable tokens/components and real touched product surfaces, not screenshot-only polish.
- S04 supports **R019**, **R020**, and **R021**, so milestone-close proof must include real continuity behavior and real UI/runtime evidence, not just a design review.
- The product remains **local-first** and **failure-visible**. The refresh must not hide sync failures, ambiguous match state, import diagnostics, or source provenance.
- Mobile and web Bento systems are conceptually shared but technically separate. Consistency depends on disciplined mapping rather than a single cross-platform token package.
- The generated Xcode setup still has the known `-only-testing` selector/discovery quirk where some green runs can report `Executed 0 tests`; S04 cannot treat those as sufficient proof alone.
- The truthful web proof surfaces in this repo are node-based tests and mapped `test:e2e` commands, not a large browser-only harness. S04 should stay aligned with that reality.

## Common Pitfalls

- **Creating a second Bento language** — Avoid adding new per-screen colors, spacing scales, or hero treatments that drift from `BentoTheme.swift` and `bento-primitives.tsx`.
- **Over-coloring trust and status surfaces** — `DESIGN_DIRECTION.md` and the current token layer both imply restraint. Pills and warning tones should be meaningful, not everywhere.
- **Polishing by hiding detail** — The product should feel calmer, not less inspectable. Keep diagnostics, provenance, merge outcome, and sync attention explicit.
- **Treating mobile and web as separate refreshes** — S04 is an assembled milestone slice; the experience must read as one product language.
- **Claiming R020 retirement from selector-only green runs** — The S01/S03 forward intelligence explicitly warns that selectors can still produce false confidence.
- **Leaving circles behind** — `CirclesHomeView` and `/circles` are the most likely lagging surfaces; if they stay flatter than people/detail/review, the milestone will feel partially refreshed.

## Open Risks

- **Consistency drift risk** — Because mobile and web tokens are mirrored rather than truly shared, small independent tweaks can produce a close-but-not-quite premium feel.
- **Proof honesty risk** — The milestone could be overstated if S04 summarizes all verification as green without separating actually executing proof from still-open selector fragility.
- **Recovery-surface risk** — `PeopleHomeView` still hosts the recovery entry point tied to the historical relaunch issue. Even if styling improves, milestone-close language must remain truthful unless execution retires it.
- **Circles-route lag risk** — Both iOS and web circles surfaces appear somewhat less richly composed than people/review/detail and may need deliberate convergence work.
- **Web token drift risk** — If `web-companion/app/globals.css` evolves independently from the mobile palette/status semantics, the cross-surface Bento refresh can lose coherence quickly.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the owning slice.
  - Research focus: identify the reusable Bento contracts already in place, the touched surfaces that still feel partial, and the implementation constraints needed to make the milestone feel coherently assembled.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must incorporate the existing hosted continuity seam into milestone-close proof and avoid any visual refresh that bypasses the real runtime path.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must use truthful proof surfaces and explicitly carry forward unresolved selector/relaunch caveats until direct execution retires them.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve and clarify those review/detail trust surfaces visually.

## Likely Execution Targets for S04

1. **Token and primitive convergence**
   - Mobile: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`
   - Web: `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx`
   - Goal: keep palette, spacing, radii, tone semantics, and hero emphasis obviously aligned.

2. **Mobile assembled refresh pass**
   - `CaptureHomeView.swift`
   - `DraftReviewView.swift`
   - `PeopleHomeView.swift`
   - `PersonDetailView.swift`
   - `CirclesHomeView.swift`
   - `SyncStatusView.swift`
   - Goal: one coherent hierarchy across launcher, review, recovery, recall, detail, circles, and sync.

3. **Web assembled refresh pass**
   - `web-companion/app/(app)/people/page.tsx`
   - `web-companion/app/(app)/people/[id]/page.tsx`
   - `web-companion/app/(app)/circles/page.tsx`
   - Goal: make the companion clearly feel like the same product language as mobile while staying on the existing read-model/session seams.

4. **Milestone-close proof packaging**
   - `scripts/verify-s01-live-continuity.sh`
   - existing S02/S03 mobile proof surfaces
   - existing web continuity/read-model tests
   - Goal: assemble a truthful proof package for R019 + R024 and explicitly document what remains open under R020.

## Verification Guidance for S04

Use a layered proof stack:

### 1) Integration truth
- `bash scripts/verify-s01-live-continuity.sh`
- Purpose: authoritative hosted mobile/backend/web continuity signal for the supported live boundary.

### 2) Mobile truth for refreshed M002 surfaces
- Reuse actually executing S02/S03 tests over imported-source review, ambiguous match review, saved detail projection, and related UI identifiers.
- Prefer known-executing commands over fragile selector shapes that may return `Executed 0 tests`.

### 3) Web route truth
- Reuse the current node-based continuity/read-model route tests and mapped `npm run test:e2e -- live-continuity` command.
- Keep any new assertions lightweight and semantic rather than screenshot-only.

### 4) Design evidence
- Check for token/primitive wiring and route usage of Bento shell/primitives.
- If local browser verification is used during execution, finish with explicit assertions rather than visual inference alone.

### Truthfulness note
- The slice should explicitly separate “green because real tests executed” from “green but selector discovery remains caveated.” That distinction is part of honest milestone closeout.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| Frontend / UI design | `frontend-design` | installed |
| Motion / interaction polish | `design-motion-principles` | installed |
| Next.js / App Router | `wshobson/agents@nextjs-app-router-patterns` | available |
| Next.js / React performance | `vercel-react-best-practices` | installed |
| Playwright / browser verification | `playwright-dev` | installed |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available |

### Promising external skills not installed

- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Sources

- M002 milestone scope, proof strategy, and slice boundaries (source: preloaded `M002-ROADMAP.md`, `M002-CONTEXT.md`, `REQUIREMENTS.md`, `DECISIONS.md`)
- S01 forward intelligence on hosted continuity proof and remaining UI-proof caveats (source: preloaded `S01-SUMMARY.md`)
- S02 forward intelligence on imported-source trust surfaces (source: preloaded `S02-SUMMARY.md`)
- S03 forward intelligence on persisted match/detail truth surfaces and selector fragility (source: preloaded `S03-SUMMARY.md`)
- Research template structure (source: `~/.gsd/agent/extensions/gsd/templates/research.md`)
- Existing mobile Bento tokens/primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing touched mobile screens (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing web Bento shell/primitives and companion routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Executing mobile UI proof for S02/S03 review flows (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`)
- Hosted continuity proof script (source: `scripts/verify-s01-live-continuity.sh`)
- Slice proof boundary and milestone-close caveat contract (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
