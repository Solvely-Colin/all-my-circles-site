# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports the milestone-close proof for **R019** and **R020**. In practice, that means this slice is not just “make it prettier.” It must prove that the Bento refresh is attached to the real M002 capture/review/detail/sync/companion flows, while preserving the already-established truth surfaces for hosted continuity, imported-source review, conservative matching, merge continuity, and sync diagnostics. The biggest execution risk is not visual design quality; it is accidentally weakening proof by breaking stable accessibility hooks, drifting off the existing mobile/web data seams, or overstating progress while the known mobile UI caveats remain unresolved.

The codebase already contains the right architectural direction for S04. On iOS, there is a shared `BentoTheme` plus `BentoCard` / `BentoSection` / `BentoFieldSurface` primitives, and the touched screens are already composed around those primitives. On web, there is a parallel Bento shell and primitive layer in `web-companion/components/` plus a mirrored CSS token system in `web-companion/app/globals.css`. The slice should therefore focus on **reusing and tightening these shared primitives**, verifying that touched screens stay on their existing store/view-model/read-model seams, and explicitly documenting that milestone proof still depends on truthful, actually-executing surfaces like `scripts/verify-s01-live-continuity.sh` and selected targeted tests.

## Recommendation

Take a **preservation-first Bento completion** approach:

1. Treat S04 as a **design-system application and proof-assembly** slice, not a data-model slice.
2. Preserve stable identifiers and existing authoritative seams:
   - iOS: `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and persisted `ContactDraft` / person-detail snapshot truth.
   - web: `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, `getCircles`, and `live-people.ts` failure surfaces.
3. Use the shared Bento primitives/tokens instead of page-local styling hacks.
4. Keep milestone-close claims honest: web continuity proof is real and passing; mobile Bento code exists, but the ambiguous-match/relaunch and selector-discovery caveats remain the main risk to assembled proof.

Primary recommendation: **close S04 by proving the Bento system is materially present across touched mobile and web surfaces while explicitly framing mobile verification around the truthful currently-executing surfaces, not selector-only confidence.**

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface visual token system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | Already mirror the design direction palette and status hierarchy; avoids visual drift between mobile and web. |
| Reusable elevated surfaces on iOS | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Keeps hero/section/field presentation consistent and prevents ad hoc modifiers per screen. |
| Reusable web shell and cards | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Preserves one coherent shell and keeps route refreshes on composition rather than custom markup per page. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal milestone proof surface; already reports mobile/web/smoke phases separately. |
| Imported-source and ambiguous-review UI proof | `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` | Real regression surface for S02/S03/S04 touched capture flows; better than inventing a new visual-only harness. |
| Web continuity contract | `web-companion/src/__tests__/people-sync-continuity.contract.tsx` plus mapped `people-live-continuity.test.js` runner | Truthful existing proof surface for companion continuity and preserved shell semantics. |

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research target: ensure the touched screens materially reflect the Bento design direction via shared tokens/components, not isolated cosmetic tweaks.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports milestone-close proof by ensuring refreshed mobile/web surfaces still use the real hosted continuity seam and keep diagnosable failure surfaces visible.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports proof assembly, but the main unresolved risk remains the known mobile selector/relaunch caveat. Research must treat this as still open, not implicitly retired.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve the separate trust surfaces and CTA semantics in refreshed UI.
- **R010 — Failure visibility for sync and data confidence**
  - Already validated, but S04 must not collapse diagnostics into decorative copy or hide failure states behind premium styling.

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: restrained neutral foundation, single premium hero per screen, evergreen accent, warm support tone, semantic status colors, premium-not-flashy restraint.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento token layer; already mirrors the warm paper / graphite / evergreen palette from the design direction.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical iOS presentation primitives for hero cards, sections, confidence badges, and field surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — premium launcher composition already exists; preserves capture entrypoint identifiers such as `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, and `phoneContactsEntryLink`.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — critical S04 mobile proof surface; preserves separate sections for identity, encounter, import trust, match trust, diagnostics, and finalize, with stable identifiers like `draftSourceProvenanceTitle`, `draftMatchSectionTitle`, and `draftFinalizeButton`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — premium detail dashboard built on projected saved-memory truth surfaces, including merge continuity and source capture summaries.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync dashboard that keeps badge/account/pending/failure/retry surfaces explicit.
- `web-companion/app/layout.tsx` — imports global CSS exactly once at the root and wraps routes in `BentoAppFrame`, which matches Next.js App Router guidance.
- `web-companion/app/globals.css` — canonical web Bento token system; mirrors mobile palette and shell hierarchy.
- `web-companion/components/bento-shell.tsx` — shared app frame, topbar, and route hero shell.
- `web-companion/components/bento-primitives.tsx` — reusable web status/metric/list/pill/timeline primitives.
- `web-companion/app/(app)/people/page.tsx` — people overview uses the existing read-model seam and projects sync state, recent people, and search results into the Bento shell.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail uses `getPersonDetail` and keeps source continuity visible rather than flattening it.
- `web-companion/app/(app)/circles/page.tsx` — circles hierarchy route shares the same Bento shell and status treatment.
- `web-companion/lib/data/live-people.ts` — authoritative live web failure surface for structured continuity errors; styling work must not bypass this seam.
- `scripts/verify-s01-live-continuity.sh` — strongest assembled proof command because it executes real mobile/web continuity checks with phase-level reporting.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — real mobile UI proof for new capture entrypoints, review semantics, and the ambiguous-match review path.
- `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md` — explicit S04 proof-boundary contract: preserve semantics, don’t invent a new harness, keep the selector/relaunch caveat visible.
- `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md` — confirms mobile Bento code landed, but verification is still red because of the ambiguous-match runtime/test path.
- `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md` — confirms the web Bento shell/routes were refreshed and truthfully verified against the existing continuity seam.

## Constraints

- **S04 is not allowed to bypass established data seams.** Mobile surfaces must stay on store/view-model truth; web surfaces must stay on `people.ts` / `live-people.ts` and authenticated route helpers.
- **The slice must preserve stable accessibility/test hooks.** `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, and capture launcher identifiers are already used by proof surfaces.
- **The known mobile verification caveats remain real.** Class-path `-only-testing` can still report `Executed 0 tests`, and the relaunch/ambiguous-match paths are still fragile.
- **Hosted continuity proof is intentionally narrow.** S01 truthfully covers the supported contact/source-capture boundary; S04 should not imply broader hosted-entity coverage.
- **Design work must stay attached to touched real product flows.** The milestone definition rejects screenshot-only polish.
- **Global CSS should remain root-scoped in App Router.** Next.js docs recommend importing global CSS from root layout; this is already the current pattern in `web-companion/app/layout.tsx`.

## Common Pitfalls

- **Breaking UI-test identifiers during visual cleanup** — keep existing identifiers such as `draftFinalizeButton`, `draftMatchKeepSeparateAction`, `syncStatusBadge`, and person-detail identifiers intact even if layout containers change.
- **Collapsing trust surfaces into one “nice-looking” summary** — keep import trust, match trust, diagnostics, and finalize readiness separate in `DraftReviewView`; that separation is part of validated behavior from S03.
- **Restyling by re-deriving new view-local state** — wrap the existing truthful projections (`ContactDraft`, `PersonDetailSnapshot`, `SyncStatusViewModel`) instead of creating parallel UI-only computed state.
- **Claiming R020 is retired because web proof is green** — mobile proof remains caveated; milestone-close output must say so plainly unless the ambiguous-match/relaunch path is actually fixed and re-verified.
- **Bypassing the web route helpers for local browser polish** — if local dev output needs alignment, mirror the route shell while still calling the same render helpers/data seam, as already done in `server.mjs`.
- **Overusing colored pills/cards** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and competing highlights. The system should have one hero moment per screen.

## Open Risks

- The main S04 risk is **proof asymmetry**: web Bento refresh is verified, but mobile assembled proof is still weakened by the ambiguous-match seeded path and selector discovery quirk.
- The ambiguous-match failures appear to be **runtime-path or seeded-navigation issues**, not Bento visual rendering issues. If unresolved, milestone proof will still require an explicit caveat even if the screens look complete.
- iOS and web Bento tokens are mostly aligned, but future ad hoc tweaks could cause **cross-surface divergence** if not kept inside the shared token/primitives layer.
- The local `server.mjs` is a verification mirror, not a full Next runtime. Future agents could accidentally treat it as the source of truth instead of the App Router route files.

## Technology and Skill Discovery

Directly relevant technologies for S04:
- SwiftUI
- Next.js App Router
- React
- Playwright/browser-style UI verification

Installed / available skills already present in system prompt:
- **Installed:** `frontend-design` — directly relevant to the Bento refresh and premium composition work.
- **Installed:** `swiftui` — directly relevant to the touched iOS surfaces.
- **Installed:** `vercel-react-best-practices` is listed in available skills metadata, though the local skill file path in this environment did not resolve during read.
- **Installed:** `playwright-dev` — relevant if browser proof/harness work needs deeper inspection.

Promising not-yet-installed skills found via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| React | `vercel-labs/agent-skills@vercel-react-best-practices` | available — install with `npx skills add vercel-labs/agent-skills@vercel-react-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Relevant Library Guidance

### SwiftUI
Context7 confirms that `accessibilityIdentifier(_:)` is the correct SwiftUI mechanism for test hooks and that it is explicitly intended for automated testing. This supports the existing S04 approach: preserve identifiers while changing composition.

### Next.js App Router
Context7 confirms global CSS should be imported in the root App Router layout. The current `web-companion/app/layout.tsx` pattern is correct and should remain the only global CSS entrypoint.

### React
React docs reinforce that component identity and state preservation/reset depend on position and `key`. For S04, this mainly matters if route card/timeline subtrees are refactored: preserve stable keys for mapped lists and avoid accidental state resets through unnecessary tree churn.

## Implementation Constraints and Slice-Specific Guidance

- Prefer **shared primitive refinement** over screen-local one-offs. If a new visual need appears on multiple surfaces, add it to Bento primitives instead of patching each screen separately.
- For mobile verification, prefer **explicitly executed tests** over broad selector-only invocations. Any report should distinguish “green command” from “actually executed tests.”
- Keep S04 completion language tied to **assembled milestone proof**:
  - web continuity and refreshed web surfaces: strong and already verified
  - mobile refreshed surfaces: code present, but still dependent on truthful handling of the ambiguous-match/relaunch caveat
- If additional debugging is needed, start from:
  - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - `AllMyCircles/App/UITestSeeder.swift`
  - `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
  - latest `xcresult` referenced in `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md`

## Sources

- Bento visual direction, palette, restraint rules, and one-hero-per-screen guidance (source: `DESIGN_DIRECTION.md`)
- iOS shared Bento token/primitives contract (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched-surface implementations and preserved test hooks (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`)
- Web shared shell/primitives and route composition on existing seams (source: `web-companion/app/layout.tsx`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful S04 proof boundary and current caveats (source: `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md`, `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md`, `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md`)
- SwiftUI testing identifiers guidance (source: Context7 `/websites/developer_apple_swiftui`, query: `accessibilityIdentifier semantic colors materials scrollview forms sections cards best practices`)
- Next.js App Router global CSS guidance (source: Context7 `/vercel/next.js`, query: `App Router root layout global css server components route composition best practices`)
- React key/state preservation guidance (source: Context7 `/websites/react_dev`, query: `preserving state with keys list rendering semantic components server rendered routes`)
