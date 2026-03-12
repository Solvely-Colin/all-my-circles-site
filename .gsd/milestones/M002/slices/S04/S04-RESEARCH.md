# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 directly owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and supports the milestone closeout work for **R019 — Production-ready backend continuity** and **R020 — Stable full-surface verification for capture, recall, and sync**. The good news is that the repo already has the beginnings of a shared Bento system on both sides: iOS has `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoConfidenceBadge`, while the web companion has `BentoShell` and `bento-primitives`. The touched M002 flows are already partially migrated: capture home, draft review, sync status, people home, circles home, person detail, and the companion people/circles/detail routes all use Bento framing.

The main S04 need is not to invent a new design system, but to finish the refresh as a coherent milestone-wide assembly pass and prove it truthfully. Right now the visual layer is directionally correct but uneven: hero cards, pills, and quiet surfaces exist, yet the token systems are duplicated across iOS and web, some screens are polished more deeply than others, and the repo still carries the unresolved S01 proof caveat around the relaunch capture UI path plus the broader `xcodebuild -only-testing` selector/discovery quirk. So S04 should be treated as a convergence slice: tighten the shared Bento vocabulary across the already-touched mobile/web flows, make the assembled route-to-route experience feel intentionally consistent, and close with milestone proof that explicitly separates executed integration truth from still-fragile selector behavior.

## Recommendation

Treat S04 as three linked tracks:

1. **Design convergence over net-new design invention**
   - Reuse the existing Bento primitives and apply them consistently to every M002-touched surface rather than introducing a second visual language.
   - Align hero hierarchy, card emphasis rules, pill usage, spacing density, and status-tone semantics across capture/review/detail/sync on iOS and the companion people/detail/circles routes on web.

2. **Cross-surface token hardening**
   - Use `DESIGN_DIRECTION.md` as the single source of visual intent and make the web CSS/token layer mirror the same palette, status semantics, and calm hierarchy already encoded in `BentoTheme.swift`.
   - Avoid per-screen ad hoc styling. S04 should leave behind reusable shared components and obvious rules for “hero”, “section”, “field surface”, “status tone”, and “trust surface”.

3. **Truthful assembled proof**
   - Close S04 with verification that combines: the real hosted continuity script from S01, the imported-source/matching proof from S02/S03, and a limited but explicit UI/design verification set over the refreshed surfaces.
   - Do not over-claim full retirement of selector fragility if milestone-close proof still depends on broader commands or continuity-script execution rather than perfectly reliable `-only-testing` selectors.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS Bento visual language | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | The palette, spacing, radius, confidence, and status semantics already match `DESIGN_DIRECTION.md`; S04 should extend this system, not bypass it. |
| Shared mobile review/detail structure | `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`, `CaptureHomeView.swift`, `CirclesHomeView.swift` | These screens already encode the milestone’s trust surfaces and hierarchy. Restyle through consistent composition, not divergent screen-specific widgets. |
| Web Bento framing | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | These already establish a warm shell, metrics, panels, pills, and list cards that mirror the mobile direction. |
| Continuity regression proof | `scripts/verify-s01-live-continuity.sh` | This remains the most trustworthy executed integration signal for the live path and should anchor S04 milestone proof. |
| Existing truth surfaces for review and merge continuity | `ContactDraft.matchCandidates` / `matchDecision` / `matchAttentionState` and `PersonDetailSnapshot.sourceCaptureSummaries` / `mergeOutcomeSummary` | S04 should style and verify these durable surfaces, not replace them with display-only summaries. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — Canonical visual intent: warm editorial paper light theme, graphite dark theme, deep evergreen accent, warm support color, restrained pills, one premium hero area per screen, and “composition/spacing/material over loud color”. This is the design brief S04 must actually instantiate.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token source for palette, spacing, radius, field-confidence tones, and status tones. It already matches the documented palette closely, so this is the right token authority for mobile.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — Core iOS card primitives. Important pattern: only emphasized cards earn stronger gradient/tint treatment; regular sections stay quiet. S04 should preserve that restraint.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — Already uses a Bento hero plus source-entry cards. This is the front door for the new M002 imports and should be part of the assembled premium proof.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — The most important M002 trust surface. It already separates identity, encounter context, import trust, match trust, diagnostics, and finalize readiness. S04 should preserve this information architecture while improving consistency and premium feel.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Carries the unresolved recovery surface from S01, recall UI, and recent/results sections. Because S04 supports R020, this screen matters both visually and operationally.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — Already renders merge continuity and source-capture truth with Bento sections. This is a strong S04 target because it shows whether the milestone feels assembled after S03’s matching work.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Sync diagnostics already use Bento hierarchy and stable accessibility identifiers. This is the right mobile proof surface for “premium but still inspectable” continuity.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — Lightly Bento-fied already, but more minimal than People/Detail/Review. Likely needs convergence polish so it does not feel like a partial migration.
- `web-companion/components/bento-shell.tsx` — Defines the app frame, top bar, shell, hero, and warm halo framing on web. Reuse this instead of introducing route-level wrappers.
- `web-companion/components/bento-primitives.tsx` — Shared web primitives for section headers, status cards, metrics, list cards, pills, panels, and timeline. S04 should expand this set only if a real reusable gap appears.
- `web-companion/app/(app)/people/page.tsx` — Strong current candidate for the web overview proof. It preserves sync status, recency, search, and links to detail/circles while already using Bento hierarchy.
- `web-companion/app/(app)/people/[id]/page.tsx` — Web detail surface for merged profile, timeline continuity, source continuity, and circle presence. Important for proving S03 + S04 assembly together.
- `web-companion/app/(app)/circles/page.tsx` — Shares the Bento shell but is somewhat more text-heavy and structural than the people routes. This likely needs the most consistency pass among current web screens.
- `web-companion/app/globals.css` — This is the likely web token/style authority that should be checked/updated during implementation so route components stay declarative.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — Contains the still-red relaunch recovery test from S01. S04 must not ignore this because milestone-close proof still depends on truthful statements about what remains fragile.

## Constraints

- S04 owns **R024**, but it cannot treat visual refresh as screenshot-only polish. The milestone roadmap explicitly requires the Bento refresh to be present in the updated user-facing surfaces and tied to reusable tokens/components.
- S04 supports **R019** and **R020**, so milestone proof must include real continuity behavior and truthful UI-verification limits, not just design assertions.
- The product remains **local-first** and **failure-visible**. The Bento refresh must not hide sync failures, diagnostics, ambiguous-match cues, or import confidence surfaces behind overly decorative minimalism.
- The current iOS and web Bento systems are **parallel, not truly shared**. They intentionally mirror each other conceptually, but there is no single cross-platform token package; consistency must be maintained by disciplined mapping.
- `project.yml` still defines the generated Xcode test structure where some targeted `-only-testing` runs can report success with `Executed 0 tests`. Any S04 verification plan must explicitly avoid depending on false-green selectors.
- The web companion is a lightweight node-based app/test setup (`npm test` and `npm run test:e2e` both route through `scripts/run-tests.mjs`), so S04 proof should use the repo’s truthful node/browser contracts rather than assuming a bigger browser stack exists.

## Common Pitfalls

- **Creating a second Bento system** — Avoid adding route-specific colors, spacing scales, or hero variants that drift from `BentoTheme.swift` / `bento-primitives.tsx`. Convergence matters more than novelty.
- **Over-coloring trust surfaces** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and loud saturation. Keep import trust, match trust, sync attention, and source continuity legible but restrained.
- **Making the UI feel premium by hiding diagnostics** — R010 remains validated and supported by M002. The product should feel calmer, not less inspectable.
- **Treating web and iOS as independent styling exercises** — S04 is specifically an assembled milestone proof slice. The user should feel one product language across mobile and companion, not two parallel refreshes.
- **Claiming R020 retirement solely from targeted xcodebuild selectors** — The S01/S03 summaries explicitly record that selector/discovery quirks remain. S04 proof must say where real executed truth came from.
- **Polishing only heroes** — Several screens already have attractive hero cards. The current unevenness risk is in section density, row/card consistency, and route-to-route rhythm.

## Open Risks

- **Consistency drift risk:** The iOS and web Bento systems match in spirit but not in a mechanically shared token layer. Small independent tweaks could easily create a “close but not quite” premium feel.
- **Proof honesty risk:** If S04 writes a triumphant closeout based only on green selectors, it could reintroduce the same kind of caveat-hiding the milestone is supposed to retire.
- **Recovery-surface risk:** `PeopleHomeView` still hosts the `recoveredDraftRow` path that underlies the unresolved relaunch proof gap from S01. Even if the styling improves, milestone proof is weak if that route remains operationally flaky.
- **Circles-route lag risk:** Among current touched surfaces, `CirclesHomeView` on iOS and `/circles` on web appear the least richly composed. If left behind, the assembled milestone could feel partially refreshed instead of coherently premium.
- **Web CSS token mismatch risk:** Without deliberate mapping back to `DESIGN_DIRECTION.md`, `app/globals.css` may accumulate values that drift from the mobile palette and status semantics over time.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the owning slice.
  - Research focus: Which touched surfaces are already Bento-aligned, which still feel partial, and what reusable token/component rules should be tightened so the milestone actually looks assembled.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must incorporate S01’s live continuity seam into assembled milestone proof. The highest-trust executable signal remains `scripts/verify-s01-live-continuity.sh`.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 needs a truthful verification package for the refreshed surfaces and must explicitly account for the remaining `-only-testing` selector/discovery fragility and the S01 relaunch test history.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve and visually clarify the separated trust surfaces on review/detail screens rather than flattening them.

## Likely Execution Targets for S04

1. **Token and primitive convergence**
   - Mobile: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`
   - Web: `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx`
   - Goal: one obvious mapping of palette, radii, spacing, tone semantics, and hero emphasis rules across surfaces.

2. **Mobile assembled refresh pass**
   - `CaptureHomeView.swift`
   - `DraftReviewView.swift`
   - `PeopleHomeView.swift`
   - `PersonDetailView.swift`
   - `SyncStatusView.swift`
   - `CirclesHomeView.swift`
   - Goal: ensure these all feel like one family and that the review/recovery/sync/merge/detail flows retain calm hierarchy without losing inspectability.

3. **Web assembled refresh pass**
   - `web-companion/app/(app)/people/page.tsx`
   - `web-companion/app/(app)/people/[id]/page.tsx`
   - `web-companion/app/(app)/circles/page.tsx`
   - Goal: make the companion clearly inherit the same Bento tone as mobile, especially for hero cadence, list density, pills, side panels, and status messaging.

4. **Milestone-close proof packaging**
   - Reuse `scripts/verify-s01-live-continuity.sh`
   - Re-run S02/S03 import + matching proof surfaces
   - Add explicit surface-level verification/artifact checks for refreshed mobile/web screens
   - Goal: prove that the milestone works as one system and looks intentionally refreshed, while documenting any remaining selector limitations truthfully.

## Verification Guidance for S04

Use a proof stack with clearly separated signal levels:

### 1) Integration truth
- `bash scripts/verify-s01-live-continuity.sh`
- Purpose: authoritative live mobile/backend/web continuity proof for the supported hosted boundary.

### 2) Mobile flow truth for touched M002 surfaces
- Reuse the S02/S03 test suites that actually exercise imported-source review, ambiguous matching, saved detail, and sync/review identifiers.
- Prefer commands already known to execute real tests over any selector shape known to return `Executed 0 tests`.

### 3) Web route truth
- Reuse the existing node-based continuity/read-model tests for people/detail/circles routes.
- If visual assertions are added, keep them attached to existing route contracts instead of inventing screenshot-only proof.

### 4) Design evidence
- Include explicit artifact checks such as token/primitive wiring, route usage of Bento shell/primitives, and possibly local browser verification for the running companion if a server is started.
- If browser verification is used, finish with explicit assertions, not prose inference.

### Truthfulness note
- The slice should explicitly distinguish between “green because real tests executed” and “green because selector discovery is still flaky but broader proof commands passed”. That distinction is part of the milestone’s honest closeout burden.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| Frontend / UI design | `frontend-design` | installed |
| Motion / interaction polish | `design-motion-principles` | installed |
| Next.js / App Router | `vercel-react-best-practices` | installed |
| Next.js / App Router | `wshobson/agents@nextjs-app-router-patterns` | available |
| Design systems | `tailwind-design-system` | installed but not directly applicable to this non-Tailwind web companion |
| Design systems | `refoundai/lenny-skills@design-systems` | available |

### Promising external skills not installed

- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add refoundai/lenny-skills@design-systems`

## Sources

- M002 milestone scope, proof strategy, and slice dependencies (source: preloaded `M002-ROADMAP.md`, `M002-CONTEXT.md`, `REQUIREMENTS.md`, `DECISIONS.md`)
- S01 summary and forward intelligence on live continuity proof plus remaining UI-proof caveats (source: preloaded `S01-SUMMARY.md`)
- S02 summary and imported-source review/detail implications for Bento styling (source: preloaded `S02-SUMMARY.md`)
- S03 summary and forward intelligence on review trust surfaces, merge/detail truth, and selector fragility (source: preloaded `S03-SUMMARY.md`)
- Design brief and palette/hierarchy rules (source: `DESIGN_DIRECTION.md`)
- Existing mobile Bento token/primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing mobile touched surfaces (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing web Bento shell/primitives and touched routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/globals.css`, `web-companion/package.json`)
- Test harness and selector-risk context (source: `project.yml`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, repo grep results for key accessibility identifiers and prior caveat references)
