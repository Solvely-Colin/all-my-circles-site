# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The slice is not just “make it prettier.” It must prove that the real M002 product now feels coherent and premium across the actual touched mobile and web flows, while also assembling truthful end-to-end proof from S01–S03 without accidentally hiding the remaining verification caveats. The codebase already contains a meaningful Bento foundation on both iOS and web, so the highest-leverage path is to extend and normalize those existing patterns rather than inventing a second design system or doing screen-by-screen bespoke restyling.

On iOS, the strongest existing Bento surfaces are `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, and `SyncStatusView`, all built atop `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface`. On web, the circles route is already the best expression of the M002 Bento direction via `BentoShell`, `bento-primitives`, and `globals.css`, while the `people` and `person detail` routes still appear to be split between older JS render helpers and newer TSX Bento route files. S04 should therefore focus on: 1) tightening shared tokens/components, 2) bringing all touched mobile/web routes onto the same Bento shell and hierarchy, and 3) producing milestone proof that is explicit about which verification surfaces truly execute and which remain caveated.

## Recommendation

Take an **assembly-first, token-led refresh** approach:

1. **Do not redesign from scratch.** Reuse the existing Bento palette, spacing, and card primitives on both platforms.
2. **Finish the cross-surface alignment on real touched flows**: capture launcher, draft review, saved person detail, sync status, people/circles overview, and corresponding web companion routes.
3. **Prefer shared structural upgrades over decorative polish**: hero hierarchy, section rhythm, pill density, empty states, form surfaces, and attention-state presentation.
4. **Treat proof as part of the product work**: S04 should close with one assembled milestone verification surface that combines S01 continuity proof with visual/UI assertions on the refreshed routes.
5. **Be truthful about R020 support**: S04 can strengthen proof and replace weak evidence with better executed coverage, but should not claim the Xcode selector/discovery quirk is solved unless it is actually solved.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS visual tokens for warm Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already matches `DESIGN_DIRECTION.md` palette and is used by multiple shipped M002 surfaces. |
| iOS cards/sections/field containers | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Prevents per-screen styling drift and keeps hierarchy/accessibility hooks stable. |
| Web app shell and premium hero layout | `web-companion/components/bento-shell.tsx` | Already provides the top-level Bento frame, hero, aside slot, and app chrome. |
| Web pills/status/metric/list primitives | `web-companion/components/bento-primitives.tsx` | Reusable primitives already encode tone semantics needed for sync, circles, and people surfaces. |
| Web design tokens and layout rules | `web-companion/app/globals.css` | Already implements the warm paper / evergreen / warm accent system from the design direction. |
| Real continuity proof | `scripts/verify-s01-live-continuity.sh` | Still the most trustworthy executed integration proof surface in the milestone. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual intent: warm editorial light theme, graphite/emerald dark theme, restrained accents, one premium hero per screen, and tokenized spacing/typography.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — direct iOS token mapping for the design palette. This is the foundation S04 should extend rather than replace.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — established iOS composition pattern for hero cards, sections, confidence pills, and field surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — best current example of Bento launcher hierarchy on mobile. Good reference for hero tone, spaced entry cards, and calmer CTA framing.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most critical M002 trust surface. Already separates import trust vs match trust vs finalize status and should remain the truth-preserving backbone during any visual refinement.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento sections for recovery, recall, recent people, and results. Important because S01’s unresolved relaunch regression anchors here via `recoveredDraftRow`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects the S03 truth surfaces (merge outcome, multi-source continuity, encounter timeline). S04 should style around these projections, not bypass them.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — current premium sync surface. Important supporting proof surface for R019/R020 because it exposes hosted failure visibility and retry state.
- `web-companion/components/bento-shell.tsx` — canonical web app shell with halo background, top bar, hero shell, and aside panel slot.
- `web-companion/components/bento-primitives.tsx` — current web primitive set for sections, status cards, metric cards, pills, panels, lists, and timelines.
- `web-companion/app/globals.css` — tokenized CSS system already aligned to the design direction and suitable for extending to remaining touched routes.
- `web-companion/app/(app)/circles/page.tsx` — strongest current web example of assembled Bento route composition. Use as the benchmark for refreshing other web companion pages.
- `web-companion/app/(app)/people/page.js` — current people route render helper still appears lightweight and data-centric, which suggests the visible page may not yet be fully on the newer Bento/TSX route pattern.
- `web-companion/app/(app)/people/[id]/page.js` — person detail render helper has the same split-risk as the people overview route.

## Requirements This Slice Must Target

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove the updated mobile and relevant web surfaces visibly follow the Bento direction.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 should reuse the live continuity seam in final assembled proof and keep sync/account states visually inspectable on refreshed surfaces.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 should improve milestone-close truthfulness by leaning on actually executed verification surfaces and by verifying the refreshed UI without relying on false-green selector commands.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and visually strengthen S03’s trust cues rather than flattening them into cosmetic cards.

## Constraints

- **Local-first behavior cannot regress.** S04 can refresh shells and touched flows, but must not make backend availability feel like a prerequisite to core capture.
- **Truth surfaces are already defined and should remain authoritative.** Draft review must continue to project persisted draft/match state; person detail must continue to project saved merge/source continuity.
- **The web route/session seam must remain intact.** Current pages rely on `protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getCircles`, and `getSyncPanel`; S04 should restyle around these boundaries rather than bypassing them.
- **One premium hero per screen remains the design rule.** `DESIGN_DIRECTION.md` explicitly warns against many competing highlights, loud gradients, and excessive pills.
- **Accessibility/test identifiers are part of the proof contract.** Several mobile UI tests depend on identifiers like `recoveredDraftRow`, `peopleRecallQueryField`, `draftFinalizeButton`, and sync/status anchors. Visual refactors must preserve these hooks.
- **R020 is still partially unresolved at the milestone level.** S04 cannot quietly pretend the Xcode `-only-testing` discovery quirk is gone.

## Common Pitfalls

- **Cosmetic churn without shared extraction** — Avoid restyling screens individually. Extend `BentoTheme`, `BentoCard`, and web Bento primitives instead.
- **Collapsing separate trust surfaces** — `DraftReviewView` intentionally separates import trust, match trust, diagnostics, and finalize readiness. Do not merge these into a single “smart summary” card.
- **Breaking proof hooks while polishing** — Existing identifiers and semantic sections are part of the executable truth surface. Preserve them while changing visuals.
- **Over-highlighting every section** — The design direction explicitly prefers one hero surface and restrained accent use. Too many tinted cards will cheapen the Bento effect.
- **Letting web diverge from mobile** — The warm Bento shell should feel like the same product across surfaces, not parallel design languages.
- **Claiming R020 closure from selector-green outputs** — S01/S03 explicitly document false-green `Executed 0 tests` behavior. Use broader executed UI flows or browser assertions for milestone proof.

## Open Risks

- The web companion may still have a mixed route implementation state, with `circles/page.tsx` already on the Bento system while `people/page.js` and `[id]/page.js` remain on older render-helper patterns. S04 may need route consolidation before the refresh feels coherent.
- The unresolved People recovery / draft relaunch UI regression from S01 still touches one of the most visible Bento-updated surfaces (`PeopleHomeView`). If S04 changes recovery presentation, it could either help by making the anchor clearer or worsen the existing proof gap.
- The current iOS Bento system is structurally solid but still quite utilitarian on import-entry forms (`QuickAddView`, `EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`, `ScanImportView`), which still use plain `Form` layouts rather than the richer card/hero treatment used on home/detail screens.
- Web premium feel may remain uneven unless the people overview and person detail routes gain the same shell/metrics/status composition already present on circles.

## What the Existing Design System Already Covers

### iOS
- Palette matches the design document closely.
- Shared spacing/radius/tone system exists.
- Cards, sections, pills, confidence badges, and field surfaces already exist.
- Key M002 flows already use Bento on launcher/review/detail/sync/home views.

### Web
- Global CSS token system already mirrors the design document.
- App frame, hero shell, pills, panels, metric cards, and timeline primitives exist.
- Circles route demonstrates how to compose a premium Bento route without changing data seams.

## Gaps S04 Likely Needs to Close

1. **Unify touched import entry screens on iOS**
   - `QuickAddView.swift`
   - `EmailSignatureImportView.swift`
   - `LinkedInImportView.swift`
   - `PhoneContactImportView.swift`
   - `ScanImportView.swift`
   
   These currently use plain `Form` shells and read visually older than the rest of the M002 surfaces.

2. **Ensure web people overview and person detail use the same Bento shell language as circles**
   - The codebase suggests the circles route is already upgraded, while `people/page.js` and `[id]/page.js` still expose old render helper boundaries.
   - If TSX route files already exist elsewhere, S04 should align to them; if not, they are likely the highest-value web refresh target.

3. **Refine shared primitives instead of adding ad hoc styles**
   - Likely additions: denser status rows, reusable hero stat groups, richer empty-state shells, and timeline/detail row primitives.

4. **Assemble truthful milestone proof**
   - Likely combine `scripts/verify-s01-live-continuity.sh` with targeted mobile/web UI verification for refreshed routes and explicit browser assertions on local web surfaces.

## Implementation Guidance

### iOS guidance
- Keep using `ScrollView` + `BentoCard` / `BentoSection` for premium surfaces.
- For entry forms, prefer Bento field containers and card sections over raw `Form` if consistency matters more than default grouped-form behavior.
- Use semantic hierarchy and restrained color rather than more badges or brighter fills.
- Preserve accessibility identifiers during any view extraction.
- The best reuse candidates are `BentoCard`, `BentoSection`, `BentoFieldSurface`, and the status-pill/capsule patterns already duplicated across views.

### Web guidance
- Continue using async server route composition with parallel fetches (`Promise.all`) as seen in existing route helpers.
- Keep data fetching colocated in server components / route render functions; do not move page data to client-only fetches for visual work.
- Reuse `BentoShell` and `bento-primitives` for people/detail routes rather than inventing route-local markup systems.
- Keep global CSS token-led and avoid adding route-specific visual one-offs when a shared primitive is possible.

## Verification / Proof Guidance for S04

Use proof surfaces that actually execute:

- **Primary integration proof:** `bash scripts/verify-s01-live-continuity.sh`
- **Mobile touched-flow regression proof:** existing targeted tests where they are known to truly execute, plus any new UI assertions for refreshed surfaces
- **Web proof:** existing node-based tests for people/continuity routes and browser assertions against the local companion if the app is run locally
- **Milestone-close truthfulness:** explicitly distinguish:
  - commands that executed real tests
  - selectors still affected by the `Executed 0 tests` quirk
  - remaining unresolved relaunch regression, if still present

A strong S04 proof package would include:
- continuity script output
- mobile visual/touched-route verification on capture review, people detail, and sync status
- web visual verification on people overview, person detail, and circles routes
- explicit assertions that sync attention, merge continuity, and imported-source truth remain visible after the Bento refresh

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed / available |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discovered, not installed (`npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`) |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | discovered, not installed (`npx skills add twostraws/swiftui-agent-skill@swiftui-pro`) |
| Next.js App Router | `vercel-react-best-practices` | installed / available |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discovered, not installed (`npx skills add wshobson/agents@nextjs-app-router-patterns`) |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | discovered, not installed (`npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`) |
| Frontend visual design | `frontend-design` | installed / available |
| Tailwind CSS | `tailwind-design-system` | installed / available, but likely not core here because the web companion currently uses global CSS and React components rather than Tailwind |
| Tailwind CSS | `josiahsiegel/claude-plugin-marketplace@tailwindcss-advanced-layouts` | discovered, not installed; likely lower relevance for this slice |

## Sources

- Bento visual direction, palette, component rules, and iOS guidance (source: local `DESIGN_DIRECTION.md`)
- iOS Bento tokens and shared primitives (`AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing mobile touched M002 surfaces (`CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`, `CirclesHomeView.swift`)
- Existing import-entry screens that still use plain `Form` layouts (`QuickAddView.swift`, `EmailSignatureImportView.swift`, `LinkedInImportView.swift`, `PhoneContactImportView.swift`, `ScanImportView.swift`)
- Web Bento shell, primitives, and tokens (`web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/layout.tsx`)
- Current Bento-upgraded web route benchmark (`web-companion/app/(app)/circles/page.tsx`)
- Current people/person route data seams (`web-companion/app/(app)/people/page.js`, `web-companion/app/(app)/people/[id]/page.js`)
- SwiftUI docs on materials, text fields, and navigation stack patterns via Apple SwiftUI docs (`/websites/developer_apple_swiftui`)
- Next.js App Router docs on colocated server-component data fetching and parallel `Promise.all` patterns via Vercel Next.js docs (`/vercel/next.js`)
