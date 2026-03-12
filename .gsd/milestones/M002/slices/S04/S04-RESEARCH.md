# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close proof and the Bento refresh, but most of the raw ingredients are already in place. The mobile app has a shared `BentoTheme` plus reusable SwiftUI primitives (`BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge`) already applied to the M002-touched capture, people, detail, circles, and sync surfaces. The web companion likewise already has a Bento shell, primitives, and tokenized CSS in `web-companion/app/globals.css`, with the people, person-detail, and circles routes using those primitives on the existing read-model/session seams. So S04 is not starting from zero styling work; it is primarily responsible for tightening coherence, finding remaining visual gaps on touched flows, and assembling truthful milestone proof that the refreshed mobile + web system works together.

The main execution risk is not “can we invent Bento?” but “can we close M002 honestly without over-claiming.” R024 is clearly S04-owned and depends on making the touched surfaces feel systemized rather than merely token-colored. S04 also supports R019 and R020 at the assembled-milestone level, which means the final proof should lean on the already-trustworthy `scripts/verify-s01-live-continuity.sh` integration path and explicitly call out the still-fragile targeted Xcode selector behavior rather than pretending it is solved if it is not. The slice should treat S03’s persisted review/detail truth surfaces as authoritative, then verify that the Bento refresh preserves those diagnostics and decision cues instead of smoothing them away.

## Recommendation

Take S04 as a two-track slice:

1. **Design-system completion on touched surfaces**
   - Reuse the existing Bento tokens/primitives on mobile and web.
   - Audit for inconsistency: typography hierarchy, hero emphasis, spacing rhythm, pill overuse, card density, and where import trust / match trust / sync attention are visually inconsistent.
   - Prefer refining shared primitives/tokens over one-off screen styling.

2. **Truthful assembled milestone proof**
   - Use `scripts/verify-s01-live-continuity.sh` as the primary real integration proof for live continuity.
   - Add milestone-level verification around the refreshed M002 surfaces that relies on executed tests and explicit UI evidence, not just green compile output.
   - If targeted `xcodebuild -only-testing` still reports `Executed 0 tests`, document that caveat in milestone proof and use broader truthful commands instead of class-path selector claims.

In short: finish the Bento system coherently, but do not let the visual refresh obscure the milestone’s proof obligations.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the design-direction palette, status tones, spacing, radii, and reusable card/section/field patterns. |
| Shared web Bento styling | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | Already gives the web app a tokenized shell and reusable primitives on the existing App Router/read-model boundary. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | S01/S02/S03 all identify this as the highest-signal, truthful, phase-separated integration proof surface. |
| Review/detail truth surfaces | `ContactDraft.matchCandidates` / `matchDecision` / `matchAttentionState` and `PeopleOrganizationViewModel.PersonDetailSnapshot.*` | S03 explicitly established these as the authoritative persisted/projection seams; S04 should style and verify them, not bypass them. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical mobile Bento tokens; already matches `DESIGN_DIRECTION.md` palette and should remain the mobile source of truth for status/color semantics.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable mobile Bento primitives; refine here before adding bespoke screen wrappers.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — highest-value mobile M002 surface because it combines import trust, match trust, diagnostics, and finalize state in one screen. S04 should ensure this remains the premium anchor, not just the most crowded screen.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — includes the still-sensitive recovery row (`recoveredDraftRow`) plus recall and recent-people surfaces; changes here can affect both R024 and the unresolved relaunch-proof caveat from S01.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory inspection surface for merge continuity and source continuity from S03.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and should remain explicit about failure phase/code/summary; visual polish must not hide R010 diagnostics.
- `web-companion/app/globals.css` — current web token layer; mirrors design direction with warm paper light mode, muted dark mode, halo background, typography, shadows, and rounded card geometry.
- `web-companion/components/bento-shell.tsx` — app-level shell and nav; best place to preserve cross-route consistency across people/circles/detail.
- `web-companion/components/bento-primitives.tsx` — shared route building blocks for sections, pills, lists, metrics, panels, and timeline.
- `web-companion/app/(app)/people/page.tsx` — web people overview; already uses `Promise.all`, which aligns with Vercel guidance to avoid unnecessary waterfalls.
- `web-companion/app/(app)/people/[id]/page.tsx` — web saved-detail route; should stay aligned with the mobile person-detail truth surface rather than becoming a looser marketing-style interpretation.
- `web-companion/app/(app)/circles/page.tsx` — web circles route using the same Bento shell; useful for checking whether the Bento language is truly shared and not people-only.
- `DESIGN_DIRECTION.md` — explicit guardrails: calm premium system, restrained neutral foundation, one deep accent, one warm support color, fewer colored pills, one strong hero per screen, and no loud AI-gradient aesthetics.

## Constraints

- S04 owns **R024** directly and supports **R019** and **R020** at milestone-close, so the slice must couple design refresh work with truthful proof rather than treating visuals and verification as separate concerns.
- The product must remain **local-first**; design work cannot assume backend availability or remove the recovery/attention-state surfaces that support offline-first continuity.
- Hosted continuity proof is intentionally narrow to the supported S01 contact/source-capture seam. S04 should not claim broader live entity coverage than S01 actually proved.
- `PeopleHomeView` contains the recovery surface tied to the unresolved S01 relaunch regression. Styling changes here must preserve the stable accessibility anchor (`recoveredDraftRow`) and not worsen discoverability.
- S03 made draft match state and person-detail snapshot projections authoritative. S04 should not invent new UI-local truth for merge/match/source state.
- The web companion remains on the existing read-model/session seams (`protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, `getCircles`). Refresh work should not bypass these seams.
- Design direction explicitly warns against too many colored pills and toy-like over-rounding. Current implementations already use many pill elements, so S04 likely needs restraint/editing, not more accents.

## Common Pitfalls

- **Mistaking token usage for design completion** — Several surfaces already use Bento tokens, but S04 still needs coherence work: hierarchy, density, emphasis, and cross-surface consistency.
- **Over-styling diagnostics** — Failure codes, failure summaries, import diagnostics, and ambiguous-match messaging are product trust surfaces; do not soften or bury them for aesthetic reasons.
- **Using targeted Xcode selectors as proof without checking executed counts** — S01 and S03 both document false-green risk from `Executed 0 tests`; always verify whether tests actually ran.
- **Refreshing screens one-by-one with ad hoc spacing/colors** — Shared primitive changes are safer and more coherent than per-screen custom styling.
- **Creating web-only visual semantics that diverge from mobile** — The milestone asks for a coherent Bento-guided system across touched mobile and web surfaces, not two unrelated redesigns.
- **Breaking UI identifiers while polishing** — M002 proof surfaces rely on stable accessibility/test identifiers in review, people, and sync views.

## Open Risks

- The unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` regression may still block a fully clean milestone-close statement unless S04 either fixes it or explicitly replaces it with stronger truthful proof.
- The generated-project/Xcode targeted selector quirk may still yield `Executed 0 tests`, making milestone-close verification fragile if commands are copied from task plans without checking execution counts.
- Current Bento implementations may still be visually uneven: many pills, several emphasized cards, and dense stacked sections could drift away from the “one premium hero per screen” guidance.
- Web proof for the Bento refresh may become screenshot/prose-only unless S04 adds explicit verification around route rendering and preserved continuity diagnostics.
- Shared token drift is possible because mobile and web maintain parallel token systems rather than a single generated source of truth.

## Slice Requirement Targeting

### Owned Active requirements

- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: M002/S04
  - Research implication: focus on the actual surfaces changed in M002: mobile capture/review/import flows, people/recall/detail, sync status, and web people/circles/detail. The requirement is about feeling premium/calm/intentional, not merely “using Bento names.”

### Supported Active requirements

- **R019 — Production-ready backend continuity**
  - Supporting slice: M002/S04
  - Research implication: milestone-close proof should reuse the real hosted continuity seam and show the refreshed UI does not regress the supported live path.

- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Supporting slice: M002/S04
  - Research implication: assembled proof must be honest about what actually executes. If targeted selectors remain untrustworthy, prefer broader truthful commands or explicit replacement proof.

## Skill Discovery

Installed/available skills directly relevant to this slice:

| Technology | Skill | Status |
|------------|-------|--------|
| Web UI / frontend design | `frontend-design` | installed |
| Next.js / React performance & patterns | `vercel-react-best-practices` | installed |
| SwiftUI | `swiftui` | installed |

Promising non-installed skills discovered:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |

## Relevant Library / Framework Notes

### SwiftUI
- The mobile Bento layer is already custom-built and lightweight. The best S04 move is to continue using shared SwiftUI primitives and semantic system styling where possible, consistent with `DESIGN_DIRECTION.md`.
- Because this slice is mostly refinement, the main SwiftUI concern is preserving accessibility IDs, predictable layout, and clear state hierarchy while making surfaces calmer.

### Next.js / React App Router
- The current web routes are server components that fetch via `Promise.all`, which is already the right pattern for avoiding waterfalls on overview pages.
- S04 should keep data fetching close to the page/server boundary and avoid adding unnecessary client complexity just for styling.
- Continue reusing shared shell/primitives and avoid duplicating route-level layout logic.

## Implementation Implications for S04

1. **Audit mobile touched surfaces first**
   - Capture home
   - Email signature / LinkedIn / phone import entry views
   - Draft review
   - People home / recovery / recall
   - Person detail
   - Sync status

2. **Audit web touched surfaces second**
   - `/people`
   - `/people/[id]`
   - `/circles`
   - shared app shell + tokens

3. **Prefer shared refinements**
   - tighten spacing/radius/type scale in `BentoTheme.swift`, `BentoCard.swift`, `globals.css`, `bento-shell.tsx`, `bento-primitives.tsx`
   - only then do targeted screen-specific cleanups where needed

4. **Preserve trust-surface separation**
   - import trust vs match trust vs sync/failure trust should remain separate visually and semantically
   - avoid merging cards or language in a way that collapses those distinctions

5. **Proof should be layered**
   - real hosted continuity: `scripts/verify-s01-live-continuity.sh`
   - mobile UI execution: use commands that truthfully execute, not just targeted selector syntax that may return 0-run success
   - web route proof: use existing route/test seams rather than inventing browser-only proof if repo truth is node/server tests

## Sources

- Design direction, palette, hierarchy, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Mobile Bento token/primitives and touched M002 SwiftUI surfaces (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web Bento shell/primitives/tokens and touched routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Requirement ownership, risks, and milestone proof obligations (source: preloaded `REQUIREMENTS.md`, M002 roadmap/context, S01/S02/S03 summaries)
- Skill discovery results (source: installed skills in system prompt and `npx skills find "SwiftUI"`, `npx skills find "Next.js"`)
