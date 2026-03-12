# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021**. The slice is not just a styling pass: it must prove the assembled M002 product feels coherently Bento-refreshed across the touched mobile and web flows **without breaking the already-proven continuity, import, review, matching, and detail truth surfaces** established in S01-S03. The core implementation constraint is that S04 must compose around existing persisted/view-model read models and diagnostics rather than inventing new page-local summary state.

The strongest current proof surfaces are already known and should remain the backbone of the slice: `scripts/verify-s01-live-continuity.sh`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`, and the web continuity tests under `web-companion/src/__tests__/`. The known caveat from S01/S03 still matters: some targeted `xcodebuild -only-testing` selectors can return false-green `Executed 0 tests`, and the older capture-relaunch regression remains an unresolved milestone-level honesty caveat unless explicitly retired or truthfully replaced in closeout.

The codebase already contains substantial S04 implementation signals: shared Bento tokens/primitives exist on iOS and web, key mobile surfaces were refreshed, and the web companion routes/shell were rebuilt around Bento composition. However, T03 is only partially closed because an ambiguous-match unit/UI path remains red. That means S04 execution should focus on: (1) keeping R024 attached to **real touched surfaces**, (2) treating mobile ambiguous-match proof as the highest remaining execution risk, and (3) closing the milestone with an explicit truth-first proof narrative rather than overstating selector-targeted greens.

## Recommendation

Take a **truth-surface-preserving refresh** approach:

1. Treat existing persisted/view-model seams as authoritative and style around them.
2. Use shared Bento primitives/tokens only; avoid new local one-off styling systems.
3. Keep proof anchored to already-executing commands, especially the hosted continuity script and the additional-ingestion / people-detail tests.
4. For mobile, resolve the ambiguous-match seeded entry/review path before claiming assembled proof. That path is the highest-value blocker because it intersects R020 honesty and the S03 review trust surfaces that S04 must visually preserve.
5. For web, continue following App Router composition and the existing `people.ts` / `live-people.ts` read-model seam. Do not bypass it with page-specific shaping or a browser-only mock shell.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | These already encode the shared warm-paper / graphite / evergreen hierarchy and reduce visual drift between iOS and web. |
| Mobile review/status semantics | Persisted `ContactDraft` match/import/diagnostic state projected through `CaptureFlowViewModel` and rendered by `DraftReviewView` | S03 deliberately made persisted draft state the source of truth; re-deriving display state in S04 would weaken trust and break verification. |
| Saved person continuity display | `PeopleOrganizationViewModel.PersonDetailSnapshot` consumed by `PersonDetailView` and web `getPersonDetail` route composition | This is the established inspection surface for merged history, sources, circles, and timeline continuity. |
| Hosted continuity verification | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy integrated proof surface because it runs real mobile + web hosted checks and reports phases separately. |
| Web shell/page composition | `web-companion/app/layout.tsx` plus route modules under `web-companion/app/(app)/...` | The App Router files are the source of truth; `server.mjs` only mirrors them for local verification and should not become a parallel app model. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — shared SwiftUI palette, spacing, radii, field-confidence, and status-tone contract. Reuse this instead of view-local colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI premium surfaces (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`) for consistent hierarchy.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already refreshed into a Bento launcher with hero + grouped entry cards. This is the pattern for “one hero/status moment, then calmer support sections.”
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — authoritative example of preserving separate **Import trust**, **Match trust**, **Diagnostics**, and **Finalize** sections under Bento composition. Do not collapse these sections.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — uses `recoveredDraftRow`, recall filters, and recent/results grouping with Bento cards while preserving recall/recovery semantics.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — should remain driven by projected person-detail snapshot state; source/merge continuity must stay inspectable.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — demonstrates Bento hero plus calmer card summaries for circles.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — good pattern for a premium status dashboard that still exposes `syncStatusBadge`, pending/failure labels, and retry controls.
- `web-companion/components/bento-shell.tsx` — top-level companion frame and shared hero shell. Keep route pages thin and compositional.
- `web-companion/components/bento-primitives.tsx` — route-level reusable panels, status cards, metric cards, list cards, pills, and timeline primitives.
- `web-companion/app/(app)/people/page.tsx` — trustworthy example of Bento composition layered around `getRecentPeople`, `getSyncPanel`, and `searchPeople` without new local truth.
- `web-companion/app/(app)/people/[id]/page.tsx` — preserves detail continuity via `getPersonDetail`; timeline/source/circle sections should keep reading from that seam.
- `web-companion/app/(app)/circles/page.tsx` — preserves `getCircles`/`getSyncPanel` seam while matching the shared shell.
- `web-companion/lib/data/live-people.ts` — authoritative structured live-continuity error surface for web. S04 should preserve visibility of these errors, not hide them behind decorative empty states.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — existing low-cost semantic contract around authenticated sync/read-model behavior; good place for light shell-preserving assertions.

## Requirements This Slice Owns or Supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owning slice.
  - Research implication: success depends on using shared tokens/components across both mobile and web touched surfaces, preserving product calm/premium feel without cosmetic churn.

### Supports
- **R019 — Production-ready backend continuity**
  - S04 must not regress the live mobile/backend/web continuity seams or hide live failure state behind refreshed UI.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must use truthful proof surfaces and explicitly account for the selector/0-executed caveat and older relaunch instability.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 must preserve the distinct review trust surfaces introduced in S03 and avoid flattening them into a pretty but less-informative UI.

## Constraints

- **Local-first remains non-negotiable.** No S04 design work can assume hosted availability as a prerequisite for useful capture or review.
- **Do not replace authoritative state boundaries.** `RelationshipMemoryStore`, `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and web `people.ts`/`live-people.ts` remain the truth seams.
- **Do not hide failure/attention state.** R010 is already validated and must remain preserved through sync panels, match warnings, diagnostics, and live continuity error messaging.
- **Use shared Bento primitives.** New styling should route through `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and matching web primitives instead of one-off modifiers/classes.
- **Proof must stay honest.** Avoid relying on broken `-only-testing` selector shapes as standalone evidence. Commands that return `Executed 0 tests` are not sufficient proof.
- **Web local verification is mirrored.** `web-companion/server.mjs` exists to mirror route composition for local browser verification, but the App Router route modules remain the shipped source of truth.

## Common Pitfalls

- **Collapsing separate trust surfaces into one summary card** — Avoid merging import confidence, match ambiguity, diagnostics, and finalize status into one “smart” panel. S03 intentionally separated them for trust and testability.
- **Re-deriving view-local state for layout convenience** — Avoid computing alternate “summary” truth in views/pages when persisted draft/detail/read-model fields already exist.
- **Treating browser/UAT shell as the source of truth** — `server.mjs` is a mirror for local verification, not a replacement route architecture.
- **Using false-green selectors in milestone proof** — If targeted Xcode selectors say success but executed zero tests, do not cite them as proof without an actually executed companion command.
- **Breaking stable identifiers during restyle** — Existing accessibility identifiers on draft review, people home, detail, and sync surfaces are critical verification hooks.
- **Turning Bento into card spam** — The task plans and existing code already bias toward a single hero/status moment per screen plus calmer supporting sections. Preserve that restraint.

## Open Risks

- **Ambiguous-match mobile proof remains the highest S04 execution risk.** T03 reported a failing unit path (`ambiguousMatchDecisionRequired`) and a seeded UI path that no longer reliably lands on the intended review surface. This can block truthful mobile assembled proof.
- **Milestone closeout may still inherit the S01 relaunch caveat** if the unfinished scan-draft recovery anchor after relaunch is not repaired or explicitly replaced by stronger truthful proof.
- **Visual refresh could drift from reusable system work** if new styling bypasses Bento primitives and starts accumulating screen-local colors, spacings, or wrappers.
- **Web shell parity can become misleading** if `server.mjs` drifts from route-module composition over time.

## Skill Discovery

Installed skills directly relevant to this slice:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Web UI / design systems | `frontend-design` | installed |
| Next.js / React performance | `vercel-react-best-practices` | installed |
| Playwright / browser tooling | `playwright-dev` | installed |

Promising additional skills discovered (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Relevant Technology Notes

### SwiftUI / iOS
- The current iOS Bento system is already centralized and lightweight. S04 work should expand via these primitives, not by introducing another theming layer.
- The strongest mobile verification surfaces are still XCTest/XCUITest-driven, not visual snapshots.
- Because UI-test discovery is fragile in this project, any new mobile proof should prefer commands already known to execute real tests.

### Next.js / React web companion
- The web companion uses route modules and small compositional components, which aligns with good App Router practice: keep pages thin, preserve server-side data seams, avoid page-local duplicate fetching/state.
- The existing web Bento shell/primitives are enough for route consistency; avoid introducing separate page-scoped layout systems.

## Best Proof Surfaces for S04

Use these first when validating or investigating regressions:

1. `bash scripts/verify-s01-live-continuity.sh`
   - Best integrated signal for R019-supporting continuity.
2. `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests`
   - Best low-cost mobile signal for refreshed review/detail semantics, provided the run executes real tests.
3. `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
   - Best route/data-shell semantic signal for web.
4. `cd web-companion && npm run test:e2e -- live-continuity`
   - Truthful named continuity command for the repo’s current node-based web test harness.
5. Local browser verification against the mirrored companion server
   - Good for human premium-feel/UAT confirmation, but not a substitute for semantic/test proof.

## What to Inspect First During Execution

- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — confirm import trust, match trust, diagnostics, and finalize identifiers are preserved.
- `AllMyCircles/App/UITestSeeder.swift` plus `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — inspect the ambiguous-match seeded launch path before touching assertions.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — inspect expected finalize blocking vs explicit decision flow for the ambiguous path.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` and `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — confirm saved continuity and sync failure surfaces remain inspectable after refresh.
- `web-companion/app/layout.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx` — confirm shell parity and token reuse.
- `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` — ensure refreshed pages still depend on existing data seams and structured error surfaces.

## Sources

- M002 roadmap/context/requirements and S01-S03 summaries (preloaded project context)
- `.gsd/milestones/M002/slices/S04/tasks/T01-PLAN.md`
- `.gsd/milestones/M002/slices/S04/tasks/T02-PLAN.md`
- `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md`
- `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md`
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `web-companion/components/bento-shell.tsx`
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
- Installed skill docs: `frontend-design`, `vercel-react-best-practices`
- Skill discovery results via `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Playwright"`
