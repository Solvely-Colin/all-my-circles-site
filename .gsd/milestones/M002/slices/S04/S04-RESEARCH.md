# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone assembly time. Based on the shipped S01–S03 code, the slice is not greenfield design work: the iOS product already has a meaningful Bento token/component layer (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`) applied across the most important touched mobile surfaces, while the web companion has parallel Bento primitives and a shell. The real S04 job is therefore to **finish visual/system alignment across the remaining touched mobile + web flows and then produce truthful assembled proof that the milestone works as one system**.

The biggest delivery risk is not “lack of tokens”; it is **proof honesty and coherence**. S01 explicitly left two verification caveats in place: the broad iOS relaunch regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) and the still-fragile targeted `xcodebuild -only-testing` selector behavior that can report success with `Executed 0 tests`. S04 research should therefore bias toward a milestone-close strategy that combines: (1) the already-trustworthy hosted continuity script, (2) explicitly named mobile UI suites that demonstrably execute, and (3) artifact-backed visual inspection of the Bento-refreshed touched flows instead of pretending the old selector caveat has vanished.

## Recommendation

Take S04 as a **design-system completion + assembled proof** slice, not a screen-by-screen redesign spree.

Recommended execution order:
1. **Audit touched surfaces against the existing Bento system** and close the obvious holdouts first. On iOS, the largest visual inconsistency is that the dedicated import entry screens (`EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`) still use plain `Form` sections and system secondary/red styling rather than the Bento surfaces now used by `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`.
2. **Align web companion surfaces with the same token language and the design boards** (`screens/bento-web-dashboard-screen.svg`, plus the scan/contact memory boards as reference for hierarchy and restraint). The web already has `bento-primitives.tsx` and `bento-shell.tsx`; S04 should reuse those instead of inventing new wrappers.
3. **Preserve stable UI-test identifiers while refreshing visuals.** The current iOS UI suites assert identifiers such as `emailSignatureEntryLink`, `draftFinalizeButton`, `recoveredDraftRow`, `syncStatusBadge`, and `personDetailEvent`. S04 should style around these anchors, not rename them casually.
4. **Close milestone proof with truthful command boundaries.** Keep `scripts/verify-s01-live-continuity.sh` as the integration backbone for R019. For R020 support, prefer commands/suites known to execute real tests, and call out any remaining selector caveat directly in milestone evidence.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS Bento theming for touched M002 screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the approved palette, spacing, status tones, and shared card/section/field patterns aligned to `DESIGN_DIRECTION.md`. |
| iOS review/detail trust presentation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` and `AllMyCircles/Features/People/Views/PersonDetailView.swift` | S03 already separated import trust vs match trust and projected saved merge/source truth. S04 should style these surfaces further, not replace the truth model. |
| Web Bento shell/layout primitives | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Gives a parallel design vocabulary for hero cards, section headers, pills, panels, and timeline/list surfaces without diverging from the milestone design language. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the highest-signal, already-proven integration script spanning mobile contract checks + web live continuity checks. |
| Live web continuity adapter and diagnostics | `web-companion/lib/data/live-people.ts` | Already exposes structured failure codes (`sync.live.*`) and should remain the authoritative continuity inspection surface for milestone proof. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative iOS token layer. Palette values match `DESIGN_DIRECTION.md` closely; this is the right place for any token-level refinement rather than per-screen color literals.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS primitives for hero cards, sections, confidence badges, and field surfaces. Reuse for all S04-touched iOS visual work.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — strong example of Bento hero + launcher treatment. This is already close to S04’s intended mobile premium direction and can serve as the benchmark for other capture-adjacent screens.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — core milestone review surface. It already contains separate sections for identity, encounter context, import trust, match trust, diagnostics, and finalize readiness, with stable identifiers used by UI tests.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento hero/sections and exposes the critical recovery row (`recoveredDraftRow`) needed for the unresolved relaunch proof path.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory truth surface for S03/S04 because it exposes merge outcome and multi-source continuity without requiring store introspection.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already a polished Bento-based sync attention surface and likely needs only refinement, not restructuring.
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift` — currently plain `Form` UI with system styling; likely first mobile Bento-refresh target.
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` — also plain `Form`; contains deterministic validation messaging and identifiers that must survive any refresh.
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` — plain `Form` plus permission-state handling; visually out of step with the rest of the touched S02/S03 capture flow.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest mobile UI proof for S02/S03 flows. Confirms identifiers and behavioral assertions that S04 styling must preserve.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the still-red relaunch recovery test. This is the main milestone proof caveat inherited from S01.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — stable sync status UI anchor suite for R020 support on the sync surface.
- `web-companion/components/bento-primitives.tsx` — web equivalents for section headers, status cards, metric cards, pills, panels, and timeline surfaces.
- `web-companion/components/bento-shell.tsx` — app frame + hero shell. Reuse this before adding any new web framing components.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — executable read-model entrypoint that assembles recent people, circles, sync panel, search results, and person detail access from a session/seed.
- `web-companion/lib/data/people.ts` — seed/live runtime selector. Important for S04 because the milestone-close proof must keep using the live runtime seam rather than drifting back to seed-only behavior.
- `web-companion/lib/data/live-people.ts` — structured live runtime adapter. Keep its error codes visible in any web continuity/empty/error state work.
- `screens/bento-web-dashboard-screen.svg` — primary reference for web layout hierarchy: calm shell, one strong hero moment, restrained stats, structured lists, and warm/light editorial surfaces.
- `screens/bento-scan-review-screen.svg` — reference for the review flow hierarchy: large calm capture area, strong primary CTA, gentle pills, and draft-first messaging.
- `screens/bento-contact-memory-screen.svg` — reference for person detail hierarchy and “context stays with the person” framing.

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owning slice: `M002/S04`
  - What research says S04 must cover: the mobile and web surfaces materially touched by M002, not generic app-wide polish.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 support role: preserve and demonstrate the live mobile/backend/web continuity path in final assembled proof.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 support role: either retire remaining proof caveats or explicitly replace them with stronger, truthful milestone-close evidence.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 support role: preserve and visually elevate the already-shipped review/confidence/match trust surfaces without flattening them.

## Constraints

- The product remains **local-first**. S04 must not make premium visual refreshes depend on network availability, hosted auth, or live sync success.
- S04 should style **real touched flows**, not screenshots only. Roadmap/context explicitly rejects cosmetic-only churn disconnected from reusable components.
- `BentoTheme` already mirrors the approved palette from `DESIGN_DIRECTION.md`; token changes should stay restrained and systemized, not reopen the direction.
- iOS UI test anchors are part of the slice boundary. Existing identifiers in capture/review/people/sync flows should be preserved wherever possible to avoid destabilizing already-shipped suites.
- The web companion’s truthful executable proof is **node-based tests**, not a browser E2E harness. S04 proof should not assume a Playwright/browser stack exists just because the script name says `test:e2e`.
- The hosted continuity boundary is still intentionally narrow: **contact/source-capture continuity** is the proven surface from S01. S04 should not overclaim broader hosted entity coverage.
- The relaunch recovery path remains fragile. Any visual changes to `PeopleHomeView` recovery UI must avoid hiding or weakening `recoveredDraftRow` and the “resume unfinished draft” affordance.

## Common Pitfalls

- **Restyling plain import forms without preserving test hooks** — `EmailSignatureImportView`, `LinkedInImportView`, and `PhoneContactImportView` look like the best S04 refresh targets, but their controls are directly exercised by `AdditionalIngestionSourcesUITests`. Preserve identifiers like `emailSignatureInputField`, `linkedInURLImportField`, and `phoneContactFixtureRow_Priya-Shah`.
- **Flattening trust surfaces into one generic card** — S03 explicitly separated import trust and match trust in `DraftReviewView`. Don’t collapse them during visual cleanup; that would undermine validated R021 behavior and S03 decision D047.
- **Assuming targeted `-only-testing` success means real execution** — S01/S03 both documented that some commands still report `Executed 0 tests`. Any S04 closeout proof must distinguish between compile-success selectors and real executed suites.
- **Introducing ad hoc web styles outside Bento primitives** — the web already has `bento-shell.tsx` and `bento-primitives.tsx`. New one-off wrappers would increase divergence between mobile and web instead of proving a coherent system.
- **Over-highlighting every card** — `DESIGN_DIRECTION.md` is explicit: one premium hero area per screen, fewer colored pills, calm surfaces, and premium restraint. The existing SwiftUI code already trends this way; S04 should continue it.

## Open Risks

- The unresolved `testFixtureScanReviewRecoversDraftStateAfterRelaunch` regression can still block a fully caveat-free milestone proof if not fixed or truthfully superseded.
- The import entry views may be visually inconsistent enough with the rest of the Bento surfaces that the milestone could feel only partially refreshed even if the core review/detail screens look polished.
- Web companion proof may remain too “contract-test-only” unless S04 also provides a human-inspectable assembled artifact or verified local rendering pass for the Bento-aligned workspace shell.
- Because mobile and web have parallel but separate Bento implementations, token drift can creep in unless S04 explicitly compares palette/hierarchy usage across both surfaces.

## Skill Preferences / Installed Skills to Use

Directly relevant installed skills already available in system context:
- **`frontend-design`** — relevant for Bento polish decisions on web and for keeping the visual direction intentional rather than generic.
- **`design-motion-principles`** — potentially useful if S04 adds motion/transition polish, especially to ensure restraint and avoid gratuitous animation.
- **`swiftui`** — directly relevant to the iOS half of this slice.
- **`vercel-react-best-practices`** — already installed and directly relevant to any React/Next-based web companion changes.

Research implication: S04 execution should prefer these installed skills over discovering unrelated ones.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | installed: `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| React / Next.js | installed: `vercel-react-best-practices` | installed |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser automation | installed-adjacent: `playwright-dev` | installed |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Suggested Slice Focus Areas

### 1. Highest-value iOS design completion targets
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift`
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift`
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift`

Why: these are the biggest obvious visual holdouts versus the Bento surfaces already used elsewhere in M002.

### 2. Assembled mobile proof surfaces
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` (not re-read here because it was preloaded in milestone context, but it remains part of the R020 target area)

Why: these collectively cover capture/import, draft review/recovery, sync status, and recall — the milestone’s touched user-facing proof surface.

### 3. Assembled web proof surfaces
- `web-companion/src/__tests__/people-live-continuity.test.js`
- `web-companion/src/support/renderPeopleSyncCompanion.ts`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`

Why: these are the current live continuity + rendered workspace composition surfaces and the right place to prove Bento-aligned companion hierarchy.

## Verification Strategy Guidance for S04

Use a two-layer proof model:

1. **Executable integration backbone**
   - Keep `bash scripts/verify-s01-live-continuity.sh` as mandatory evidence for R019 support.
   - Re-run mobile UI suites that are known to execute real tests, not just selector shapes that may return 0-run success.

2. **Truthful assembled visual proof**
   - For iOS: use the existing UI-test identifiers and, if needed, screenshots/artifacts to show Bento consistency across capture launcher, import entry, draft review, people/recovery/detail, and sync.
   - For web: use the existing node rendering/test path and a local browser verification only if a real local page is running; otherwise keep proof grounded in the current executable surfaces.

If the relaunch regression remains unresolved at slice close, S04 should explicitly state that milestone proof is strong on hosted continuity + additional ingestion + review/match/detail + sync surfaces, with the relaunch caveat remaining as the sole residual R020 limitation.

## Sources

- Design direction and palette/token constraints (source: `DESIGN_DIRECTION.md`)
- iOS Bento token/component system and touched M002 surfaces (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Visual inconsistency targets for S04 refresh (source: `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift`, `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift`, `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift`)
- Current mobile proof surfaces and fragile relaunch gap (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Hosted continuity script and truthful web live continuity path (source: `scripts/verify-s01-live-continuity.sh`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, `web-companion/src/__tests__/people-live-continuity.test.js`, `web-companion/package.json`)
- Web Bento primitives and shell (source: `web-companion/components/bento-primitives.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/src/support/renderPeopleSyncCompanion.ts`)
- Bento visual references for layout/hierarchy (source: `screens/bento-web-dashboard-screen.svg`, `screens/bento-scan-review-screen.svg`, `screens/bento-contact-memory-screen.svg`)
- External skill discovery results (source query: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "React"`, `npx skills find "Playwright"`)
