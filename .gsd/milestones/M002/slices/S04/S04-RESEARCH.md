# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021**. The slice is not a blank-slate design exercise; it is a constrained assembly task that must wrap the already-proven M002 runtime seams in one coherent Bento system without weakening truthful proof. The main implementation boundary is clear in the current code: iOS already has shared Bento tokens/primitives in `AllMyCircles/Features/Shared/Bento/`, and the web companion already has matching shell/primitives in `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx`. Research therefore points to a reuse-first approach: style the touched surfaces by composing those primitives around existing persisted trust, sync, and detail projections rather than inventing new presentation models.

The biggest delivery risk is not visual design ambition; it is accidentally obscuring or bypassing the product-truth surfaces that earlier slices established. On mobile, `DraftReviewView` must continue to keep import trust, match trust, diagnostics, and finalize readiness separate, with stable accessibility identifiers intact for UI proof. On web, the refreshed pages must continue to read through `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts`, preserving the session/read-model seam and structured live continuity errors. The largest milestone-close caveat is still R020: the known targeted `xcodebuild -only-testing` selector quirk and the remaining mobile red path must be stated plainly in S04 proof rather than masked by a premium visual refresh.

## Recommendation

Take a **shared-primitives assembly approach**:

1. **Use the existing Bento token layers as the only visual foundation** for both SwiftUI and web companion routes.
2. **Refresh only the M002-touched screens**: mobile capture home, draft review, people, person detail, circles, and sync status; web people overview, person detail, and circles.
3. **Preserve semantic/testing hooks exactly** on the trust-critical surfaces, especially in `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, and the web continuity pages/tests.
4. **Close proof truthfully** with the hosted continuity script and actually executing web/mobile proof surfaces, while explicitly recording that R020 is still limited by the known mobile selector/relaunch issues if they remain.

Why: this slice’s success criterion is “premium, calm, intentional across assembled flows,” not “new architecture.” The repo already contains the right architectural seams from S01–S03. The correct move is to improve hierarchy, shell, spacing, sectioning, and tone on top of those seams while preserving the same diagnostics and identifiers that earlier proof depends on.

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
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — trust-critical screen. Keep separate sections for identity, encounter context, capture source/import trust, match trust, diagnostics, and finalize state. Preserve existing accessibility identifiers.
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

## Constraints

- **S04 directly owns R024** and must visibly improve touched mobile/web surfaces, but it cannot claim success through screenshots alone; refreshed surfaces must still sit on real shipped runtime boundaries.
- **S04 supports R019**, so the hosted continuity seam must remain intact. On web, do not bypass `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, or live adapter selection in `people.ts` / `live-people.ts`.
- **S04 supports R021**, so import trust, match trust, diagnostics, merge summaries, and source-capture continuity must remain visible rather than being collapsed into generic marketing-style hero copy.
- **R020 remains partially unresolved from S01/S03.** The slice must not treat visual polish as proof that the UI-test problem is fixed.
- **SwiftUI testing hooks are part of the contract.** Apple’s `accessibilityIdentifier(_:)` remains the recommended way to preserve UI-test targeting on SwiftUI views.
- **Next.js App Router global styles belong in the root layout.** Current `web-companion/app/layout.tsx` already matches official guidance; keep global CSS imported there once.
- **The product remains local-first.** S04 must not introduce UI assumptions that require live backend availability to render useful capture/review/detail states.

## Common Pitfalls

- **Blending trust surfaces together** — Keep imported-source trust, ambiguous-match trust, diagnostics, and finalize readiness in separate cards/sections. S03 established this separation for a reason.
- **Restyling by duplicating primitives per screen** — Extend `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoShell`, and web Bento primitives instead of creating one-off wrappers that drift across surfaces.
- **Bypassing read-model seams for convenience** — Web pages should keep using the existing people/live-people adapters. Pulling data directly in route code would weaken R019 proof.
- **Breaking stable identifiers while polishing** — Mobile UI verification depends on identifiers like `draftReviewTitle`, `draftSourceProvenanceTitle`, `personDetailSourceKind_*`, `syncStatusBadge`, etc. Styling work must preserve them.
- **Over-indexing on hero chrome** — Bento hierarchy should elevate one hero/status moment per screen, but not hide the operational content users need to inspect.
- **Treating green `xcodebuild` output as enough** — The repo still has an `Executed 0 tests` selector/discovery quirk. Verification language should distinguish real executed proof from false-green selector runs.

## Open Risks

- The remaining mobile ambiguous-review/relaunch regression may still block a fully green milestone-close proof even if the refreshed screens look complete.
- Visual changes in `DraftReviewView` are high-risk because that screen carries the densest combination of persisted trust, validation, and finalize state.
- The web companion currently relies on shared global CSS; uncontrolled additions there could cause route-wide regressions because App Router global styles apply across the app.
- Mobile and web Bento tokens can drift subtly if colors/spacing get changed in only one platform implementation.
- The web `lint` command surface was previously missing in task-level work; if verification expects it, confirm the actual package script contract instead of assuming it exists.

## Slice Requirement Targeting

- **R024 (primary owner):** Research focus should stay on shared Bento token usage, premium hierarchy, restrained hero/status moments, and reusable component extraction on touched M002 surfaces.
- **R019 (supporting):** Protect the hosted continuity seam and structured live-error surfaces while refreshing web shell/routes and sync-related UI.
- **R020 (supporting):** Preserve truthful verification hooks and closeout language; do not introduce selector churn or claim caveats are retired unless real executed proof shows it.
- **R021 (supporting):** Keep review/detail enrichment visible through explicit provenance, diagnostics, source continuity, and merge outcome sections.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| Frontend UI design | `frontend-design` | installed / available in system prompt |
| React / Next.js performance & patterns | `vercel-react-best-practices` | installed / available in system prompt |
| SwiftUI | `swiftui` | installed / available in system prompt |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discoverable, not installed (`npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`) |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discoverable, not installed (`npx skills add wshobson/agents@nextjs-app-router-patterns`) |
| React | `vercel-labs/agent-skills@vercel-react-best-practices` | discoverable and already effectively covered by installed local skill; no install needed |

## External Documentation Notes

- **SwiftUI accessibility identifiers:** Apple documents `accessibilityIdentifier(_:)` as the supported mechanism for testing hooks on SwiftUI views. This reinforces keeping identifiers stable through S04 styling changes rather than replacing them with visual-only structure.
- **Next.js App Router global CSS:** Official Next.js guidance is to import global CSS in the root layout, matching the current `web-companion/app/layout.tsx` setup. S04 should keep app-wide Bento shell styles there rather than scattering global imports across routes.
- **Next.js Server Component data fetching:** Official patterns support async Server Components fetching data directly while preserving cache/no-store semantics. The current route modules already follow this style and should continue reading through the existing seam helpers.
- **React list/composition guidance:** React docs reinforce extracting reusable components and using stable keys from data rather than array indexes when practical. Existing route composition mostly follows this; future changes should preserve data-derived keys where IDs are available.

## Sources

- M002 slice and milestone context from preloaded roadmap/context/summaries, especially S01–S03 forward intelligence.
- Apple SwiftUI docs on `accessibilityIdentifier(_:)` via Context7 (`/websites/developer_apple_swiftui`).
- Next.js App Router docs on root layout global CSS and server-component data fetching via Context7 (`/vercel/next.js`).
- React docs on list rendering, keys, and component extraction via Context7 (`/websites/react_dev`).
- Repo code inspection:
  - `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
  - `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
  - `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
  - `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
  - `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
  - `AllMyCircles/Features/People/Views/PersonDetailView.swift`
  - `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
  - `web-companion/app/layout.tsx`
  - `web-companion/app/globals.css`
  - `web-companion/components/bento-shell.tsx`
  - `web-companion/components/bento-primitives.tsx`
  - `web-companion/app/(app)/people/page.tsx`
  - `web-companion/app/(app)/people/[id]/page.tsx`
  - `web-companion/app/(app)/circles/page.tsx`
  - `web-companion/lib/data/people.ts`
  - `web-companion/lib/data/live-people.ts`
  - `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - `web-companion/src/__tests__/people-live-continuity.test.js`
