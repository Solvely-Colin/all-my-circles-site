# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone assembly time. The slice is not greenfield design work: most of the Bento system is already present in code on both iOS and web, and the real research need is to identify where the assembled proof can still fail despite the visual refresh. The highest-value finding is that the repo already contains a coherent Bento token layer (`AllMyCircles/Features/Shared/Bento/*`, `web-companion/app/globals.css`, `web-companion/components/bento-*`) and the touched S04 surfaces are already routed through it. That means S04 execution should prioritize preserving truth surfaces, fixing verification drift, and proving the refreshed experience honestly rather than inventing a second design system.

The biggest milestone-close risk is still **verification truthfulness**, not styling. S01’s relaunch regression and Xcode `-only-testing` false-green/0-executed quirk remain real, and S04’s own summary shows the targeted mobile suite can still fail on ambiguous imported-draft review behavior. The safest S04 approach is to treat the hosted continuity script plus actually executing mobile/web suites as the authoritative proof boundary, keep all existing accessibility identifiers and persisted diagnostic surfaces stable, and explicitly document that R020 is still open unless direct execution proves otherwise.

## Recommendation

Take an **assembly-first, proof-preserving** approach:

1. Reuse the existing Bento tokens/primitives as the only styling contract.
2. Preserve the persisted S01–S03 truth surfaces verbatim: import diagnostics, match diagnostics, merge summaries, sync failure metadata, and web structured continuity errors.
3. Treat `bash scripts/verify-s01-live-continuity.sh` as the primary trustworthy integration proof.
4. Use targeted mobile UI tests only when they clearly execute real tests; do not rely on any green output that says `Executed 0 tests`.
5. For milestone-close language, separate:
   - what is proven for **R019**,
   - what is materially delivered for **R024**,
   - what remains open under **R020**,
   - and how S04 preserves/extends **R021** trust surfaces.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium visual system across iOS screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the approved warm-paper / graphite / evergreen palette from `DESIGN_DIRECTION.md` and gives reusable cards, sections, field surfaces, and badges. |
| Shared premium visual system across web routes | `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx` | Already mirrors the same token hierarchy and shell composition on the App Router side. |
| Hosted continuity verification | `scripts/verify-s01-live-continuity.sh` | Highest-signal, already-proven integration surface across mobile contract tests and web live continuity. |
| Imported-source and match-review trust UI | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Already separates import trust from match trust and exposes stable identifiers required by S02/S03 proof. |
| Saved merged-history inspection | `AllMyCircles/Features/People/Views/PersonDetailView.swift` + `PeopleOrganizationViewModel.PersonDetailSnapshot` | Already projects truthful saved-state continuity; avoids UI-local recomputation. |
| Web route composition in App Router | `web-companion/app/(app)/*` pages + `app/layout.tsx` | Matches Next.js App Router guidance: keep route structure/layout shared and keep pages on existing server-side seams. |

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary slice owner: **M002/S04**
  - Research focus: prove the touched mobile and web surfaces actually share one coherent Bento system and remain attached to real product flows, not screenshot polish.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Supporting slice: **M002/S04**
  - Research focus: ensure the visual refresh does not bypass or obscure the live hosted continuity seam already proven in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Supporting slice: **M002/S04**
  - Research focus: identify the remaining false-green / red-proof caveats and keep milestone-close claims honest.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Supporting slice: **M002/S04**
  - Research focus: ensure Bento restyling preserves the trust-separation and diagnostics surfaces S03 established.

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction. The implemented Bento palette in code directly matches the documented recommended palette, including warm editorial light mode and graphite/emerald dark mode.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS tokens for canvas/elevated/subtle/background, ink hierarchy, evergreen/support/warm accents, status colors, spacing, radius, and confidence/status tone mapping.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`. Reuse instead of introducing screen-local wrappers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already composed as a Bento screen with one hero moment, grouped launcher section, and preserved entrypoint identifiers (`quickAddEntryLink`, `emailSignatureEntryLink`, etc.). This is the pattern for launchers.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important S04 mobile truth surface. It preserves section-level separation for identity, encounter context, import trust, match trust, diagnostics, and finalize readiness. It already contains stable identifiers like `draftSourceGuidanceText`, `draftMatchSectionTitle`, `draftMatchGuidanceText`, and `draftFinalizeButton`.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already follows Bento structure for hero, recovery, recall, recent/results/empty states. Important recovery anchor: `recoveredDraftRow`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory presentation surface for encounter history, merge continuity, and source captures. It must keep detail identifiers stable even if visual hierarchy changes.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already demonstrates the desired status-heavy Bento pattern for failure visibility: hero, detail section, optional attention section, retry card.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — uses the same Bento primitives and contains stable UI-test summary count hooks.
- `web-companion/app/globals.css` — canonical web token source. Uses editorial display typography, warm paper background, restrained halo effects, card hierarchy, sticky top bar, pill tones, panel styles, and grid utilities.
- `web-companion/components/bento-shell.tsx` — shared app frame/top bar/hero shell. Follows the correct App Router shared layout pattern rather than duplicating shell markup per page.
- `web-companion/components/bento-primitives.tsx` — shared web section headers, status/metric/list cards, pills, panels, and timeline primitives. Prefer extension here over route-local components.
- `web-companion/app/(app)/people/[id]/page.tsx` — web detail page already consumes the existing people seam and presents merged identity, encounter continuity, and source continuity through Bento primitives.
- `web-companion/app/(app)/circles/page.tsx` — already demonstrates Bento shell + sync panel + metric cards + hierarchy list while preserving `getCircles`/`getSyncPanel` data seam.
- `scripts/verify-s01-live-continuity.sh` — authoritative integration regression for S04 because it executes real mobile and web hosted continuity checks.

## Verification and Proof Surfaces

### Most trustworthy
- `bash scripts/verify-s01-live-continuity.sh`
  - Best evidence for **R019** support in S04.
  - Future S04 work should run this before and after visual changes.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Best mobile end-to-end proof for S02/S03 surfaces inside the Bento review UI.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
  - Best non-UI truth surface for the detail projection S04 is styling.
- `cd web-companion && npm test -- --runInBand ...` and `npm run test:e2e -- live-continuity`
  - Best proof for keeping the web companion on the established read-model/live-continuity seam.

### Known weak or caveated
- `xcodebuild -only-testing:AllMyCirclesUITests/Capture/...`
  - Still subject to the S01 false-green / `Executed 0 tests` selector quirk.
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`
  - Still the known red relaunch regression from S01.
- S04 summary indicates a separate current failure on the targeted mobile suite:
  - `CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate`
  - `AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave`
  These can block milestone-close proof even if the visual refresh is complete.

## Constraints

- **Do not bypass the proven seams.** Mobile must continue to project persisted store/view-model truth; web must continue through `protectAppRoute`, `get*` data loaders, and the live/seed continuity seam.
- **Do not collapse trust surfaces.** S03 explicitly separated import trust from match trust in `DraftReviewView`; S04 should not replace that with a single summary banner.
- **Do not replace diagnostic truth with styling cues.** Failure visibility remains a requirement; keep sync failure summaries, match attention states, import diagnostics, and merge outcome summaries inspectable as text/state, not only color.
- **Do not remove or rename test anchors casually.** Existing UI tests depend on stable `accessibilityIdentifier` values. Apple’s SwiftUI `accessibilityIdentifier(_:)` is the correct tool for this and is already used widely here.
- **Stay attached to touched flows only.** R024 is scoped to M002-touched surfaces, not the whole app.
- **Use one shared system.** The design direction explicitly warns against ad hoc loud accents, gradient-heavy AI styling, and too many competing highlights.

## Common Pitfalls

- **Treating S04 as mostly visual polish** — It is actually a milestone assembly slice. Avoid work that looks better but weakens proof or obscures real runtime status.
- **Breaking UI tests by changing identifiers or view structure assumptions** — Preserve identifiers like `recoveredDraftRow`, `draftMatchSectionTitle`, `syncStatusBadge`, `recentPersonRow_*`, `circleDetailMemberCountLabel`, etc.
- **Assuming the Bento system still needs to be invented** — It already exists in both platforms. Reuse and extend, don’t fork.
- **Over-claiming R020 closure because some commands are green** — If an Xcode invocation reports `Executed 0 tests`, it is not sufficient proof.
- **Collapsing import and match trust into one card** — S03 made this a deliberate UX and verification separation.
- **Using web-only chrome that detaches from data seams** — The web companion routes should remain server-rendered App Router pages that fetch through the existing data boundary.
- **Adding decorative color noise** — `DESIGN_DIRECTION.md` explicitly rejects neon-heavy, candy-coated, and too-many-pill aesthetics.

## Open Risks

- **R020 may remain open even if R024 looks complete.** The main closure risk is failing or false-green mobile proof, not missing tokens.
- **Ambiguous-match review flow appears fragile.** S04 summary indicates the seeded ambiguous review path may no longer land on the intended review UI. That is a functional/proof regression, not a visual one.
- **Relaunch recovery remains a known weak point.** People recovery/relaunch still carries unresolved risk from S01.
- **Web and iOS Bento can drift subtly.** They are conceptually aligned, but separate token implementations mean spacing/radius/tone drift is possible if changed independently.
- **Dark mode / contrast regressions are easy to introduce.** SwiftUI and CSS token layers both support light/dark; changes should preserve adaptive contrast behavior.

## Technology and Skill Discovery

Directly relevant technologies for this slice:
- SwiftUI
- Next.js App Router
- Design-system / frontend UI composition

### Installed skills already available
- **`frontend-design`** — installed; directly relevant for the Bento premium refresh and warns against generic AI aesthetics.
- **`swiftui`** — installed; directly relevant for the iOS side of the touched S04 surfaces.
- **`vercel-react-best-practices`** — installed; relevant for React/Next.js implementation quality on the web companion.

### Additional promising skills discovered (not installed)

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discovered via `npx skills find "SwiftUI"` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | discovered via `npx skills find "SwiftUI"` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | discovered via `npx skills find "Next.js"` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | discovered via `npx skills find "Next.js"` |

Suggested install commands for user consideration only:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`

## Relevant Documentation Notes

### SwiftUI
Context7 docs confirm `accessibilityIdentifier(_:)` is the correct stable testing hook for SwiftUI views. That supports the existing repo pattern and reinforces that S04 should preserve identifiers instead of reworking tests around brittle labels.

SwiftUI docs also reinforce using adaptive color/dark-mode behavior rather than hardcoding one appearance. That aligns with the current `BentoTheme` implementation, which uses light/dark token pairs.

### Next.js
Next.js App Router docs support the pattern already used here:
- keep shared structural chrome in layouts/shells,
- keep pages as server components that fetch data directly,
- pass data into reusable UI components.

That matches the current `app/layout.tsx` + `components/bento-shell.tsx` + route `page.tsx` structure and should remain the pattern for S04 changes.

## Implementation Guidance for S04

1. **Use the existing Bento system as the contract.**
   - iOS: `BentoTheme.swift`, `BentoCard.swift`
   - web: `globals.css`, `bento-shell.tsx`, `bento-primitives.tsx`
2. **Keep one hero/status moment per screen/route.**
   This is already how `CaptureHomeView`, `PeopleHomeView`, `SyncStatusView`, and web Bento shell pages are structured.
3. **Preserve semantic hierarchy.**
   - Hero/status card
   - grouped sections
   - detailed cards/rows
   - diagnostics/action panel
4. **Treat diagnostics as first-class content.**
   Especially in `DraftReviewView`, `PersonDetailView`, and `SyncStatusView`.
5. **Verify with runtime-first commands.**
   Run the hosted continuity script and executing suites before trusting milestone-close claims.
6. **If S04 mobile proof remains red, document it plainly.**
   Do not let the visual refresh launder unresolved R020 gaps.

## Sources

- Design direction, palette, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Shared iOS Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Touched mobile flows and stable identifiers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`)
- Existing UI-proof surfaces and caveats (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AdditionalIngestionSourcesUITests.swift`, `ContextualRecallUITests.swift`, `AccountSyncStatusUITests.swift`, `CirclesAndHistoryUITests.swift`)
- Existing web Bento shell/primitives and route composition (source: `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx`, `app/(app)/people/[id]/page.tsx`, `app/(app)/circles/page.tsx`)
- Authoritative slice plan and closeout boundary (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`, `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`)
- SwiftUI accessibility identifier guidance (source: Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router shared layout/server page patterns and Jest testing examples (source: Context7 `/vercel/next.js`)
