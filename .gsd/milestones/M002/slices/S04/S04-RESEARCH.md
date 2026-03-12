# S04 — Research

**Date:** 2026-03-11

## Summary

S04 directly owns **R024** and supports **R019**, **R020**, and **R021**. This slice is an assembly and finish pass, not a greenfield architecture slice. The main research conclusion is that the repo already contains the right implementation seams for S04: shared Bento design primitives exist on both iOS and web, the mobile review/detail surfaces already preserve the trust boundaries created in S02/S03, and the web companion already routes through the explicit seed/live continuity seam from S01. The safest path is to reuse those seams and wrap them in a coherent Bento hierarchy rather than introduce new state, new adapters, or presentation-only summary layers.

The highest-risk implementation area is `DraftReviewView.swift`, because it carries the densest mix of persisted review truth: validation state, import trust, match trust, diagnostics, and finalize readiness. `PersonDetailView.swift` is the next most important surface because it is the authoritative saved-memory projection for merge continuity, encounter history, and source continuity. On web, the risk is lower visually but higher architecturally: page refresh work must keep using `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` so that the Bento refresh does not weaken R019 proof by bypassing the live/seed continuity seam.

The other major finding is that S04 cannot honestly retire **R020** by styling work alone. The repo still carries the known mobile verification caveat: targeted `xcodebuild -only-testing` selection can be misleading, and the broader mobile review/relaunch proof remains partially red per upstream slice summaries. So S04 research should guide execution toward preserving and strengthening the already-truthful proof surfaces — especially `scripts/verify-s01-live-continuity.sh` and the web node-runner tests — while explicitly documenting any remaining mobile red paths rather than hiding them behind a polished visual refresh.

## Recommendation

Take a **reuse-first Bento assembly approach**:

1. **Use the existing Bento token layers as the only visual foundation** for both SwiftUI and web companion routes.
2. **Refresh only the touched M002 surfaces** by recomposing existing truth-bearing views into clearer hero/section/card hierarchy.
3. **Preserve semantic/testing hooks exactly** on the trust-critical surfaces, especially in `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, and the web continuity pages/tests.
4. **Close proof truthfully** with the hosted continuity script and actually executing web/mobile proof surfaces, while explicitly recording that R020 is still limited by the known mobile selector/relaunch issues if they remain.

Why: S04’s success criterion is “premium, calm, intentional across assembled flows,” not “new architecture.” The repo already contains the correct runtime seams from S01–S03. The right move is to improve hierarchy, shell, spacing, sectioning, and tone on top of those seams while preserving the same diagnostics and identifiers that earlier proof depends on.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface visual system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`, `web-companion/app/globals.css`, `web-companion/components/bento-*.tsx` | These already define the warm-paper / graphite / evergreen Bento contract and keep mobile/web aligned. |
| Draft review trust presentation | `DraftReviewView.swift` + existing `ValidationStatusCard` / `ConfidenceFieldRow` composition | S03 already separated import trust vs match trust and persisted diagnostics there; replacing it with a new summary layer would weaken R021/R010 trust surfaces. |
| Web continuity data access | `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` | These preserve the seed/live runtime seam and structured continuity errors needed for R019 proof. |
| Saved detail truth surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView.swift` | This is the authoritative saved-memory presentation boundary from S03; avoid re-deriving merged/source state in the view layer. |
| Milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | This is still the most trustworthy integrated proof surface because it executes real mobile/backend/web continuity phases separately. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI token source: canvas/elevated/subtle surfaces, graphite text hierarchy, evergreen/support/warm accents, spacing/radius, and status/confidence tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable SwiftUI card, section, field, and confidence primitives. Reuse instead of introducing per-screen ad hoc backgrounds.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already demonstrates the intended S04 pattern: one hero card, one launcher section, and composed entry surfaces using Bento tokens.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — trust-critical screen. Keep separate sections for identity, encounter context, capture source/import trust, match trust, diagnostics, and finalize state. Preserve existing accessibility identifiers like `draftMatchSectionTitle`, `draftImportDiagnosticsCard`, `draftFinalizeButton`, and `draftMatchKeepSeparateAction`.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — shows how recovery, recall, results, and recent-people states can live inside one Bento hierarchy without inventing new state.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-detail composition for identity, memberships, encounter timeline, merge continuity, and source continuity. This is the right surface for R021-supporting premium refresh work.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already wraps sync truth surfaces in hero/detail/failure/retry sections. Any S04 refresh should keep `syncStatusBadge`, `syncLastSyncedLabel`, `syncFailureCodeLabel`, and `syncRetryButton` stable.
- `web-companion/app/layout.tsx` — correct App Router root import point for global CSS. Matches Next.js guidance to import global CSS once at the root layout.
- `web-companion/components/bento-shell.tsx` — shared web app frame and hero shell. Use for page-level consistency instead of page-local wrappers.
- `web-companion/components/bento-primitives.tsx` — reusable web status, metric, list, panel, pill, and timeline primitives. Prefer extending these over copying markup between routes.
- `web-companion/app/(app)/people/page.tsx` — example of the right web S04 composition pattern: read data through the existing seam, then arrange it in hero/metric/list/status sections.
- `web-companion/app/(app)/people/[id]/page.tsx` — detail route pattern that preserves merged identity/timeline/source continuity via `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — circles route pattern that keeps sync visibility explicit while reusing the same shell.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — low-cost semantic guard for overview/detail continuity that should survive any Bento refresh.
- `web-companion/src/__tests__/people-live-continuity.test.js` — structured live-runtime proof for hosted continuity selection and failure surfaces.
- `web-companion/package.json` — truthful script contract: `test`, `test:e2e`, and `lint` all map through `node scripts/run-tests.mjs`, so do not assume a separate ESLint-based harness exists.

## Constraints

- **S04 directly owns R024** and must visibly improve touched mobile/web surfaces, but it cannot claim success through screenshots alone; refreshed surfaces must still sit on real shipped runtime boundaries.
- **R019 support means the web companion must stay on the existing continuity seam.** `shouldUseLiveRuntime(seed)` in `web-companion/lib/data/people.ts` switches between deterministic seeds and the live adapter; page code must not bypass this.
- **R021-supporting truth remains persisted, not view-local.** `DraftReviewView` reads persisted draft match/import state and `PersonDetailView` renders `PersonDetailSnapshot`; S04 should not recompute merge/source summaries in the UI layer.
- **R020 is still partially unresolved at milestone level.** Research must assume the known mobile selector/relaunch caveat can still block a fully green closeout.
- **Next.js App Router global styles belong in the root layout.** Current `web-companion/app/layout.tsx` already matches official guidance; keep global CSS imported there once.
- **Web verification uses the repo’s node-runner mapping.** The `lint` script is not a general linting pipeline; it currently reuses the existing continuity test surfaces. Proof language should reflect that truthfully.

## Common Pitfalls

- **Blending trust surfaces together** — Keep imported-source trust, ambiguous-match trust, diagnostics, and finalize readiness in separate cards/sections. S03 established this separation for a reason.
- **Restyling by duplicating primitives per screen** — Extend `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoShell`, and web Bento primitives instead of creating one-off wrappers that drift across surfaces.
- **Breaking accessibility/test identifiers while polishing copy/layout** — Preserve IDs on review, detail, and sync surfaces exactly; S04 depends on existing proofs remaining stable.
- **Bypassing web data seams for convenience** — Do not fetch directly in page components outside `getRecentPeople`, `getCircles`, `getPersonDetail`, `searchPeople`, and `getSyncPanel`.
- **Over-indexing on hero chrome** — Bento hierarchy should elevate one hero/status moment per screen, but not hide the operational content users need to inspect.
- **Treating `npm run lint` as if it proves style quality** — In this repo it is a mapped node test surface, so use it only as the package-defined contract, not as evidence of standalone lint coverage.

## Open Risks

- Visual changes in `DraftReviewView` are high-risk because that screen carries the densest combination of persisted trust, validation, and finalize state.
- S04 can materially advance R024 while still failing to retire R020 if mobile proof remains caveated; milestone documentation must stay honest about that.
- Mobile and web Bento tokens can drift subtly if colors/spacing get changed in only one platform implementation.
- The web script named `lint` is a contract alias, not a true lint pipeline; future agents could overstate what it verifies if they do not inspect `package.json`.
- If route refresh work changes semantic structure too aggressively, the web contract tests may still pass while human readability of sync/error states regresses.

## Requirement Targeting

- **R024 (primary owner):** Research focus should stay on shared Bento token usage, premium hierarchy, restrained hero/status moments, and reusable component extraction on touched M002 surfaces.
- **R019 (supporting):** Protect the hosted continuity seam and structured live-error surfaces while refreshing web shell/routes and sync-related UI.
- **R020 (supporting):** Preserve stable identifiers and truthful proof commands; do not let style work increase the selector fragility or hide existing red paths.
- **R021 (supporting):** Maintain visible import confidence, diagnostics, merge guidance, and saved source/merge continuity inside the refreshed design.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Next.js App Router | `vercel-react-best-practices` | installed |
| Playwright / browser verification | `playwright-dev` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Current slice plan and task artifacts established that S04 should reuse shared Bento primitives, preserve proof surfaces, and close the milestone honestly with any remaining R020 caveats still explicit. (source: repo artifact review in `.gsd/milestones/M002/slices/S04/S04-PLAN.md` and task summaries)
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` show that the shared SwiftUI Bento token/primitives layer already exists and should be treated as authoritative for iOS styling reuse. (source: local code)
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `PersonDetailView.swift`, `PeopleHomeView.swift`, `CaptureHomeView.swift`, and `SyncStatusView.swift` show the current truth-bearing UI boundaries and preserved accessibility identifiers that S04 must not break. (source: local code)
- `web-companion/app/layout.tsx`, `app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` show the matching web Bento shell/token layer already in place for App Router routes. (source: local code)
- `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` confirm the explicit seed/live runtime seam and structured live continuity errors that protect R019. (source: local code)
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `people-live-continuity.test.js` show the most relevant low-cost and live-runtime web proof surfaces that should remain stable through the refresh. (source: local code)
- Next.js App Router guidance recommends importing global CSS from the root layout, matching the current `web-companion/app/layout.tsx` approach and reinforcing that S04 should keep app-wide Bento CSS there. (source: Context7 `/vercel/next.js`, topic: “App Router global CSS import root layout”)
