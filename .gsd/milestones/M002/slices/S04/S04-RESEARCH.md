# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the assembled milestone proof and the Bento-guided premium refresh across the mobile and web surfaces materially touched by M002. From the active requirements, this slice directly owns **R024** and materially supports **R019** and **R020**. The current codebase already contains a meaningful Bento foundation on iOS (`AllMyCircles/Features/Shared/Bento/`) and a matching warm Bento shell in the lightweight web companion (`web-companion/server.mjs`). The important research conclusion is that S04 should **extend and standardize those existing primitives**, not invent a second design system or a style-only overlay. The highest-value work is to keep the proven trust/diagnostic seams visible while making the assembled capture → review → detail → sync → web continuity path feel coherent and premium.

The main delivery risk is not visual implementation difficulty; it is **proof honesty**. S01 and S03 both established that targeted `xcodebuild -only-testing` can falsely look green while reporting `Executed 0 tests`, and S01 still carries a real relaunch regression around unfinished scan-draft recovery (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`). That means S04 research must treat `bash scripts/verify-s01-live-continuity.sh` plus actually executing mobile/web suites as the authoritative proof boundary. If S04 claims milestone-close success without explicitly separating what is proven for live continuity and what remains caveated for mobile UI execution, it will fail the roadmap’s “truthful proof” requirement even if the UI looks good.

The right implementation posture is therefore: preserve the persisted trust surfaces from S02/S03, tighten token reuse across touched screens, verify with executing tests and browser/UAT on the local web companion, and explicitly document any remaining R020 caveats instead of laundering them behind the refresh.

## Recommendation

Take an **assembly-first, truth-surface-preserving refresh** approach:

1. Reuse the existing SwiftUI Bento primitives (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge`) as the single mobile design source for S04.
2. Keep `DraftReviewView`, `PersonDetailView`, `CaptureHomeView`, `PeopleHomeView`, `SyncStatusView`, and the web companion routes aligned around the same hierarchy pattern: one dominant hero/status moment, sectioned trust surfaces, then detailed diagnostic/history cards.
3. Do not collapse the S02/S03 trust split. Import trust, match trust, finalize readiness, merge continuity, source continuity, and sync diagnostics should remain separate cards/sections with the same stable identifiers already used by tests.
4. Treat `scripts/verify-s01-live-continuity.sh` as the top-level continuity proof, then pair it with actually executing mobile review/detail UI tests and web contract/browser verification. Any `Executed 0 tests` result must be called out as non-authoritative.
5. Use web/UAT to judge “premium Bento feel,” but anchor implementation decisions to the existing data/read-model seams so R024 does not drift into screenshot polish disconnected from R019/R021 reality.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium mobile visual language | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` | Already defines palette, spacing, radius, status tones, field confidence, cards, sections, and field surfaces used by touched screens. |
| Capture trust-state rendering | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Already preserves separate import trust, match trust, diagnostics, and finalize readiness with stable identifiers from S02/S03. |
| Saved continuity truth surface | `AllMyCircles/Features/People/Views/PersonDetailView.swift` | Already projects encounter timeline, merge outcome, and source continuity instead of flattening saved detail. |
| Hosted continuity regression proof | `scripts/verify-s01-live-continuity.sh` | Most trustworthy executed integration proof in the repo; runs mobile/backend/web live continuity phases separately. |
| Lightweight premium web shell | `web-companion/server.mjs` | Already mirrors Bento tone and route hierarchy for `/people`, `/people/:id`, and `/circles` without introducing a new data boundary. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative mobile tokens: warm-paper/canvas palette, evergreen/support/warm status colors, spacing scale, radii, confidence tones, and status tones. Reuse these for every touched S04 SwiftUI surface instead of creating per-screen colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`. These already encode the card hierarchy and should remain the only card primitives on refreshed mobile surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses the Bento shell and has a strong structural pattern for S04: hero card, launcher section, compact source entry cards, and resume-current-draft affordance.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — key S04 surface. It already separates identity, encounter context, import trust, match trust, diagnostics, and finalize sections with persistent state-backed content. This is the most important screen not to “flatten” during refresh.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already exposes the unfinished-draft recovery row (`recoveredDraftRow`) and recall/recent/results surfaces. This is also the screen implicated in S01’s relaunch recovery caveat, so visual changes must preserve that anchor.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — the authoritative saved-memory inspection surface for S03 outputs. Merge continuity and source continuity are already sectioned and test-addressable.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — good pattern for “premium but honest” status UI: hero status + details + failure details + retry section. Reuse this tone across web continuity cards.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — currently executing UI proof for import entrypoints, review trust text, encounter blockers, and ambiguous match decision flow. This is a higher-value S04 regression surface than fragile selector-only broad runs.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the still-red relaunch recovery test and the quick-add review/save path. S04 must preserve `recoveredDraftRow`, `draftReviewProcessingState`, and related anchors.
- `web-companion/server.mjs` — lightweight SSR-ish shell with an explicit Bento-like palette, hero sections, panels, pills, metrics, list cards, and route-level hierarchy for people overview, person detail, and circles. It is currently the clearest place where the mobile Bento hierarchy is mirrored on web.
- `web-companion/src/__tests__/people-sync-continuity.test.js` — truthful node-based web proof surface for synced people, circles, person detail, search, and failure diagnostics. Keep route structure and data seams aligned with this test.
- `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` — preserve the read-model and live continuity seams; S04 should style around them, not bypass them.

## Constraints

- **R024 is scoped to touched M002 surfaces, not the whole product.** Refresh only the flows materially touched by S02/S03/S01 continuity: capture home, draft review/import flows, people/recall/detail, sync status, and relevant web companion routes.
- **Local-first remains non-negotiable.** Do not make the visual refresh depend on live backend availability or hide offline/recovery states.
- **Proof must stay truthful.** `xcodebuild -only-testing` can return success with `Executed 0 tests`; these results are not enough to close R020.
- **The S01 relaunch regression is still real.** `testFixtureScanReviewRecoversDraftStateAfterRelaunch` depends on the People recovery row and review-state anchor surviving relaunch; UI refactors must preserve those semantics.
- **Trust surfaces must remain inspectable.** S02/S03 intentionally separated imported-source uncertainty from duplicate-match uncertainty; S04 should preserve that structure and stable identifiers.
- **Web companion should stay on existing data seams.** The web shell can become more premium, but must continue to read through the existing `renderPeoplePage`, `renderPersonDetailPage`, `renderCirclesPage`, and live people adapters.

## Common Pitfalls

- **Flattening trust into one beautiful hero card** — Avoid combining import diagnostics, ambiguous match review, and finalize readiness into a single aesthetic surface. S03 explicitly separated these because they represent different kinds of user trust.
- **Breaking test anchors while restyling** — Preserve identifiers like `recoveredDraftRow`, `draftReviewProcessingState`, `draftSourceProvenanceValue`, `draftMatchKeepSeparateAction`, `personDetailEvent`, and sync labels. Styling should wrap them, not rename them casually.
- **Mistaking selector-green for proof-green** — A command that ends with `Executed 0 tests` is not milestone evidence. Use the continuity script and suites that are known to execute.
- **Creating parallel design tokens on web and iOS** — The current systems are close in spirit but not centrally shared. S04 should align hierarchy and palette intentionally; do not introduce a third vocabulary.
- **Premium feel via decorative chrome only** — The roadmap’s Bento requirement is tied to real touched flows and reusable components. If the refresh does not improve hierarchy, calmness, and continuity legibility, it is cosmetic churn.

## Open Risks

- The mobile proof caveat may still dominate milestone-close status even after the refresh if the relaunch recovery test and selector/discovery issue remain unresolved.
- The web companion currently achieves the Bento feel largely inside `server.mjs`; if the real route modules diverge stylistically, browser/UAT may pass only on the lightweight shell rather than the long-term web architecture.
- `DraftReviewView` is already structurally dense. Over-styling it without reducing cognitive load could make the screen feel more premium visually but less usable operationally.
- The existing Bento primitives are sufficient for cards/sections, but there is no evidence yet of a richer shared typography system. If S04 pushes too far without new primitives, screens may feel “consistent but flat.”

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed at `/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md`) | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Frontend/web UI design | `frontend-design` (installed) | installed |
| Next.js / App Router patterns | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Node.js backend/web shell patterns | `wshobson/agents@nodejs-backend-patterns` | available — `npx skills add wshobson/agents@nodejs-backend-patterns` |

## Active Requirements Targeted

### R024 — Bento-guided premium UI refresh for M002 surfaces
- **Primary owner:** S04
- **Research implication:** The codebase already has Bento tokens and primitives on mobile plus a matching web shell. The slice should focus on consistent hierarchy, hero/status moments, restrained diagnostics cards, and preserved trust separation across touched capture/review/detail/sync/web surfaces.
- **Key risk:** Visual polish without coherent component reuse or without preserving the durable trust surfaces from S02/S03 will fail the requirement’s “premium, calm, intentional” bar.

### R019 — Production-ready backend continuity
- **Supported by S04**
- **Research implication:** S04 does not own the live adapter, but it owns the assembled milestone proof that the refreshed surfaces still sit on the real hosted continuity seam. The authoritative regression surface is `bash scripts/verify-s01-live-continuity.sh`.
- **Key risk:** Any refreshed web/mobile shell that bypasses or obscures the existing continuity/read-model seams weakens milestone proof even if the UI looks improved.

### R020 — Stable full-surface verification for capture, recall, and sync
- **Supported by S04**
- **Research implication:** S04 must be explicit that proof is partially constrained by a known selector/discovery quirk and a still-red relaunch regression. The slice should use actually executing tests and/or truthful replacement proof, not rely on class-path `-only-testing` outputs alone.
- **Key risk:** Overstating proof closure is more dangerous than leaving the caveat explicit.

## Verification Guidance for This Slice

Use these as the highest-signal proof surfaces during S04 execution:

- `bash scripts/verify-s01-live-continuity.sh` — authoritative cross-surface live continuity regression.
- `xcodebuild test ... -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests` — best current executing mobile UI surface for imported-source review and ambiguous-match trust cues.
- `xcodebuild test ... -only-testing:AllMyCirclesUITests/Capture/CaptureReviewFlowUITests` — necessary to check whether the relaunch recovery caveat improved or still remains explicit.
- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.test.js src/__tests__/people-live-continuity.test.js` — truthful node-based web continuity/read-model proof.
- Local browser/UAT against the web companion routes (`/people`, `/people/person-jordan`, `/circles`) — necessary for judging R024 premium-feel and hierarchy quality.

## Sources

- Existing research template structure and expected sections (source: `~/.gsd/agent/extensions/gsd/templates/research.md`)
- Installed frontend design skill guidance on bold, intentional UI direction and avoiding generic aesthetics (source: `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`)
- Mobile Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Touched M002 mobile surfaces and trust/state anchors (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Mobile UI proof surfaces and known relaunch caveat (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`)
- Lightweight web Bento shell and route hierarchy (source: `web-companion/server.mjs`)
- Web continuity/read-model proof surface (source: `web-companion/src/__tests__/people-sync-continuity.test.js`)
- Existing slice closeout intelligence about S04 ownership, proof honesty, and remaining caveats (source: `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`, `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md`, `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`)
