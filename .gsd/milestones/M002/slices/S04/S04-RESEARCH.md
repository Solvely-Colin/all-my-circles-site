# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 directly** and supports **R019**, **R020**, and **R021** at milestone-assembly time. The codebase already contains a substantial Bento foundation on both platforms: SwiftUI has `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface`, while the web companion has `globals.css`, `bento-shell.tsx`, and `bento-primitives.tsx`. Research therefore points away from creating a new design system and toward **finishing, tightening, and proving the existing one truthfully** across the touched M002 surfaces.

The main implementation risk is not “how to make it look Bento.” It is **how to preserve proof surfaces while refreshing composition**. The mobile surfaces already carry many stable accessibility identifiers used by real UI tests (`draftSourceProvenanceValue`, `draftFinalizeButton`, `recoveredDraftRow`, `syncStatusBadge`, etc.), and the web companion already depends on stable App Router route output and node-based contract tests rather than a browser-only harness. S04 should treat those identifiers, read-model seams, and hosted continuity commands as immovable constraints. Visual improvements must wrap them, not replace them.

The main milestone risk that remains is still **R020**. S01/S03 forward intelligence remains accurate: the hosted continuity script is the most trustworthy executed proof surface, while targeted `xcodebuild -only-testing` remains fragile and can false-green with `Executed 0 tests`. Additionally, the preexisting relaunch regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still the most visible open mobile caveat. S04 can materially advance the milestone, but it should not claim R020 closure unless execution directly retires those failures.

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owning slice: **M002/S04**
  - Research implication: S04 must prove a coherent shared Bento system across touched mobile and web surfaces, not isolated restyling.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Support role: S04 must not regress the hosted mobile/backend/web continuity seam established in S01.
  - Research implication: keep using `bash scripts/verify-s01-live-continuity.sh` as the highest-signal regression check.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Support role: S04 must preserve or strengthen truthful proof surfaces and explicitly retain caveat language where proof is still incomplete.
  - Research implication: preserve stable accessibility identifiers and do not rely on selector-only green outputs.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Support role: S04 must preserve the separate import-trust / match-trust / finalize-readiness surfaces created in S03.
  - Research implication: no blended “pretty summary” UI that collapses these trust boundaries.

## Recommendation

Take a **preservation-first assembly approach**:

1. **Reuse the existing Bento primitives** on both platforms instead of creating a new theme layer.
2. **Refresh only the milestone-touched surfaces** called out in the S04 plan:
   - iOS: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, `SyncStatusView`
   - web: `app/layout.tsx`, `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, `app/(app)/circles/page.tsx`
3. **Preserve all test identifiers and semantic data seams** while improving hierarchy, spacing, hero emphasis, and card composition.
4. **Close with truthful proof**, centered on the hosted continuity script and actually executing mobile/web suites; do not overclaim resolution of the relaunch/selector issues.

This approach best satisfies R024 without destabilizing R019/R020/R021.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile visual tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already encodes the palette and hierarchy from `DESIGN_DIRECTION.md`; avoid duplicating color/spacing logic. |
| Shared mobile card/section/field styling | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Already wraps sections and fields in the intended Bento style and reduces per-screen styling drift. |
| Shared web shell and premium frame | `web-companion/components/bento-shell.tsx` + `web-companion/app/globals.css` | Already establishes the editorial-paper Bento shell and top-level route hierarchy for the companion. |
| Shared web pills/panels/metrics/lists/timeline | `web-companion/components/bento-primitives.tsx` | Keeps route pages composition-only and prevents duplicated card/list/status markup. |
| Hosted continuity regression proof | `scripts/verify-s01-live-continuity.sh` | Strongest truthful milestone integration signal; separates mobile, web, and smoke phases. |
| Saved merge/source continuity projection | `PeopleOrganizationViewModel.PersonDetailSnapshot` consumed by `PersonDetailView.swift` | S03 already made this the authoritative detail truth surface; don’t re-derive data in views. |
| Review trust separation | `DraftReviewView.swift` existing sections (“Import trust”, “Match trust”, “Diagnostics”, “Finalize”) | These sections are already aligned with R021 and test hooks; Bento work should refine composition, not collapse them. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm editorial paper in light mode, graphite/emerald in dark mode, restrained heroes, minimal accent usage, no generic neon AI styling.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS palette, spacing, radius, confidence, and status tone tokens already aligned to the design doc.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`) that should remain the main composition layer.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already reworked into a hero + launcher structure; likely needs refinement, not replacement.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — critical truth-preserving surface; contains stable sections and IDs for source provenance, match review, diagnostics, and finalize state.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento sections for recovery, recall, recent people, and results; best candidate for spacing/hierarchy tuning.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects merge continuity, encounter timeline, and source capture summaries; preserve identifiers like `personDetailSourceKind_*`, `personDetailMergeOutcome`, `personDetailEncounterRow_*`.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already expresses attention and retry surfaces in Bento form; keep failure details visually subordinate to the hero while preserving exact labels/IDs.
- `web-companion/app/globals.css` — source of truth for the companion token palette and shell styling; rooted in App Router global CSS, which Next.js supports in the root layout.
- `web-companion/components/bento-shell.tsx` — shared route frame with persistent topbar and hero shell; use it consistently instead of route-specific wrappers.
- `web-companion/components/bento-primitives.tsx` — route-level building blocks for cards, list sections, timeline, panels, and pills.
- `web-companion/app/(app)/people/page.tsx` — good reference for Bento companion composition on top of existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — authoritative web detail route consuming `getPersonDetail`; preserve this seam when styling merged profile/timeline/source continuity.
- `web-companion/app/(app)/circles/page.tsx` — already demonstrates companion shell reuse and sync panel continuity messaging.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — most important executing mobile proof surface for S02/S03/S04 touched review flows.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — stable proof for sync status UI identifiers on the refreshed sync screen.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — verifies people/recall/detail navigation surfaces that Bento refresh must preserve.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still includes the unresolved relaunch regression; do not assume styling work fixes it.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — truthful contract proof for synced people/circles/detail/search/failure diagnostics through node tests.
- `web-companion/src/__tests__/people-live-continuity.test.js` — actual executable live-continuity test mapped by the runner from the `.integration.tsx` plan name.

## Key Technologies and Skill Discovery

Directly relevant technologies for S04:
- SwiftUI
- Next.js App Router
- Playwright/browser verification (supporting only, for local UI checks)

Installed / already available skills from system prompt:
- **frontend-design** — installed and directly relevant for premium UI refresh work.
- **swiftui** — installed and directly relevant for SwiftUI view/system work.

Promising external skills discovered (do not install automatically):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | found via `npx skills find`, promising (8K installs) |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | found via `npx skills find`, promising (2.8K installs) |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | found via `npx skills find`, promising (7.8K installs) |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | found via `npx skills find`, promising (2.9K installs) |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | found via `npx skills find`, promising (7.8K installs) |
| Playwright | `microsoft/playwright-cli@playwright-cli` | found via `npx skills find`, promising (5.9K installs) |

Install commands the user could choose later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Dependency / Library Notes

### SwiftUI
Context7 confirms `accessibilityIdentifier(_:)` is the correct modern API for test identifiers. This matters because S04 must preserve test hooks while restyling. Existing code already uses the correct modifier, so the main risk is accidental removal during refactors.

### Next.js App Router
Context7 confirms that global CSS belongs in the App Router root layout and is appropriate for app-wide shell styling. That matches the repo’s existing structure (`web-companion/app/layout.tsx` + `app/globals.css`). S04 should continue using this global shell for cross-route Bento consistency rather than route-local stylesheets.

## Constraints

- **Do not break stable mobile UI-test identifiers.** Existing tests explicitly rely on identifiers such as `draftSourceProvenanceValue`, `draftMatchKeepSeparateAction`, `draftFinalizeButton`, `peopleRecallQueryField`, `syncStatusBadge`, and `recoveredDraftRow`.
- **Do not collapse trust surfaces.** S03 explicitly separated import/extraction trust from match/merge trust in `DraftReviewView`; R021 depends on keeping those distinct.
- **Do not replace persisted truth with view-local derivation.** `PersonDetailView` should keep consuming projected detail snapshots, not recompute merge/source state in the UI.
- **Do not introduce a new proof harness.** The truthful web proof surface is node tests via `scripts/run-tests.mjs`, not a browser-only suite. The package scripts already encode that contract.
- **Do not overstate R020.** S01 and S03 both recorded that targeted `xcodebuild -only-testing` can false-green with 0 executed tests, and the relaunch regression remains open.
- **Stay on the proven hosted boundary.** S01 only proved the hosted contact/source-capture seam, not a full live-write surface for every entity.
- **Web styling should remain global-shell based.** App Router global CSS is appropriate here, but keep it application-wide and component-friendly to avoid route conflicts.
- **The slice directory already exists.** Research artifacts should write into `.gsd/milestones/M002/slices/S04/` without creating new folders.

## Common Pitfalls

- **Mistaking existing Bento code for completed requirement closure** — The primitives exist, but R024 still requires coherent assembly across touched flows and truthful milestone proof.
- **Breaking tests by renaming identifiers during visual cleanup** — Preserve all current `accessibilityIdentifier` strings and `data-testid` hooks.
- **Blending source trust and match trust into one “summary” card** — Avoid this; S03 made them intentionally separate for trust and diagnosability.
- **Treating `npm run test:e2e` as browser automation** — In this repo it maps to the node test runner, per S01 forward intelligence and package scripts.
- **Using the broken Xcode class-path selector shape as proof** — Commands can succeed with `Executed 0 tests`; use the hosted continuity script and explicitly executed suites as the authoritative signals.
- **Assuming the relaunch recovery issue is a selector problem** — S01 explicitly recorded that the deeper issue is unstable recovered scanned-draft exposure after relaunch.
- **Re-deriving person detail from raw store fields inside the view** — Use `PeopleOrganizationViewModel.PersonDetailSnapshot`, which is the current authoritative projection boundary.
- **Over-styling diagnostic surfaces** — The design direction calls for premium restraint; hero emphasis should be singular, not repeated on every card.

## Open Risks

- **R020 remains the biggest milestone-close risk.** Even if visual work lands well, the slice cannot close the milestone as fully proven unless the mobile relaunch/selector problems are retired or truthfully replaced.
- **Ambiguous match review surfaces are fragile.** `AdditionalIngestionSourcesUITests` depends on seeded ambiguous-review UI state and stable actions like `draftMatchKeepSeparateAction`; layout churn could easily regress this.
- **Web proof file mapping is non-obvious.** The plan references `people-live-continuity.integration.tsx`, but the executable file present in-repo is `people-live-continuity.test.js`; careless changes could break the runner contract.
- **Visual consistency can drift between mobile and web.** Both platforms already share the same palette concept, but typography/composition can still diverge if route/screen-specific one-offs are introduced.
- **Placeholder UAT artifact exists.** `.gsd/milestones/M002/slices/S04/S04-UAT.md` is still a doctor-created placeholder and should be replaced by real human verification steps during execution/closeout.

## Most Trustworthy Verification Surfaces for S04

1. `bash scripts/verify-s01-live-continuity.sh`
   - Best milestone-level integration signal.
2. `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
   - Best real mobile review/import/match trust-surface signal on touched flows.
3. `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
   - Best mobile recall/detail navigation signal for refreshed People surfaces.
4. `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
   - Best sync status shell/diagnostics signal.
5. `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
   - Best companion contract proof for overview/detail/circles/failure diagnostics.
6. `web-companion/src/__tests__/people-live-continuity.test.js`
   - Best hosted web continuity failure/success proof.

## Suggested S04 Execution Focus

### Mobile
- Keep the current Bento primitives.
- Refine hierarchy and spacing in touched screens rather than restructuring state ownership.
- Preserve all accessibility/test hooks.
- Use `PeopleHomeView` and `CaptureHomeView` hero sections as primary “one hero per screen” anchors.
- Keep `DraftReviewView` sectioned exactly around trust categories and finalize readiness.

### Web
- Continue treating `BentoShell` + `bento-primitives` + `globals.css` as the system.
- Keep pages thin and seam-driven: route files should compose cards from `getRecentPeople`, `getSyncPanel`, `searchPeople`, and `getPersonDetail`.
- Avoid page-specific token drift in CSS.

### Proof / documentation
- Use honest language: “R024 materially delivered” can be true even if “R020 retired” is not.
- Explicitly note when mobile proof comes from actually executing suites vs. selector-targeted commands that may 0-run.
- Replace the placeholder S04 UAT file with a real focused visual checklist covering the touched mobile and web routes.

## Sources

- Bento visual direction and palette constraints (source: `DESIGN_DIRECTION.md`)
- Existing iOS token and primitive system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing mobile touched surfaces and preserved IDs (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing companion shell and primitives (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Existing companion route composition (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Mobile proof surfaces and open relaunch caveat (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, S01/S03 summaries)
- Web contract and live continuity proof surfaces (source: `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`, `web-companion/package.json`)
- Next.js App Router global CSS guidance (query used: `App Router server components shared layout styling patterns CSS globals route segment pages`; source: Context7 `/vercel/next.js`)
- SwiftUI accessibility identifier guidance (query used: `design system reusable view components accessibility identifiers scroll/navigation best practices`; source: Context7 `/websites/developer_apple_swiftui`)
- Skill discovery queries run: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Playwright"`
