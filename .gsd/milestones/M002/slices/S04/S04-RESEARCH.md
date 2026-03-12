# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close delivery for **R019**, **R020**, and **R021**. The codebase is already substantially moved onto a Bento direction on both iOS and web: SwiftUI has a shared `BentoTheme` and card/field primitives, while the web companion already uses a matching `bento-shell` plus CSS token layer. That means S04 is not greenfield design exploration; it is an **assembly / truthfulness / gap-retirement** slice. The main research conclusion is that the visual system is mostly present, but the slice’s real delivery risk is whether milestone-close proof overstates what is actually executed.

The highest-risk requirement is still **R020**. S01 and S03 already recorded two separate verification caveats: the relaunch recovery regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`, and the generated-project `xcodebuild -only-testing` selector quirk that can return green output with `Executed 0 tests`. S04 therefore needs to treat `bash scripts/verify-s01-live-continuity.sh` as the most trustworthy integration proof, keep using executing mobile/web suites that touch the refreshed surfaces, and explicitly preserve caveat language in slice-close artifacts unless direct execution proves the caveats gone.

## Recommendation

Treat S04 as a **Bento assembly + milestone-proof honesty** slice, not a broad redesign. Reuse the existing shared Bento primitives and finish/verify the touched flows around them:

1. keep the mobile truth surfaces centered on `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, and `SyncStatusView`
2. keep the web truth surfaces centered on `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, and `app/(app)/circles/page.tsx`
3. anchor milestone proof to the already-executing hosted continuity script plus the targeted import/review/detail suites
4. do **not** claim R020 is retired unless the relaunch regression and seeded ambiguous-review regressions are actually fixed by execution

The strongest implementation posture is: **minimal new primitives, maximal reuse, preserve IDs, preserve diagnostics, verify against real seams**.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already codifies the design-direction palette, spacing, radii, confidence tones, and section/card/field surfaces used by the touched SwiftUI screens. |
| Shared web Bento shell | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` + `app/globals.css` | Already gives the companion a warm shell, hero layout, metrics, pills, panels, and list/timeline surfaces without inventing a second visual language. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Most trustworthy executed proof boundary for S04 because it runs real mobile and web continuity tests and reports phases separately. |
| Draft review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Already separates import trust, match trust, diagnostics, and finalize readiness — exactly the truth surface S04 must preserve. |
| Saved-memory continuity detail | `AllMyCircles/Features/People/Views/PersonDetailView.swift` + `PeopleOrganizationViewModel.PersonDetailSnapshot` | Already projects encounter/source/merge continuity into a stable UI/test surface; S04 should style around it, not re-derive it. |

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research target: confirm shared design-token/component wiring exists, identify touched surfaces, and note consistency risks.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports milestone-close proof by ensuring the Bento refresh does not break the hosted continuity seam.
  - Research target: identify the authoritative continuity proof and the exact supported entity boundary.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports this requirement but cannot claim it complete without retiring known caveats.
  - Research target: identify which proof surfaces truly execute, where false-green selector output can happen, and which red tests remain open.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 supports this by preserving and elevating the S02/S03 trust surfaces rather than flattening them during restyling.
  - Research target: identify the trust/diagnostic sections and IDs that must survive untouched.

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial paper in light mode, graphite in dark mode, restrained evergreen accent, one premium hero area per screen, minimal blue usage, and emphasis on spacing/material over loud color.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — already maps the design-direction palette into SwiftUI tokens (`canvas`, `elevated`, `subtle`, `evergreen`, `support`, `warm`, semantic success/warning/danger) plus shared spacing/radius scales.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI card/section/field/confidence primitives; this is the reuse point for S04 mobile work.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already organized around one hero plus grouped capture entrypoints; preserves identifiers like `quickAddEntryLink`, `emailSignatureEntryLink`, `phoneContactsEntryLink`, and `reviewCurrentDraftLink`.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — authoritative mobile review surface. Critical structure already exists:
  - hero/header
  - `Identity`
  - `Encounter context`
  - `Capture source` (`draftSourceProvenanceTitle`, `draftSourceProvenanceValue`, `draftSourceGuidanceText`, `draftImportDiagnosticsCard`)
  - `Possible existing matches` (`draftMatchSectionTitle`, `draftMatchGuidanceText`, `draftMatchCandidateCard_*`, `draftMatchKeepSeparateAction`, `draftMatchAmbiguousMessage`)
  - `Diagnostics`
  - `Finalize` (`draftFinalizeButton`)
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento structure and includes the critical recovery anchor `recoveredDraftRow`; this is central to the still-open relaunch regression.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory truth surface with stable IDs such as `personDetailView`, `personDetailEvent`, `personDetailMergeOutcome`, `personDetailSource_*`, and `personDetailSourceCaptureRow_*`.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — authoritative sync attention UI; preserves `syncStatusBadge`, `syncSummaryLabel`, `syncFailureCodeLabel`, and `syncRetryButton` while fitting the Bento hierarchy.
- `web-companion/app/globals.css` — already mirrors the design direction with serif display typography, warm paper/graphite tokens, halo backgrounds, elevated cards, and restrained accent use. Web S04 should extend this layer, not replace it.
- `web-companion/components/bento-shell.tsx` — reusable web app frame / hero shell; should remain the wrapper for refreshed companion routes.
- `web-companion/components/bento-primitives.tsx` — reusable web section header, metric card, status card, list card, pills, panels, and timeline.
- `web-companion/app/(app)/people/page.tsx` — already composes recent people, search results, sync state, and continuity diagnostics through the existing read-model seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — already composes merged identity, timeline continuity, and source continuity through the existing `getPersonDetail` seam.
- `web-companion/app/(app)/circles/page.tsx` — already shares the Bento shell and focuses on hierarchy/member count/retry-state surfaces.

## Verified Proof Surfaces and What They Mean

### Most trustworthy
- `scripts/verify-s01-live-continuity.sh`
  - Proven in S01 and rerun in later slices.
  - Best signal for S04 support of **R019** and milestone assembly because it executes mobile hosted contract checks, web live continuity checks, and a smoke phase separately.
  - Constraint: its hosted boundary is intentionally narrow — primarily the supported contact/source-capture continuity seam, not a full live write/read proof for every entity.

### Mobile proof surfaces that matter to S04
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Executes real import entrypoints and review UI surfaces.
  - Confirms S02/S03 trust surfaces survive the Bento refresh.
  - Especially important for `draftSource*`, `draftMatch*`, and `draftFinalizeButton` hooks.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
  - Authoritative proof for saved detail projection, including merge/source continuity.
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`
  - Authoritative proof for saved imported-source continuity.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
  - Important proof for draft-state and ambiguous-match behavior.

### Web proof surfaces that matter to S04
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - Proves authenticated synced recent people/search/circle/detail/failure diagnostics on the existing seam.
- `web-companion/src/__tests__/people-live-continuity.test.js`
  - Proves the live hosted read path and explicit continuity/auth/config failures.
- `cd web-companion && npm run test:e2e -- live-continuity`
  - In this repo, this is still a node-runner-backed truthful proof surface, not a browser-only harness.

## Constraints

- **Do not re-derive truth in views.** S03 explicitly moved matching authority and saved continuity truth into `RelationshipMemoryStore` plus projected detail/draft snapshots. S04 should style these surfaces, not invent new computed display logic.
- **Preserve stable accessibility identifiers.** Mobile verification depends on IDs already present in `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`.
- **Preserve trust separation.** S03 established a hard UX/testing boundary between import trust and match trust in separate review cards. S04 must not collapse them into one summary card.
- **Do not replace observability with styling.** Imported-source diagnostics, match attention state, sync failure codes, retry counts, and web structured continuity errors remain primary inspection surfaces.
- **Use the supported live boundary honestly.** S01 only proved a hosted contact/source-capture seam; S04 should not imply broader hosted proof than actually exists.
- **Treat class-path `-only-testing` carefully.** S01 and S03 both recorded that some selector shapes can return `Executed 0 tests`; green command output alone is not enough if execution count is zero.
- **The People recovery row is still a known fragile seam.** `recoveredDraftRow` is the user-facing recovery anchor, but the relaunch scan-draft test remains unresolved from S01.

## Common Pitfalls

- **Overstating R020 closure** — Avoid saying the milestone retired UI-proof caveats unless the relaunch regression and selector quirk are actually fixed by execution.
- **Collapsing trust cards during redesign** — Keep `Capture source` and `Possible existing matches` distinct in `DraftReviewView`; S03 made this separation explicit for both user trust and deterministic UI tests.
- **Breaking accessibility IDs while polishing copy/layout** — Many mobile proofs depend on exact identifiers like `draftMatchKeepSeparateAction`, `draftFinalizeButton`, `recoveredDraftRow`, and `personDetailEvent`.
- **Inventing a second Bento system on web** — Reuse `bento-shell.tsx`, `bento-primitives.tsx`, and `globals.css`; do not hand-roll per-page styles that drift from the shared token layer.
- **Treating web `test:e2e` like a browser harness assumption** — S01 already disproved that assumption in this repo. The truthful proof surface is the node-based runner mapping.
- **Confusing visual calm with reduced signal** — The design direction wants premium restraint, not removal of failure visibility. Diagnostics still need to be obvious and inspectable.

## Open Risks

- **R020 remains the biggest milestone-close risk.** The known relaunch regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still explicitly open from S01.
- **Targeted selector false-greens remain dangerous.** Any milestone-close statement based on selector-only green output could be misleading if execution count is zero.
- **Ambiguous-match seeded flow may drift.** `AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave` is a critical truth surface for S03/S04 support of R021 and must still land on the intended review UI.
- **Design refresh could become cosmetic churn.** If changes stop at shell polish without protecting the review/detail/sync truth surfaces, S04 would satisfy aesthetics but weaken milestone proof.
- **Cross-surface drift risk.** iOS and web already share a Bento direction conceptually, but they can drift if tokens/tones/hero composition are tweaked independently.

## Skill Discovery

Directly relevant core technologies for this slice are SwiftUI, Next.js App Router, and Playwright/browser verification patterns.

### Installed / available from system prompt
- **SwiftUI** — installed skill available at `/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md`
- **frontend-design** — installed skill available at `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`
- **playwright-dev** — installed skill available at `/Users/solvely/.agents/skills/playwright-dev/SKILL.md`

### Additional promising skills discovered (not installed)

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available — `npx skills add microsoft/playwright-cli@playwright-cli` |

## Notes from Loaded Skills / Guidance

- `frontend-design` reinforces that S04 should choose and maintain a clear aesthetic direction rather than generic polish. This aligns with `DESIGN_DIRECTION.md`: warm editorial paper, graphite restraint, evergreen accent, limited hero moments, and confidence via spacing/material rather than loud color.
- For this codebase specifically, the design system already exists, so the skill’s practical takeaway is **consistency and intentionality**, not radical stylistic experimentation.

## Implementation Guidance for S04 Execution

1. **Start from the existing Bento primitives, not from raw SwiftUI/CSS.**
2. **Audit every touched screen for one dominant hero/status moment.** This matches both the design direction and the S04 plan.
3. **Leave the proof hooks where they are.** If layout changes require moving IDs, preserve identifier values exactly.
4. **Use code inspection plus executing suites together.** Visual polish alone is not proof.
5. **Document caveats explicitly in all closeout artifacts.** S04 should separate:
   - what remains proven for R019
   - what is visually/projection-wise advanced for R021 and R024
   - what is still open for R020

## Sources

- Bento direction, palette, hierarchy, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Existing SwiftUI Bento token and primitive layer (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched-flow structure and stable IDs (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web shared shell/primitives and touched companion routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/globals.css`)
- S04 slice goals and proof boundary (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- Existing S04 closeout and remaining caveats (source: `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`)
- Placeholder UAT artifact still needing replacement (source: `.gsd/milestones/M002/slices/S04/S04-UAT.md`)
- Executing web continuity proof surfaces (source: `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`)
- Executing mobile import/review and relaunch proof surfaces (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`)
