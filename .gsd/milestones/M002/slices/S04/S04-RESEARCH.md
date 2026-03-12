# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns milestone-close assembly for **R024** and supports closeout evidence for **R019**, **R020**, and **R021**. This slice is therefore not just a styling pass. It must prove that the M002 mobile and web flows now look and feel like one coherent Bento-guided product, while preserving the real continuity, review, merge, and diagnostics seams already established in S01–S03.

The repo is already much farther along than a greenfield research pass would normally expect. On iOS, a shared Bento token/primitives layer already exists in `AllMyCircles/Features/Shared/Bento/`, and the key touched screens now consume it: `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, and `SyncStatusView` are clearly on the Bento system, with `RootView` still acting as the assembly seam. On web, the companion already has shared shell and primitive components plus route-level Bento composition in `people`, `people/[id]`, and `circles`. That means S04 should focus on **coherence, completeness, and truthful proof**, not inventing a second design system.

The biggest execution risk is not visual design anymore; it is proof honesty. S01 and S03 both record that some targeted `xcodebuild -only-testing` invocations can still report success with `Executed 0 tests`, and S01 still carries the unresolved relaunch recovery regression. So S04 research recommends treating `scripts/verify-s01-live-continuity.sh` plus known-executing mobile/web tests as the authoritative milestone proof surface, and explicitly documenting any still-fragile selector forms instead of over-claiming that R020 is fully retired.

## Slice Requirement Targeting

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research target: confirm the touched mobile and web surfaces actually share one premium Bento vocabulary and that the refresh is present in shipped product surfaces, not just tokens or screenshots.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports final integrated proof only.
  - Research target: ensure the refreshed surfaces still read through the real hosted continuity seam and continue surfacing sync/live-read failures truthfully.

- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports truthful milestone-close verification, but inherited fragility remains.
  - Research target: identify which commands are authoritative versus which targeted selector forms are still false-green.

- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03.
  - Research target: ensure Bento work preserves import trust, match trust, diagnostics, and saved merge/source continuity as visible first-class surfaces.

## Recommendation

Use the **existing shared Bento layers as the only design-system authority** and spend S04 effort on consistency passes plus assembled proof. On iOS, that means continuing to compose screens with `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and the existing tone/badge patterns. On web, that means extending the current `BentoAppFrame`, `BentoShell`, and `bento-primitives` rather than adding page-local styling islands.

For proof, anchor milestone closeout on three evidence classes:
1. **Functional continuity proof** — `bash scripts/verify-s01-live-continuity.sh`
2. **Touched-surface proof** — mobile screens and web routes that actually ship the Bento refresh
3. **Truth-surface proof** — import trust, match trust, merge continuity, and sync failure visibility still present after the visual pass

If a targeted iOS selector still returns `Executed 0 tests`, do not count it as proof. Either replace it with a selector shape that actually executes or record it as an explicit remaining caveat under R020.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS Bento tokens and tones | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already defines the warm paper / graphite / evergreen / support / warm palette, spacing, radius, and tone semantics from `DESIGN_DIRECTION.md`. |
| Shared iOS premium containers | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Already provides the reusable card, section, badge, and field-surface vocabulary used by touched mobile screens. |
| Web shell and route hierarchy | `web-companion/components/bento-shell.tsx` | Already centralizes the app frame, top bar, hero shell, and shared wrapper structure for App Router routes. |
| Web primitive composition | `web-companion/components/bento-primitives.tsx` | Already provides pills, panels, list cards, metric cards, status cards, section headers, and timeline composition. |
| Mobile saved-detail truth | `PeopleOrganizationViewModel.PersonDetailSnapshot` | S03 made this the authoritative projection for merge outcome and source continuity; styling should consume it rather than reconstructing state. |
| Web continuity data seam | `web-companion/lib/data/people.ts` + `web-companion/lib/data/live-people.ts` | Already owns seed/live runtime selection, authenticated reads, structured errors, and `cache: 'no-store'` continuity behavior. |
| Milestone continuity verification | `scripts/verify-s01-live-continuity.sh` | S01 names this as the most trustworthy integrated proof surface because it executes real mobile, web, and smoke phases separately. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual intent: restrained neutral foundation, deep evergreen accent, warm support, calm hierarchy, one premium hero moment per screen, and a bias against noisy AI-style gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS token contract mirroring the design direction.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical iOS composition primitives for cards, sections, confidence badges, and field surfaces.
- `AllMyCircles/App/RootView.swift` — top-level assembly seam for capture, people, circles, and sync tabs. If S04 needs a more coherent tab-level presentation, this is the integration boundary.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already expresses the premium launcher pattern with a single hero/status card and calmer entry cards.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already preserves the critical review structure: identity, encounter context, import trust, match trust, diagnostics, and finalize.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merge history, source continuity, memberships, and encounter timeline from the S03 snapshot model.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already provides the premium sync dashboard and is the main user-facing R019/R010 status surface.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — authoritative mobile projection for recent people, recall results, person detail, source summaries, and merge outcome summaries.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — authoritative mobile sync state projection with state, badge text, pending counts, failure code/phase, retry count, and timestamps.
- `AllMyCircles/App/AllMyCirclesApp.swift` — app composition seam for launch config, session, sync backend, and seeded sync runtime scenarios used in proof.
- `web-companion/app/globals.css` — mirrored Bento CSS token and layout system already applied through the App Router root layout.
- `web-companion/components/bento-shell.tsx` — shared app frame and hero shell for the companion.
- `web-companion/components/bento-primitives.tsx` — shared route-level primitives for cards, panels, pills, lists, metrics, and timelines.
- `web-companion/app/(app)/people/page.tsx` — Bento-styled people overview still reading only through `getRecentPeople`, `getSyncPanel`, and `searchPeople`.
- `web-companion/app/(app)/people/[id]/page.tsx` — Bento-styled person detail still reading only through `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — Bento-styled circles route still reading only through `getCircles` and `getSyncPanel`.
- `web-companion/lib/data/people.ts` — authoritative web companion snapshot and read-model seam.
- `web-companion/lib/data/live-people.ts` — authoritative live continuity adapter with structured failure codes and `cache: 'no-store'` fetch behavior.

## Constraints

- **Local-first must remain intact.** S04 must not introduce UI assumptions that make account/backend availability feel required for capture usefulness.
- **S04 is scoped to touched M002 surfaces, not the entire product.** Decision D032 keeps this as a milestone-owned refresh, not a global redesign.
- **Trust surfaces must survive the polish.** Import trust, match trust, merge diagnostics, source continuity, and sync failure visibility are part of the product contract, not implementation noise.
- **Do not bypass established data seams.** Web routes should keep reading through `protectAppRoute` and the `lib/data/people.ts` helpers; mobile should keep projecting persisted truth through existing view models.
- **Do not rely on false-green iOS selector forms.** S01 and S03 both document that some targeted `-only-testing` patterns still return `Executed 0 tests`.
- **Keep stable accessibility/test anchors.** Existing `accessibilityIdentifier` hooks are part of the truthful verification surface.
- **Stay within the already-proven hosted continuity boundary.** S01 only truthfully proves contact/source-capture continuity plus matching web live reads; S04 should not overstate broader hosted write coverage.

## Common Pitfalls

- **Treating token creation as requirement completion** — R024 is not satisfied by a palette file; the touched user-facing flows must visibly share the Bento system.
- **Adding one-off screen styling** — This weakens coherence and makes later extension harder. Extend shared Bento primitives instead.
- **Flattening diagnostics into generic status copy** — Failure codes, match decisions, source diagnostics, and merge outcome summaries should remain inspectable.
- **Breaking test/accessibility identifiers during cleanup** — Keep or extend identifiers on semantically important elements.
- **Using non-executing targeted selectors as milestone proof** — A green command with `Executed 0 tests` is still not proof.
- **Letting web presentation drift off the data seam** — The companion should remain a styled projection of the same read-model/runtime contract, not a second model layer.

## Verification Implications

### Highest-confidence proof surfaces
- `bash scripts/verify-s01-live-continuity.sh`
  - Still the highest-signal integrated proof because it executes real mobile hosted checks, web live continuity checks, and a smoke phase separately.
- `web-companion/src/__tests__/people-live-continuity.test.js`
  - Still the authoritative web live-continuity proof surface.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - Still the authoritative web contract surface around the companion snapshot.
- Targeted iOS tests that are confirmed to **actually execute**
  - Prefer exact test targets/known-good command shapes over path-style selectors that can report `0 tests`.

### Touched product surfaces that matter most for closeout
Mobile:
- `CaptureHomeView`
- `DraftReviewView`
- `PersonDetailView`
- `SyncStatusView`
- plus the mobile people/recall surface assembled through `RootView` / `PeopleHomeView`

Web:
- `/people`
- `/people/[id]`
- `/circles`

### Proof guidance
S04 closeout should separate four evidence categories:
1. **Design proof** — touched mobile/web surfaces visibly use one Bento system
2. **Continuity proof** — hosted continuity script remains green
3. **Truth-surface proof** — review/source/merge/sync diagnostics remain visible after the refresh
4. **Verification honesty** — any selector forms still yielding `Executed 0 tests` remain explicitly documented

## Dependency / Architecture Notes

### iOS design-system state
The iOS Bento layer is already substantial enough to serve as the full S04 foundation:
- `BentoTheme.Palette` aligns closely with `DESIGN_DIRECTION.md`
- `BentoCard` supports neutral/active/success/warning/danger tones and emphasized hero states
- `BentoFieldSurface` standardizes inset readouts and field rows
- the touched screens already consume these primitives instead of local color islands

Implication: S04 should mostly tighten consistency and fill any remaining touched-screen gaps, not start over.

### Web design-system state
The web side is also already in a good structural position:
- `globals.css` defines the mirrored token contract and responsive shell/layout vocabulary
- `BentoAppFrame` and `BentoShell` provide shared route framing
- `BentoMetricCard`, `BentoStatusCard`, `BentoListCard`, `BentoPanel`, `BentoPill`, and `BentoTimeline` cover current route needs

Implication: route work should stay compositional and shared, not page-specific.

### Truth-surface state from S03
S03 established the durable truth boundaries that S04 must preserve:
- draft-side: `ContactDraft.matchCandidates`, `matchDecision`, `matchReviewState`, `matchAttentionState`
- saved-detail side: `PeopleOrganizationViewModel.PersonDetailSnapshot.sourceCaptureSummaries` and `.mergeOutcomeSummary`

Implication: S04 styling and proof should consume these existing truth surfaces rather than introducing alternate summaries.

## Documentation / Library Notes

### SwiftUI
Relevant documentation signal:
- SwiftUI’s accessibility model expects meaningful labels for functional imagery and semantic view labeling; decorative visuals should stay decorative.
- Stable accessibility hooks remain important for UI verification.
- SwiftUI materials/background semantics exist, but the current repo already has a stronger token-based Bento surface; any material usage should stay restrained and attached to bars/overlays rather than replacing the palette system.

Practical implication:
- Keep `accessibilityIdentifier` anchors on semantically important readouts and actions.
- Prefer current shared token primitives over ad hoc materials everywhere.

### Next.js App Router
Relevant documentation signal:
- Shared route framing belongs in the root layout and shared server-component composition.
- Authenticated/fresh data should use dynamic server reads with `cache: 'no-store'`, which matches the current live continuity adapter.
- Global CSS belongs at the root layout level, which the repo already does.

Practical implication:
- Keep the Bento shell centered in `app/layout.tsx` and shared shell/primitives.
- Preserve `no-store` live reads in `live-people.ts` for continuity-sensitive data.

## Open Risks

- **R020 may still remain only partially retired** if S04 cannot replace the still-fragile targeted selector forms with fully truthful mobile UI command contracts.
- **The unresolved relaunch recovery regression from S01** may still limit how much of assembled milestone proof can be claimed for capture/recall UI flows.
- **Visual consistency could still feel uneven across iOS and web** if both sides share tokens but not similar hierarchy and restraint.
- **Companion pages could become presentation-heavy without stronger semantics** if future edits hardcode copy/layout around current fixtures instead of staying grounded in the existing read-model seam.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `vercel-react-best-practices` | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Design system / UI patterns | `building-components` | installed |
| Design system / UI patterns | `frontend-design` | installed |
| Design system / UI patterns | `wshobson/agents@design-system-patterns` | available — `npx skills add wshobson/agents@design-system-patterns` |
| Design system / UI patterns | `google-labs-code/stitch-skills@design-md` | available — `npx skills add google-labs-code/stitch-skills@design-md` |

## Sources

- Preloaded requirement/roadmap/context/decision summaries for M002 and slices S01–S03 (source: provided inline context)
- Repo code search for Bento, S04, touched surfaces, and proof surfaces (source: local codebase search)
- `DESIGN_DIRECTION.md` (source: local codebase)
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` (source: local codebase)
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` (source: local codebase)
- `AllMyCircles/App/RootView.swift` (source: local codebase)
- `AllMyCircles/App/AllMyCirclesApp.swift` (source: local codebase)
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` (source: local codebase)
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` (source: local codebase)
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` (source: local codebase)
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` (source: local codebase)
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` (source: local codebase)
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` (source: local codebase)
- `web-companion/app/globals.css` (source: local codebase)
- `web-companion/components/bento-shell.tsx` (source: local codebase)
- `web-companion/components/bento-primitives.tsx` (source: local codebase)
- `web-companion/app/(app)/people/page.tsx` (source: local codebase)
- `web-companion/app/(app)/people/[id]/page.tsx` (source: local codebase)
- `web-companion/app/(app)/circles/page.tsx` (source: local codebase)
- `web-companion/lib/data/people.ts` (source: local codebase)
- `web-companion/lib/data/live-people.ts` (source: local codebase)
- SwiftUI documentation snippets on accessibility/material semantics (source: Context7 `/websites/developer_apple_swiftui`, query: `semantic colors materials backgrounds cards overlays accessibility typography layout best practices`)
- Next.js App Router documentation snippets on root layout/global CSS and dynamic authenticated server reads with `cache: 'no-store'` (source: Context7 `/vercel/next.js`, query: `App Router server components dynamic authenticated data no-store global css layout patterns`)
- Skill discovery via installed skills list and `npx skills find` for SwiftUI, Next.js App Router, and design systems (source: skills CLI)
