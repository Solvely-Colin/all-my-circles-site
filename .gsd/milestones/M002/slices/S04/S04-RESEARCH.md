# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024** and materially supports the remaining open proof burden for **R019** and **R020**. The codebase is already partially staged for this slice: iOS has a real `BentoTheme` plus shared `BentoCard`/`BentoSection` primitives, and the main M002 mobile surfaces (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`) are already using them. The web companion has parallel Bento shell/primitives and matching CSS tokens in `web-companion/app/globals.css`, with people/circles/detail routes already rendered through that shell. That means S04 is not greenfield design work — it is **system completion, consistency tightening, and truthful assembled proof**.

The biggest slice risk is not missing components; it is **claiming a milestone-close Bento refresh or proof without tightening the remaining seams**. On design, the current system is coherent but still somewhat duplicated across SwiftUI and web, with token parity maintained by convention instead of a single source of truth. On proof, S01 and S03 both explicitly record that the most trustworthy integration verification comes from `scripts/verify-s01-live-continuity.sh`, while targeted `xcodebuild -only-testing` still sometimes returns false-green `Executed 0 tests`. S04 research therefore points to a two-track execution strategy: (1) finish the Bento refresh by standardizing the touched mobile/web surfaces around the existing token system and remaining visual inconsistencies, and (2) close milestone proof with commands that are truthful about what actually executed, explicitly separating live continuity proof from selector-fragile targeted UI proof.

## Active requirements this slice owns or supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owning slice: **M002/S04**
  - This slice must prove the touched mobile and web surfaces feel visibly more premium, calm, and intentional than the M001 baseline.

### Supports
- **R019 — Production-ready backend continuity**
  - Primary owner: M002/S01
  - S04 must use the already-proven live hosted seams in final assembled proof and avoid falling back to seed-only continuity claims.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Primary owner: M002/S01
  - S04 must not hide the known targeted-selector issue; it should either retire it with truthful execution proof or clearly replace it with stronger proof that actually runs.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 should preserve and visually strengthen its trust surfaces rather than flatten or restyle them away.

## Recommendation

Use the existing Bento foundations as the slice backbone rather than redesigning from scratch. On iOS, treat `BentoTheme.swift` and `BentoCard.swift` as the canonical surface API and close gaps by applying them consistently to all touched M002 views, especially proof-critical screens like sync and recovery/recall/detail flows. On web, keep using `BentoShell`, `bento-primitives.tsx`, and `globals.css`, but tighten parity with iOS by explicitly aligning tones, spacing, radii, and hero emphasis to the Swift values from `BentoTheme`.

For proof, make the final slice verification center on **truthful executed commands**. The strongest regression/integration signal remains `bash scripts/verify-s01-live-continuity.sh`, because it executes real mobile/web hosted continuity checks and reports phases separately. Use broad or class-name-based iOS UI commands only if they are confirmed to execute real tests on this setup; otherwise document them as non-authoritative and rely on broader executed UI suites plus continuity proof. The slice should produce milestone-close evidence that clearly distinguishes: live backend continuity, mobile UI execution that truly ran, and visible Bento refresh across touched surfaces.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium card/section styling on iOS | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already matches `DESIGN_DIRECTION.md`, is used by current M002 surfaces, and preserves consistency without ad hoc per-screen styling. |
| Shared premium shell/layout on web | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` + `web-companion/app/globals.css` | Already wraps people, person detail, and circles routes; extending this is lower-risk than inventing another design system. |
| Final live continuity proof | `scripts/verify-s01-live-continuity.sh` | S01/S03 both identify this as the most trustworthy executed integration proof surface. |
| Saved merge/source truth rendering | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView` and web `getPersonDetail` read-model routes | S03 deliberately moved truth out of UI heuristics and into projected snapshots/read models; S04 should style these, not recreate logic. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — canonical Bento/premium visual direction: warm editorial light theme, graphite/emerald dark theme, restrained accents, one hero area per screen, limited pill noise.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS palette, spacing, radius, confidence, and status-tone tokens. Values closely match the design direction doc.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`; this is the main iOS surface pattern to reuse.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero + launcher sections; likely a key “before/after” proof surface for R024.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already separates identity, encounter, import trust, match trust, diagnostics, and finalize sections with Bento components. This is the highest-value iOS trust surface and should remain structurally separated.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already Bento-styled and includes the `recoveredDraftRow` recovery anchor; any S04 refresh must preserve this identifier because it is tied to the unresolved relaunch proof gap.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already Bento-styled and projects merge/source continuity visibly; ideal for assembled proof of S03→S04 integration.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and has stable sync diagnostics identifiers used by UI tests.
- `AllMyCircles/App/RootView.swift` — current capture tab still includes a bootstrap/testing wrapper above `CaptureHomeView`; S04 should decide carefully whether this remains in shipping-facing composition or should be visually de-emphasized outside test mode.
- `web-companion/components/bento-shell.tsx` — shared app frame, halo treatment, top bar, and hero structure for web routes.
- `web-companion/components/bento-primitives.tsx` — shared web Bento primitives (`BentoSectionHeader`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline`).
- `web-companion/app/globals.css` — web token layer mirroring the design doc and iOS Bento theme. This is currently the parity contract for color, radii, typography, shadows, and shell layout.
- `web-companion/app/(app)/people/page.tsx` — Bento overview route for recent people, search, and sync context.
- `web-companion/app/(app)/people/[id]/page.tsx` — Bento person detail route for merged identity, timeline, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — Bento circles route sharing the same shell/tokens.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — authoritative record of the still-red relaunch flow (`testFixtureScanReviewRecoversDraftStateAfterRelaunch`) and currently passing quick-add review proof.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — stable identifiers for people recall/recent/result flows.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — stable identifiers for sync hero, status, failure details, and retry CTA.

## Constraints

- **Do not break the durable proof identifiers.** `recoveredDraftRow`, `draftReviewProcessingState`, `peopleRecallQueryField`, `peopleRecallResultsHeader`, `syncStatusBadge`, `syncFailurePhaseLabel`, `syncRetryButton`, and related identifiers are all proof surfaces.
- **Do not collapse trust separation in review UI.** S03 explicitly decided import/extraction trust and match/merge trust must remain separate cards with stable identifiers.
- **Do not imply full live backend coverage beyond the supported boundary.** S01 proved a narrow hosted continuity seam centered on contact/source-capture continuity; S04 should not overclaim circles/events/encounters as fully independent live-hosted write coverage.
- **Keep local-first behavior intact.** M002 constraints still require account/backend availability not to be a prerequisite for first useful capture.
- **Targeted `xcodebuild -only-testing` remains untrustworthy on this setup.** Research and final proof must account for the selector/discovery quirk that can report success with 0 executed tests.
- **Web proof in this repo is node-based, not browser-E2E-first.** `web-companion/package.json` maps both `test` and `test:e2e` to `node scripts/run-tests.mjs`; S04 should preserve that truthful contract.
- **Token parity is manual today.** iOS `BentoTheme` and web CSS variables are duplicated, so changes require deliberate cross-platform synchronization.

## Common Pitfalls

- **Restyling away the proof surface** — making screens prettier but renaming/removing accessibility identifiers will regress R020. Keep identifiers stable while changing composition and visual treatment.
- **Flattening trust cards into generic summaries** — S03 specifically separated import trust and match trust; merging them for aesthetic simplicity would damage validated trust behavior.
- **Using targeted green commands that executed 0 tests as final proof** — this repeats the exact caveat M002 is supposed to retire. Prefer commands known to execute or explicitly label selector-fragile commands as non-authoritative.
- **Letting iOS and web Bento diverge** — both currently share palette intent, but not a generated token source. Small uncoordinated edits can create visible drift in radius, spacing, tone usage, or shadows.
- **Over-indexing on pills and color** — `DESIGN_DIRECTION.md` explicitly warns against “too many colored pills” and full saturated fills. The premium feel should come from hierarchy, spacing, and material more than chroma.
- **Leaving test/bootstrap scaffolding visually dominant** — `RootView` currently shows fixture/test/reset labels above the main capture surface. If they remain always-visible in real app composition, they can undercut the premium Bento feel unless clearly scoped to test/development only.

## Open Risks

- The unresolved `testFixtureScanReviewRecoversDraftStateAfterRelaunch` issue may still block claiming fully retired M001 UI-proof caveats unless S04 either fixes the recovery anchor/state flow or truthfully replaces that proof with stronger evidence.
- Because `BentoTheme` and web CSS tokens are duplicated, a late design tweak could create subtle cross-surface inconsistency unless S04 explicitly checks parity.
- The current capture root composition in `RootView` may still feel like a development harness around `CaptureHomeView`, weakening the “assembled premium product” impression even if subviews are refined.
- Web routes are Bento-styled, but proof still needs to show the updated surfaces are not just static polish and still reflect live continuity/error truth from existing seams.

## Skill Discovery

### Installed relevant skills

- **`frontend-design`** — installed / available
  - Directly relevant for premium UI composition and refinement.
- **`swiftui`** — installed / available
  - Directly relevant for the iOS Bento refresh and SwiftUI implementation constraints.
- **`vercel-react-best-practices`** — installed / available
  - Relevant for the Next.js/React companion surfaces, especially if S04 touches rendering structure or component patterns.
- **`playwright-dev`** — installed / available
  - Potentially relevant only if browser automation or Playwright-related proof tooling changes are needed; less central because the current web proof is node-test based.

### Additional promising skills found (not installed)

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | found via `npx skills find`; not installed |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | found via `npx skills find`; not installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | found via `npx skills find`; not installed |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | found via `npx skills find`; not installed |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | found via `npx skills find`; not installed |
| Playwright | `microsoft/playwright-cli@playwright-cli` | found via `npx skills find`; not installed |

Install command pattern if the user wants one later: `npx skills add <owner/repo@skill>`

## Technology notes

### SwiftUI
- Core iOS slice work is already built in SwiftUI with a custom Bento token layer.
- Existing installed `swiftui` skill is sufficient; no docs fetch needed for standard SwiftUI patterns.

### Next.js / React App Router
- Web companion files live under `web-companion/app/...` and use App Router-style route files plus shared React components.
- Existing installed `vercel-react-best-practices` is the most relevant current in-repo guidance; `nextjs-app-router-patterns` is the strongest external skill candidate if deeper route-structure guidance is needed.

### Web verification/runtime
- Despite the naming, the truthful repo contract is still node-based tests via `scripts/run-tests.mjs`, not a browser-only E2E harness.
- Any S04 proof language should reflect that reality.

## What S04 likely needs to research/verify during execution

1. **Design-system parity audit**
   - Compare iOS `BentoTheme` tokens to web CSS variables and identify any drift in palette, spacing, radii, and tone semantics.
   - Check whether any touched M002 surfaces still use non-Bento styling or inconsistent card/hero treatments.

2. **Proof-surface audit**
   - Confirm which iOS UI commands actually execute tests on this setup versus returning 0-run success.
   - Preserve and, where helpful, expand stable identifiers on capture/recall/sync/detail surfaces without changing existing test anchors.

3. **Recovery-flow premium + proof fit**
   - The `recoveredDraftRow` surface is both a design surface and the known relaunch-proof gap. S04 should inspect whether the visual refresh can happen while also making the relaunch path more deterministic and inspectable.

4. **Assembled cross-surface story**
   - The strongest end-state proof likely combines: mobile capture/review/save/recovery surfaces, sync status/diagnostics, web people overview, and web person detail continuity.
   - Milestone-close artifacts should show that Bento refresh and continuity truth are visible in the same touched flows, not proven separately in isolation.

## Sources

- Design direction and palette/tone rules (source: `DESIGN_DIRECTION.md`)
- iOS Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched M002 surfaces already using Bento (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Mobile root composition constraints and visible test/bootstrap wrapper (source: `AllMyCircles/App/RootView.swift`)
- Known proof instability and authoritative continuity proof guidance (source: inlined S01 and S03 slice summaries)
- Web Bento shell, primitives, and tokens (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web touched M002 routes (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful web test/runtime command contract (source: `web-companion/package.json`)
- Existing UI-test anchors for capture, recall, and sync (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
