# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and supports **R019 — Production-ready backend continuity**, **R020 — Stable full-surface verification for capture, recall, and sync**, and **R021 — Higher-quality capture review, enrichment, and draft confidence handling** at assembled-milestone proof time. Based on the current codebase, S04 is not starting from zero on design: both iOS and web already contain a real Bento vocabulary (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, `bento-shell`, `bento-primitives`) and multiple touched M002 surfaces are already partially or substantially using it. The slice risk is therefore less about inventing a design system and more about **making the Bento system coherent across all touched capture/review/detail/sync/workspace flows, then proving it truthfully end to end**.

The biggest execution risk is proof integrity, not styling mechanics. S01 explicitly left two verification caveats alive: one real red relaunch regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) and one broader Xcode selector/discovery quirk where targeted `-only-testing` commands can return success with `Executed 0 tests`. S03 reinforced that the most trustworthy milestone integration proof remains `scripts/verify-s01-live-continuity.sh`, while match/review truth now lives in persisted draft and person-detail projections rather than ad hoc UI summaries. S04 should therefore treat design refresh and proof assembly as one job: style the **already-proven truth surfaces**, avoid new parallel presentation models, and use verification commands that explicitly distinguish “executed real tests” from “selector-green but untrustworthy.”

## Recommendation

Take a **component-first, proof-led Bento consolidation approach**:

1. **Do not invent a new visual abstraction layer.** Reuse and extend the existing mobile Bento primitives and web Bento shell/primitives.
2. **Refresh only the milestone-touched user journeys**: mobile capture home, draft review, people home/recovery/recall, person detail, sync status; web people overview, person detail, and circles/workspace surfaces.
3. **Bind the refresh to real data and trust surfaces** established in S01–S03: imported-source diagnostics, match-review state, merge outcome summaries, sync failure metadata, and live continuity read-model data.
4. **Close S04 with truthful assembled proof**, likely anchored on:
   - `bash scripts/verify-s01-live-continuity.sh`
   - executed mobile UI tests that actually run (not just selector success)
   - web node continuity tests
   - artifact-level checks/screenshots showing Bento consistency across touched surfaces.

Most importantly, S04 should **not claim R020 is retired unless the final proof text differentiates actual executed UI evidence from the still-fragile selector surface**. If the selector quirk cannot be fully fixed in-slice, the assembled proof should route around it with stronger, truthful commands and explicit evidence.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium visual language on iOS | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` | Tokens, tones, spacing, radii, field confidence, and section/card patterns already exist and are used across People/Capture surfaces. |
| Shared premium visual language on web | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Existing shell, panels, pills, cards, metrics, and timeline patterns already shape the web companion. |
| Match/review trust presentation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust vs match trust with stable identifiers; S04 should style and verify this rather than redesign the logic surface. |
| Saved-memory merged-history inspection | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView.swift` | S03 established this as the durable saved-memory truth surface; do not reconstruct merge/source continuity in a view-local way. |
| Live continuity integration proof | `scripts/verify-s01-live-continuity.sh` | This is the highest-signal truthful integration surface across mobile/backend/web and should remain the milestone spine. |
| Web live/seed runtime routing | `web-companion/lib/data/people.ts` + `live-people.ts` | Runtime seam already preserves deterministic seed mode and explicit live mode; S04 should consume it, not bypass it. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento tokens. Contains palette, spacing, radius, field confidence, and status tone definitions. This is the obvious place to centralize any additional M002 token refinements instead of scattering raw colors or spacing constants.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical iOS structural primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`). Follow this composition model for any additional touched mobile surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already substantially Bento-ized, with hero card, launcher section, and typed import/scanning entrypoints. S04 likely needs polish and consistency work here rather than structural replacement.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most important M002 trust surface. Already uses Bento sections/cards and exposes stable accessibility IDs for processing state, source trust, match trust, diagnostics, and finalize controls. This is the strongest candidate for milestone visual proof on mobile.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento layout for recovery, recall, recent people, and results. Critically, the unresolved scanned-draft recovery anchor is here via `recoveredDraftRow`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already uses Bento hero/sections/cards and renders S03’s merge continuity plus source captures. This is the canonical saved-memory proof surface for S04.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — authoritative sync state derivation for mobile. Any Bento refresh of the sync screen must stay downstream of this derived status snapshot rather than recomputing logic in view code.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — not preloaded, but repo search confirms it exposes `syncStatusBadge`; this is one of the key verification anchors for mobile sync proof.
- `web-companion/components/bento-shell.tsx` — top-level web frame with nav, hero, and consistent app chrome. Use this rather than page-specific shells.
- `web-companion/components/bento-primitives.tsx` — shared web primitives for section headers, status cards, metric cards, list cards, pills, panels, and timelines.
- `web-companion/app/(app)/people/page.tsx` — assembled web overview already uses Bento shell + metrics + continuity + read-model list surfaces. It is directly relevant to R024 and assembled proof.
- `web-companion/app/(app)/people/[id]/page.tsx` — web detail surface already projects merged identity, timeline, and source continuity from `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — repo search shows Bento usage and explicit “shared tokens” copy, so S04 should include this in visual consistency review if circles remains a touched route.
- `web-companion/lib/data/people.ts` — central seed/live continuity seam and seed snapshot contract for people/circles/detail/search/sync panel data.
- `web-companion/lib/data/live-people.ts` — structured live runtime error and fetch shape validation surface. This matters because S04 proof should preserve diagnosable failure states, not prettify them away.
- `web-companion/lib/auth/session.ts` — explicit session gate for companion routes. The Bento refresh should not weaken auth/error clarity.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — authoritative current red path for relaunch recovery proof. S04 must account for this in milestone verification.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — real mobile recall proof surface. Notably expects `personDetailEncounterHistorySection`, but current repo search only confirms several other IDs; this may indicate either a missing identifier or a latent mismatch worth checking during implementation.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — mobile sync UI proof surface; targets seeded local-only/healthy/attention-needed states.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `people-live-continuity.test.js` — most important current web proof surfaces for seeded and live continuity behavior.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - The codebase already has Bento primitives on both mobile and web, so the remaining requirement is coherence, premium quality, and truthful evidence across touched M002 flows.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports this by proving the assembled mobile/backend/web flow still reads/writes through the live seam and that the refreshed UI still surfaces real continuity state.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports this by assembling milestone-close proof and either retiring or truthfully replacing the remaining selector/0-executed caveats.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 needs to preserve and present those trust surfaces clearly in the refreshed UI.

## Constraints

- **Do not replace the local-first architecture.** S04 consumes S01’s live runtime seams; it must not make backend availability a prerequisite for useful local capture.
- **Do not bypass existing truth boundaries.** Mobile truth lives in `RelationshipMemoryStore`, `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, and `SyncStatusViewModel`; web truth lives in `lib/data/people.ts` and `live-people.ts`.
- **Do not flatten trust signals into cosmetics.** Imported-source diagnostics, match review state, merge outcomes, and sync failures are product trust surfaces and must stay explicit.
- **Do not assume targeted Xcode selectors are truthful.** Both S01 and S03 record that some `-only-testing` invocations can succeed with `Executed 0 tests`.
- **Do not let web refresh diverge from runtime seam choices.** Seed/live selection in `web-companion/lib/data/people.ts` is an explicit contract; page code should keep reading through it.
- **Do not create separate mobile and web token dialects unnecessarily.** There is already a Bento palette vocabulary on iOS and a Bento component vocabulary on web; S04 should converge semantics rather than fork them.

## Common Pitfalls

- **Treating S04 as pure polish** — Avoid screenshot-only refresh work. The requirement is not “looks nicer”; it is “Bento-guided premium UI refresh for touched real flows,” which includes trust and continuity surfaces.
- **Building new view-local status logic** — Sync status, match trust, and person-detail continuity already have authoritative sources. Recompute nothing in views that a view model or seam already owns.
- **Claiming R020 from selector-green runs** — A passing `xcodebuild -only-testing` line is insufficient if it executed zero tests. Record actual executed proof separately.
- **Breaking accessibility anchors while restyling** — The UI tests rely on stable IDs like `draftFinalizeButton`, `recoveredDraftRow`, `peopleRecallResultsHeader`, `syncStatusBadge`. Premium restyling must preserve these anchors.
- **Overfitting web pages to seed data copy** — The web companion already supports `live-continuity`. Design work should preserve both seeded contract tests and live runtime behavior.
- **Letting recovery remain visually or structurally secondary** — The unresolved relaunch proof is tied to the People recovery surface. If S04 heavily refactors that area, it could either fix or worsen the S01 blocker.

## Open Risks

- **Recovery regression remains the most important unresolved mobile blocker.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still red, and the recovery surface lives on a page S04 is likely to style.
- **A latent recall UI identifier mismatch may exist.** `ContextualRecallUITests` expects `personDetailEncounterHistorySection`, but repo search did not find that identifier in the currently read files. This needs validation before S04 claims broad recall proof.
- **Current Bento implementation may still be token-light.** iOS has a palette and primitives, but no obvious typography scale, motion tokens, elevation taxonomy, or cross-platform token mapping yet. S04 may need modest expansion of shared tokens to avoid one-off polish.
- **Web proof is strong functionally but not necessarily artifact-rich.** Node tests prove continuity logic but not visual Bento coherence. S04 may need browser or snapshot evidence in addition to existing node tests.
- **The web and iOS Bento systems are conceptually aligned but not formally shared.** There is a real risk of “close enough” drift unless S04 documents or codifies semantic mapping between tones/cards/pills/sections.

## Likely Implementation Implications for S04

1. **Audit and normalize Bento primitives before page-level edits.**
   - iOS: likely refine `BentoTheme` and `BentoCard`/`BentoSection`/`BentoFieldSurface` first.
   - Web: likely refine `bento-shell` and `bento-primitives` first.

2. **Focus on these primary assembled user surfaces:**
   - Mobile: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`.
   - Web: `people/page.tsx`, `people/[id]/page.tsx`, `circles/page.tsx`.

3. **Use S03’s trust split as a design organizing principle.**
   - Import trust card
   - Match trust card
   - Finalize/continuity card
   - Saved detail / merge continuity / source evidence cards

4. **Treat recovery and sync attention as premium states too.**
   Bento quality should apply not only to happy paths, but also to:
   - unfinished draft recovery
   - ambiguous match review
   - sync attention/failure summaries
   - empty/no-match recall states.

5. **Assembled milestone proof should likely include both logic-proof and visual-proof artifacts.**
   The current repo has strong executable logic proof but thinner visual proof. S04 may need screenshots or browser/mobile artifact capture tied to the refreshed flows.

## Skill Discovery

Installed skills already directly relevant:

- `frontend-design` — directly relevant for the Bento-guided premium refresh, especially for web page hierarchy and non-generic visual direction.
- `building-components` — directly relevant for reusable Bento primitives, accessibility preservation, and token/component work.
- `vercel-react-best-practices` — directly relevant for the Next.js/web-companion side.
- `swiftui` — directly relevant for the iOS/SwiftUI refresh.

Promising non-installed skills discovered with `npx skills find` (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | promising, not installed (`npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`) |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | promising, not installed (`npx skills add twostraws/swiftui-agent-skill@swiftui-pro`) |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | promising, not installed (`npx skills add wshobson/agents@nextjs-app-router-patterns`) |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | promising, not installed (`npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`) |
| iOS / XCTest UI testing | `vasilyu1983/ai-agents-public@qa-testing-ios` | low-install but directly relevant, not installed (`npx skills add vasilyu1983/ai-agents-public@qa-testing-ios`) |
| Design tokens | `dylanfeltus/skills@design-tokens` | promising, not installed (`npx skills add dylanfeltus/skills@design-tokens`) |

Notes:
- No external search was needed for SwiftUI, Next.js, or design-token fundamentals because installed skills already cover the core work and repo patterns are clear.
- XCTest-specific skill discovery quality was weak/low-install, which reinforces relying primarily on repo truth and existing UI-test patterns.

## Sources

- M002 roadmap, context, decisions, and requirements from preloaded milestone material.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — existing iOS token vocabulary and tone model.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS card/section/field primitives.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — current Bento launcher and in-progress draft-resume surface.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — current trust-separated review UI with stable verification anchors.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — current recovery/recall/recent-people Bento surface and recovery anchor.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-memory Bento detail with merge/source continuity.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — authoritative mobile sync status derivation.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — unresolved relaunch proof blocker and current quick-add proof.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — recall proof contract and potential identifier mismatch to verify.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — sync seeded-state proof contract.
- `web-companion/components/bento-shell.tsx` — shared web app frame and hero shell.
- `web-companion/components/bento-primitives.tsx` — shared web Bento primitives.
- `web-companion/app/(app)/people/page.tsx` — current Bento overview page tied to sync/read-model seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — current Bento person-detail page tied to detail/read-model seams.
- `web-companion/lib/data/people.ts` — seed/live continuity seam and companion data contract.
- `web-companion/lib/data/live-people.ts` — structured live continuity runtime and error handling.
- `web-companion/lib/auth/session.ts` — authenticated route/session seam.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `people-live-continuity.test.js` — current seeded/live web continuity verification surfaces.
- `~/.gsd/agent/extensions/gsd/templates/research.md` — research output template.
- Installed skills read: `frontend-design`, `building-components`, `vercel-react-best-practices`.
- Skill discovery commands run: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "XCTest UI testing"`, `npx skills find "design tokens"`.
