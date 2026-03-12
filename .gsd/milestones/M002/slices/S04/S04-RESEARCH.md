# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close truth for **R019** and **R020**. Research for this slice should therefore center on two things at once: (1) whether the touched mobile and web surfaces can honestly read as one Bento-guided premium system, and (2) whether that refresh preserves the already-proven continuity, review, matching, and diagnostics seams instead of weakening them behind attractive UI. The main failure mode is not mediocre styling; it is breaking stable proof hooks or overstating milestone completeness while the known mobile verification caveats remain real.

The codebase already has the right implementation shape for a preservation-first refresh. On iOS, a shared Bento token/primitives layer exists in `AllMyCircles/Features/Shared/Bento/`, and the touched M002 screens compose through it. On web, the same pattern exists via `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx`, with App Router root-level global CSS wiring that matches current Next.js guidance. The recommended path is to keep building on those shared primitives, preserve existing data/view-model boundaries and accessibility identifiers, and treat truthful executed proof surfaces as more important than any design polish claim.

## Recommendation

Take a **preservation-first Bento completion** approach:

1. Reuse the existing cross-surface Bento primitives instead of inventing screen-local styling.
2. Keep all touched views on their established truth seams:
   - iOS: `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, persisted `ContactDraft`, and projected `PersonDetailSnapshot`.
   - web: `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, `getCircles`, and `live-people.ts` structured failures.
3. Preserve stable identifiers and semantic assertions already used by UI and contract tests, especially in `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, and the capture home entrypoints.
4. Keep milestone-close language honest: hosted continuity proof remains real; web verification is trustworthy; mobile proof still carries the selector/relaunch/ambiguous-review caveat and should not be laundered behind the refresh.

Primary recommendation: **close S04 by proving that the Bento system is materially present across touched mobile and web surfaces while explicitly anchoring proof to the repo’s actually-executing continuity and targeted semantic tests.**

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface token system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | Already mirror the intended warm paper / graphite / evergreen hierarchy and reduce cross-surface drift. |
| Shared elevated surfaces on iOS | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Provides one card/section/field vocabulary for hero, status, trust, and detail composition. |
| Shared shell and route primitives on web | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Keeps route refresh work compositional and prevents page-by-page design drift. |
| Mobile review/detail truth surfaces | `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, `CaptureHomeView` | Already expose the stable identifiers and semantic structure that proof surfaces depend on. |
| Web continuity proof surface | `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `src/__tests__/people-live-continuity.test.js` | Truthful existing proof surfaces that validate continuity/data shell semantics without inventing fake screenshot checks. |

## Active Requirements This Slice Owns or Supports

- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: **M002/S04**
  - Research target: ensure touched mobile and web surfaces materially reflect the Bento direction via shared tokens/components and not isolated cosmetic tweaks.
- **R019 — Production-ready backend continuity**
  - Supporting slice: **M002/S04**
  - Research target: ensure the visual refresh does not bypass or weaken the hosted mobile/backend/web continuity seam already established in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Supporting slice: **M002/S04**
  - Research target: understand which proof surfaces are truthful today, what remains caveated, and how S04 should avoid worsening verification reliability.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Supporting slice: **M002/S04**
  - Research target: preserve the separate import trust, match trust, and finalize trust surfaces introduced in S03 while refreshing the UI.

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento token layer with warm paper/elevated/subtle surfaces, graphite text hierarchy, evergreen/support/warm accents, and status/confidence mappings.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical iOS presentation primitives for cards, sections, confidence badges, and field surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — refreshed launcher surface with preserved entrypoint identifiers like `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, `phoneContactsEntryLink`, and `reviewCurrentDraftLink`.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — critical truth surface for S04; already separates identity, encounter, import trust, match trust, diagnostics, and finalize sections, preserving identifiers such as `draftSourceProvenanceTitle`, `draftMatchSectionTitle`, `draftMatchGuidanceText`, and `draftFinalizeButton`.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — premium list/recovery/recall composition built on `PeopleOrganizationViewModel` without introducing UI-only summary state.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-detail truth surface for merged encounter/source continuity; keeps identifiers like `personDetailMergeOutcome`, `personDetailSourceKind_*`, and `personDetailEncounterRow_*`.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — circle summary route using the same Bento hierarchy while staying on persisted organization summaries.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync attention surface built on `SyncStatusViewModel`; preserves failure phase/code/summary and retry affordances.
- `web-companion/app/layout.tsx` — root App Router layout importing `./globals.css` exactly once and wrapping all routes in `BentoAppFrame`.
- `web-companion/app/globals.css` — canonical web Bento token and shell contract; mirrors the mobile palette and hierarchy.
- `web-companion/components/bento-shell.tsx` — shared warm app frame, topbar, and hero shell.
- `web-companion/components/bento-primitives.tsx` — shared web status/metric/list/pill/timeline primitives.
- `web-companion/app/(app)/people/page.tsx` — people overview route composed from `getRecentPeople`, `getSyncPanel`, and `searchPeople`; styling stays on the existing read-model seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route built on `getPersonDetail`; preserves merged identity, timeline, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — circles route composed via `getCircles` and `getSyncPanel`; keeps continuity and retry state visible.
- `web-companion/lib/data/live-people.ts` — authoritative structured failure surface for live continuity; any design work must continue surfacing these errors rather than swallowing them.

## Constraints

- **S04 must not bypass established seams.** Mobile views must remain projections of `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and persisted draft/detail models. Web routes must remain on `people.ts` / `live-people.ts` plus session helpers.
- **S04 must preserve existing accessibility/test hooks.** The current review, detail, sync, and launcher identifiers are already used by targeted proof surfaces.
- **S04 visual work cannot become fake proof.** Screenshot-only validation, preview-only shells, or alternate “design harness” routes do not satisfy milestone proof.
- **Next.js global CSS should remain rooted in App Router layout.** Context7 confirms global CSS belongs in root `app/layout.tsx`; the existing `web-companion/app/layout.tsx` pattern is correct.
- **Proof claims must remain narrower than visual claims.** The hosted continuity boundary is real but still intentionally limited; the unresolved mobile relaunch/selector/ambiguous-review caveats remain real as well.

## Common Pitfalls

- **Collapsing trust surfaces into one attractive summary** — keep import trust, match trust, diagnostics, and finalize readiness separate in `DraftReviewView`; S03 explicitly validated that separation.
- **Restyling by introducing new UI-only state** — use the existing projected state from store/view-model/read-model seams; do not re-derive merge, continuity, or trust summaries in the view layer.
- **Breaking stable identifiers during cosmetic cleanup** — any renamed accessibility identifier can silently invalidate targeted UI proof even when the screen looks correct.
- **Adding page-local web CSS instead of shared primitives** — route-level styling hacks will quickly drift from the shared Bento system.
- **Overstating R020 progress** — green targeted commands are not enough if they still hide selector-discovery or execution gaps; milestone proof must distinguish truly executing surfaces from caveated ones.

## Open Risks

- The main S04 risk is **proof asymmetry**: the web Bento refresh has a solid verification path, while mobile assembled proof still depends on partially fragile targeted runs and known caveats.
- The ambiguous mobile review failures appear to be **runtime-path or seeded-navigation issues**, not visual composition problems. If unresolved, S04 must still close with explicit limitation language.
- iOS and web Bento systems are aligned today, but **ad hoc tweaks outside shared primitives** could create cross-surface divergence quickly.
- Because S04 spans both product surfaces and milestone-close artifacts, there is risk of **documentation drift** if proof boundaries and visual claims are not updated together.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| Frontend / premium UI composition | `frontend-design` | installed / available |
| SwiftUI | `swiftui` | installed / available |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| SwiftUI expert patterns | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |

Notes:
- The installed `frontend-design` skill is directly relevant to the Bento refresh.
- The installed `swiftui` skill is directly relevant to the iOS touched surfaces.
- The additional discovered skills are promising but should only be installed if the user wants more specialized App Router or SwiftUI guidance.

## Relevant Documentation Notes

- Context7 for **Next.js** confirms that in App Router, global CSS should be imported in the root layout. The current `web-companion/app/layout.tsx` pattern is correct and should remain the only global CSS entrypoint.
- The current web route composition already follows this guidance: `import './globals.css'` in root layout, then shared shell/primitives consumed by route files.

## Practical Execution Guidance for S04

- Prefer **shared primitive refinement** over screen-local one-offs. If multiple surfaces need the same visual treatment, add it to Bento primitives.
- On iOS, treat `DraftReviewView` and `PersonDetailView` as the highest-risk surfaces because they carry the strongest truth/proof responsibilities.
- On web, treat `people/page.tsx`, `people/[id]/page.tsx`, and `circles/page.tsx` as composition layers only; continuity and failure semantics should continue to come from `lib/data/*`.
- Use semantic verification rather than aesthetic speculation: preserved headings, panels, identifiers, continuity cards, and error-free browser/runtime signals are better proof than screenshot narration.
- If milestone-close evidence is assembled, explicitly distinguish:
  - **verified and executing**: hosted continuity script, web contract/integration tests, browser assertions on local web routes.
  - **still caveated**: older mobile selector-discovery/relaunch/ambiguous-review paths.

## Sources

- Bento visual direction, restraint rules, and one-hero-per-screen guidance (source: `DESIGN_DIRECTION.md` and S04 plan references)
- iOS shared Bento token/primitives contract (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched-surface implementations and preserved test hooks (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `CirclesHomeView.swift`, `SyncStatusView.swift`)
- Web shared shell/primitives and route composition on existing seams (source: `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Structured live continuity failure contract (source: `web-companion/lib/data/live-people.ts`)
- Existing truthful proof surfaces for continuity and companion behavior (source: `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `web-companion/src/__tests__/people-live-continuity.test.js`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`)
- Next.js App Router global CSS guidance (source: Context7 `/vercel/next.js`, query: `App Router global CSS root layout guidance`)
