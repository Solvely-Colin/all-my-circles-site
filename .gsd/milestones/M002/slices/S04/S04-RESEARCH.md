# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019** and **R020**, while also depending on the already-validated S03 truth surfaces that support **R021**. In practice, this slice is not a greenfield design exercise: most of the Bento system has already been introduced across both SwiftUI and the web companion, and the remaining risk is whether S04 preserves the executable proof boundary while assembling a coherent cross-surface finish. The most important research conclusion is that the slice should treat the existing **Bento token/primitives layer and persisted review/detail diagnostics as the source of truth**, then document the final proof boundary honestly rather than inventing new visual-only verification.

The codebase already contains a shared Bento direction on both platforms. On iOS, `BentoTheme.swift` and `BentoCard.swift` define the palette, spacing, radii, card/section/field primitives, and confidence/status tones used by the touched M002 screens. On web, `app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` establish the same warm-paper + evergreen + support/warm accent system through App Router root layout composition. The highest implementation risk is no longer “how do we style this?” but instead: **avoid breaking existing accessibility identifiers, trust-surface separation, continuity seams, and truthful proof language while polishing the assembled experience**.

## Recommendation

Take S04 as a **truth-preserving assembly and closeout slice**, not a redesign-from-scratch slice.

Specifically:
- Reuse the existing Bento foundations on both platforms rather than hand-rolling a second visual layer.
- Keep mobile work anchored to the already-touched M002 surfaces only: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, and `SyncStatusView`.
- Keep web work anchored to the established App Router shell and read-model seams: `app/layout.tsx`, `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, and `app/(app)/circles/page.tsx`.
- Preserve **all existing accessibility identifiers and persisted diagnostics surfaces** because S02/S03 proof depends on them.
- Treat `bash scripts/verify-s01-live-continuity.sh` as the most trustworthy milestone-close execution surface, and continue to state plainly that the older relaunch regression / `-only-testing` selector-discovery quirk remains part of the R020 caveat unless directly retired by execution.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento palette and spacing | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | These already encode the palette from `DESIGN_DIRECTION.md`; duplicating tokens will drift fast. |
| Reusable premium containers on iOS | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Provides standardized hero/section/field surfaces with restrained gradients and borders. |
| Reusable premium containers on web | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Already map the web companion to the same shell, hero, metric, list, panel, and pill hierarchy. |
| S04 verification baseline | `scripts/verify-s01-live-continuity.sh` plus existing import/detail/web continuity tests | This is the highest-signal executable proof boundary; visual-only checks would weaken milestone truthfulness. |
| Match/review/detail truth surfaces | `ContactDraft` persisted match state + `PeopleOrganizationViewModel.PersonDetailSnapshot` projections | S03 established these as authoritative; S04 should style them, not re-derive or replace them. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento/premium direction: warm editorial paper, deep evergreen accent, muted support/warm accents, restrained hero usage, and premium-through-composition rather than loud color.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token layer for canvas/elevated/subtle surfaces, ink hierarchy, evergreen/support/warm accents, and semantic success/warning/danger tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface`; this is the correct primitive layer for touched SwiftUI screens.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already follows the “one hero + grouped launcher cards” pattern; good reuse target for any future M003 capture surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — authoritative example of **trust-surface separation**: identity, encounter, import trust, match trust, diagnostics, finalize. S04 must keep this structure intact because it is tied to S03 proof and requirement R021.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — shows how Bento grouping can coexist with recovery, recall, and recent/results surfaces while keeping `recoveredDraftRow` and recall IDs stable.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — projects merge/source continuity from `PersonDetailSnapshot`; this is the correct surface for S04 proof because it exposes merge outcome and imported-source truth without store introspection.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — uses the same hero + section grouping while staying on organization-layer data.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — demonstrates the right pattern for status-heavy Bento screens: one hero/status card, details section, attention section, and retry card.
- `web-companion/app/layout.tsx` — root App Router layout already imports `globals.css` exactly once and wraps all routes in `BentoAppFrame`, matching Next.js App Router guidance.
- `web-companion/app/globals.css` — defines web token parity with the iOS palette and provides the warm haloed shell, card hierarchy, typography, and responsive grid rules.
- `web-companion/components/bento-shell.tsx` — shared app frame and per-page hero shell composition; correct reuse boundary for additional web workspace surfaces later.
- `web-companion/components/bento-primitives.tsx` — composable presentational wrappers using `children`/props patterns that align with React composition best practices.
- `web-companion/app/(app)/people/page.tsx` — good example of a page staying on the read-model seam while rendering premium hierarchy and sync status.
- `web-companion/app/(app)/people/[id]/page.tsx` — good example of grouping timeline/source/circle continuity without bypassing `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — shows the companion can share the same shell while staying on `getCircles` and `getSyncPanel`.
- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — already encodes the truthful assembled proof boundary; execution should follow it rather than widening scope.

## Constraints

- **R024 ownership, R019/R020 support:** S04 directly owns Bento/premium refresh for touched surfaces, but it only supports milestone-close proof for live continuity and stable verification. It must not overclaim R020 closure unless the unresolved relaunch/selector issue is actually retired.
- **Preserve truthful proof boundary:** The authoritative execution surfaces remain `scripts/verify-s01-live-continuity.sh`, `AdditionalIngestionSourcesUITests`, `PeopleOrganizationViewModelTests`, `CaptureFlowAdditionalSourcesTests`, `ImportedSourcePersistenceTests`, and the web continuity/node test commands named in S04 planning.
- **Preserve identifiers:** `accessibilityIdentifier(_:)` is the right SwiftUI testing hook according to Apple docs. Existing identifiers in `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView` are part of the proof contract and should not be renamed casually.
- **Preserve seams:** Web routes must continue to read through `web-companion/lib/data/people.ts` / `live-people.ts` and route protection through the existing auth/session seam. No page-local bypasses.
- **Local-first/product-truth constraint:** Design work must not hide failure visibility, merge ambiguity, import diagnostics, or sync attention state behind decorative styling.
- **Global CSS scope constraint:** Next.js App Router docs recommend importing global CSS from the root layout for app-wide styles. The repo already does this correctly in `web-companion/app/layout.tsx`; adding page-level global imports would create conflict risk.
- **Component composition constraint:** React docs reinforce using `children`/prop-based reusable wrappers for visual shells and panels. The current web primitives already follow this pattern; duplicating bespoke markup per page would regress maintainability.

## Common Pitfalls

- **Mistaking “already styled” for “done”** — The Bento layer already exists. The real S04 risk is proof drift and inconsistency, not lack of tokens. Keep research and execution centered on finishing, not restarting.
- **Breaking test hooks while polishing** — Many touched SwiftUI views expose stable identifiers such as `draftReviewTitle`, `recoveredDraftRow`, `personDetailMergeOutcome`, `syncRetryButton`, etc. Preserve them even if layout changes.
- **Collapsing import trust and match trust** — S03 explicitly separated these review surfaces. Keeping them distinct is part of both trust and proof.
- **Overusing hero surfaces** — `DESIGN_DIRECTION.md` explicitly calls for one premium hero area per screen, not many competing highlights. Screens that turn every section into a hero card will drift away from the intended calm Bento feel.
- **Replacing persisted truth with UI-local summaries** — `PersonDetailView` and `DraftReviewView` should keep projecting persisted store/view-model truth. Styling must wrap these surfaces, not synthesize new logic in views.
- **Using selector-green output as proof** — S01/S03 recorded that `xcodebuild -only-testing` can report `Executed 0 tests`. Any S04 closeout that leans on those results without noting the caveat would be misleading.
- **Bypassing App Router shell discipline** — The web companion already uses the root layout + global CSS approach recommended by Next.js docs. Page-specific shell hacks would make the cross-surface system drift.

## Open Risks

- The unresolved S01 relaunch regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) still weakens milestone-close claims for R020. S04 must keep the caveat visible unless direct execution retires it.
- The `-only-testing` discovery quirk remains a truthfulness risk: green commands can still report `Executed 0 tests` in this generated project shape.
- The design system now spans two platforms with manually mirrored tokens; long-term drift risk exists because there is no single generated cross-platform token source.
- Web shell/card styling is centralized in `globals.css`, which is efficient now but could become brittle if M003 adds many new route-specific variations without extracting more semantic class layers.
- The current web companion appears read-model centric and deliberately restrained. Future workspace expansion could pressure S04’s component set if new dense tables/bulk operations arrive in M003.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed project skill) | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `vercel-react-best-practices` (installed project skill) | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| React | `building-components` (installed project skill) | installed |
| React | `vercel-labs/agent-skills@vercel-react-best-practices` | available, but an installed equivalent already exists in-project |
| Motion / interaction audit | `design-motion-principles` (installed skill) | installed |
| Design implementation | `frontend-design` (installed skill) | installed |

## Requirements Focus for This Slice

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove the touched mobile and web surfaces feel like one coherent premium Bento system.
  - Research implication: execution should prioritize consistency across existing touched surfaces over adding new features or broad restyles.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports this only by preserving and re-running the existing live continuity proof. It should not change the hosted boundary claims established in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports this by being honest about what executes and by not breaking existing proof surfaces. Research implication: S04 must explicitly preserve the remaining caveat language unless directly fixed.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 depends on its truth surfaces. Research implication: the visual refresh must preserve the separate review cards, diagnostics, and merge outcome projections that made R021 trustworthy.

## Source Notes from Current Slice State

- S04 plan/tasks are already marked complete and align with the codebase state: the Bento token layer and refreshed mobile/web surfaces are present.
- `find screens` confirms the Bento SVG artifacts exist (`screens/bento-home-screen.svg`, `bento-scan-review-screen.svg`, `bento-search-circles-screen.svg`, `bento-contact-memory-screen.svg`, `bento-web-dashboard-screen.svg`), which are useful reference anchors for human/UAT but not executable proof.
- `backend/schema/sync-schema.sql` is tagged as the synchronized data contract for S04, suggesting milestone-close documentation should keep schema/continuity references narrow and grounded in the existing hosted seam.

## Library / Documentation Notes

- **SwiftUI**: Apple docs confirm `accessibilityIdentifier(_:)` is the correct modern test hook for SwiftUI views; this reinforces keeping current identifiers stable during design work.
- **Next.js App Router**: Official docs support importing global CSS in the root `app/layout.tsx`, exactly how the repo already structures `web-companion/app/layout.tsx`.
- **React**: Official docs continue to recommend `children`-based compositional wrappers for reusable visual shells like cards and panels; the current `bento-shell` and `bento-primitives` components match this guidance.

## Sources

- Bento palette, restraint rules, and one-hero-per-screen guidance (source: `DESIGN_DIRECTION.md`)
- S04 goals, proof boundary, and caveat language (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- Existing mobile Bento token/primitives layer (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing touched mobile surfaces already refreshed with Bento composition (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing web Bento shell and touched routes (source: `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- S01/S02/S03 forward intelligence and known proof caveats (source: preloaded slice summaries in user context)
- SwiftUI accessibility identifier guidance (source query: "SwiftUI best practices for reusable design tokens, adaptive colors, accessibility identifiers, and semantic colors in app UI" via Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router global CSS + root layout guidance (source query: "App Router global CSS root layout server components composition best practices" via Context7 `/vercel/next.js`)
- React reusable composition guidance with `children` (source query: "reusable components composition props children server rendering friendly patterns" via Context7 `/websites/react_dev`)
- Skill discovery results for `SwiftUI`, `Next.js`, and `React` (source query: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "React"`)
