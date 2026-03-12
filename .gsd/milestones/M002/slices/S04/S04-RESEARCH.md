# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The slice is not greenfield styling work. The repo already contains a substantial Bento foundation on both iOS and web: shared token layers exist (`AllMyCircles/Features/Shared/Bento/*`, `web-companion/components/bento-*`, `web-companion/app/globals.css`), and the major touched M002 surfaces are already partially or fully expressed through those primitives. The real S04 risk is therefore not “how do we invent Bento,” but “how do we assemble premium, coherent cross-surface proof without breaking the live continuity and trust seams established in S01–S03?”

The strongest implementation path is to treat S04 as **assembly + consistency + truthful proof**. On mobile, the capture launcher, draft review, people, circles, person detail, and sync surfaces already consume `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface`. On web, the people, person detail, and circles pages already use `BentoShell` and `bento-primitives`. That means S04 should focus on: (1) closing visual consistency gaps between these surfaces, (2) identifying any remaining touched screens still outside the Bento system or still visually bootstrap-ish, and (3) producing milestone-close proof that the refreshed surfaces still ride the real live/read-model seams rather than bypassing them.

## Recommendation

Take an **incremental refresh and proof-hardening approach**, not a redesign. Reuse the existing Bento tokens/components as the only styling authority for S04. Extend them only when a gap appears across multiple touched surfaces; do not add one-off visual treatments per screen.

Priority order:
1. Audit the mobile surfaces touched by M002 for remaining non-Bento chrome, especially around app root shell composition and any nested legacy cards/buttons.
2. Audit the web companion for page-to-page consistency issues between `/people`, `/people/[id]`, and `/circles`, preserving `protectAppRoute`, `get*` data seams, and live continuity runtime selection.
3. Build final milestone proof around the already-truthful executed seams: `scripts/verify-s01-live-continuity.sh`, the persisted draft/detail trust surfaces from S03, and explicit UI-level evidence on the Bento-refreshed screens.
4. Be explicit that R020 is still constrained by the existing targeted `xcodebuild -only-testing` selector quirk and the unfinished scanned-draft relaunch gap from S01; do not claim those are solved unless S04 truly fixes them.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS design tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already encodes the approved palette, spacing, radius, and tone system aligned with `DESIGN_DIRECTION.md`. |
| iOS card/section primitives | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Gives consistent hero vs standard card treatment, borders, and field surfaces without ad hoc SwiftUI styling. |
| Web shell/layout styling | `web-companion/components/bento-shell.tsx` + `web-companion/app/globals.css` | Already establishes the topbar, hero shell, tokenized palette, shadows, and page grid. |
| Web reusable UI blocks | `web-companion/components/bento-primitives.tsx` | Keeps pills, panels, metrics, timelines, and status cards consistent across companion routes. |
| Live companion routing | `web-companion/lib/data/people.ts` + `web-companion/lib/data/live-people.ts` | Preserves S01’s environment-selected seed/live seam and structured continuity errors. |
| Saved-detail truth surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView.swift` | S03 already made this the inspectable source of merge/source continuity; styling should project this, not re-derive state. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm editorial light theme, graphite dark theme, restrained evergreen accent, limited warm support color, premium calm hierarchy, no loud AI gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS token layer matching the design doc palette almost exactly; any new tone/token should be justified against this file first.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — common iOS card, section, confidence badge, and field surface primitives already used across capture/people/circles/sync.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-ified launcher with hero, primary launcher, and compact entry tiles for all M002 import/capture entrypoints.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the densest touched M002 screen; already separates identity, encounter context, import trust, match trust, diagnostics, and finalize surfaces using Bento sections/cards.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — important because it contains the unresolved recovery entrypoint (`recoveredDraftRow`) and is part of the S01/S04 proof story.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — projects S03 merge/source continuity into Bento sections; this is the key saved-memory proof surface.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — uses Bento hero + list pattern; useful baseline for consistent neutral list treatment.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and directly tied to persisted sync diagnostics; should remain a truthful failure-visibility surface, not become cosmetic.
- `AllMyCircles/App/RootView.swift` — currently still contains plain root-level bootstrap/debug text inside the Capture tab wrapper. This is a likely S04 polish gap because it can visually undercut the premium Bento direction despite downstream screens being refreshed.
- `web-companion/app/globals.css` — tokenized CSS variables for palette, radii, shadows, topbar, hero, pills, panels, and lists. This is the web equivalent of `BentoTheme.swift`.
- `web-companion/components/bento-shell.tsx` — top-level app frame and page hero shell. The shared topbar and halo treatment mean new page-level design work should stay within this frame.
- `web-companion/components/bento-primitives.tsx` — reusable headers, status cards, metric cards, pills, panels, and timelines for all companion routes.
- `web-companion/app/(app)/people/page.tsx` — companion overview page already explicitly states it stays on the existing sync/read-model seam while using the Bento hierarchy.
- `web-companion/app/(app)/people/[id]/page.tsx` — detail route proving merged profile, encounter continuity, and source continuity through `getPersonDetail`; strong candidate for milestone-close screenshots/assertions.
- `web-companion/app/(app)/circles/page.tsx` — circles route already aligned with the Bento shell and sync panel; should be kept visually parallel with the people routes.
- `web-companion/lib/auth/session.ts` — protects the app route and turns session-like input into the `WebSession` contract. S04 must not bypass this for convenience screenshots or static rendering shortcuts.
- `web-companion/lib/data/people.ts` — selects seed vs live continuity runtime through `live-continuity` and `AMC_WEB_CONTINUITY_RUNTIME=live`; critical to R019 support.
- `web-companion/lib/data/live-people.ts` — authoritative structured live continuity error surface (`sync.live.*` codes). Useful for milestone proof of failure visibility.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — authoritative source for sync badge text, last sync labels, failure codes/phases, retry counts, and summary strings; styling should only project these states.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove the touched M002 mobile and web surfaces visibly follow the Bento design direction and feel cohesive.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 proof must continue to rely on the real hosted/mobile/web continuity seam from S01, not seed-only visuals or disconnected mock pages.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 needs truthful milestone-close verification language and evidence. It should not assume the selector/discovery caveat disappeared.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and visually elevate the separate trust surfaces introduced in S03 rather than flattening them during polish.

## Constraints

- **Do not bypass the proven data seams.** Web routes must continue through `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `getCircles`, `searchPeople`, and `getPersonDetail` rather than embedding disconnected presentation data.
- **Do not restyle by re-deriving business state in the view.** S03 established persisted draft match state and `PersonDetailSnapshot` as the truth surfaces; S04 should project them, not invent parallel display models.
- **The product remains local-first.** Premium presentation cannot imply account-required capture or hide local-only states; `SyncStatusViewModel` and recovery UI still need to make offline/local-first state legible.
- **Failure visibility is a product requirement, not debug residue.** Warning/error panels, retry context, import diagnostics, and ambiguous match messaging must remain visible after refresh.
- **The iOS root shell still contains bootstrap/debug text.** `RootView.swift` currently wraps `CaptureHomeView` in an additional VStack with fixture/ui-test/reset labels. That may be acceptable for test instrumentation but is visually inconsistent with the premium direction unless hidden, scoped, or restyled.
- **The S01 relaunch regression is still real unless explicitly fixed.** `PeopleHomeView`’s recovery section is part of the proof surface, and S04 should treat it as fragile rather than assuming Bento polish alone solves it.
- **Web live continuity depends on env/runtime selection.** `AMC_WEB_CONTINUITY_RUNTIME=live` and `AMC_WEB_CONTINUITY_URL` are still required for the live path; any proof plan must distinguish live vs seeded runs truthfully.

## Common Pitfalls

- **Cosmetic restyling that bypasses real state** — Avoid adding fake hero metrics or hand-authored summaries that drift from `SyncStatusViewModel` or the web read-model outputs.
- **Flattening trust surfaces into one generic card** — S03 deliberately separated import trust and match trust in `DraftReviewView`; keep that separation or the product loses inspectability.
- **Leaving the root shell inconsistent** — Even if inner screens are premium, `RootView.swift` can make the app still feel prototype-like because it shows bootstrap labels above the capture home surface.
- **Overusing gradients or bright accents** — `DESIGN_DIRECTION.md` explicitly rejects loud AI styling. Existing Bento code already uses restrained gradients; new hero treatments should stay subtle.
- **Claiming R020 closure from selector-green commands** — The repo history says some `-only-testing` invocations still report `Executed 0 tests`. Milestone proof must cite actually executed surfaces, especially `scripts/verify-s01-live-continuity.sh`.
- **Breaking accessibility/test identifiers while polishing** — identifiers like `recoveredDraftRow`, `syncStatusBadge`, `draftReviewTitle`, `personDetailView`, and detail row IDs are part of the truthful proof surface.
- **Creating separate web page-specific primitives unnecessarily** — use `bento-primitives.tsx` unless a new pattern is shared across multiple routes.

## Open Risks

- The most likely mobile premium-feel gap is the top-level `RootView.swift` wrapper, which still visually reads like setup scaffolding instead of part of the Bento system.
- `DraftReviewView.swift` is already Bento-based but very dense; it may still need hierarchy refinement rather than more components. Over-styling could make trust sections feel noisier instead of calmer.
- The remaining S01 relaunch issue may block any claim that the assembled milestone is fully proof-hardened unless S04 either fixes it or truthfully narrows milestone-close language.
- Cross-surface consistency may still be weaker than it appears because iOS uses `SF Pro`/system semantics while web uses a display serif (`Iowan Old Style`) plus body sans. This is directionally aligned but could drift if not evaluated side by side.
- Web route polish could accidentally weaken live failure inspectability if failure codes/phases get hidden behind softer copy.

## Skill Discovery

Directly relevant technologies for S04 are **SwiftUI** and **Next.js/App Router**. Stripe is present in the broader roadmap/user context but not core to this slice’s implementation boundary; it is only noted because the crash briefing included prior pricing/billing scanning.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | installed project/user skill `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | installed project/user skill `vercel-react-best-practices` | installed |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Stripe (not core to S04) | `wshobson/agents@stripe-integration` | available — install with `npx skills add wshobson/agents@stripe-integration` |

## Recommended Execution Focus for S04

1. **Mobile shell consistency audit**
   - Inspect whether `RootView.swift`’s wrapper/debug labels should remain visible in production-like flows.
   - Keep test hooks if needed, but isolate or visually subordinate them so they do not define the premium experience.

2. **Capture and review hierarchy pass**
   - `CaptureHomeView.swift` is already structurally strong; likely improvements are small hierarchy/polish consistency changes rather than new architecture.
   - `DraftReviewView.swift` should preserve the five-part trust model now present: header, validation, identity, encounter, source trust, match trust, diagnostics, finalize.

3. **People / circles / sync cohesion pass on iOS**
   - Ensure `PeopleHomeView.swift`, `PersonDetailView.swift`, `CirclesHomeView.swift`, and `SyncStatusView.swift` share hero density, pill behavior, neutral surfaces, and field treatments.
   - Use `BentoCard`/`BentoSection` consistently rather than mixing raw rounded rectangles and custom backgrounds where avoidable.

4. **Web companion consistency pass**
   - Keep `/people`, `/people/[id]`, and `/circles` on `BentoShell` and shared primitives.
   - If any new visual treatment is needed, add it in `globals.css` or `bento-primitives.tsx` only when shared.

5. **Milestone-close proof assembly**
   - Primary executed proof should still include `bash scripts/verify-s01-live-continuity.sh`.
   - UI proof should explicitly reference the touched Bento surfaces and the persisted trust/failure/read-model seams they expose.
   - If selector-based UI commands still 0-run, document that truthfully instead of laundering the caveat.

## Sources

- Existing project design system and palette direction (source: `DESIGN_DIRECTION.md`)
- iOS Bento token/primitives and touched M002 screens (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, `AllMyCircles/App/RootView.swift`)
- Web Bento shell, primitives, and companion routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Live continuity and session/read-model seams to preserve during S04 (source: `web-companion/lib/auth/session.ts`, `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`)
- Skill discovery results from `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, and `npx skills find "Stripe"`
