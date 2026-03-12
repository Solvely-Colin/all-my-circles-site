# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024** and supports milestone proof for **R019**, **R020**, and **R021**. The codebase is already partially shifted into the Bento direction on both iOS and web: mobile has a shared `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface`; web already has `BentoShell`, `bento-primitives`, and a shared tokenized CSS layer in `web-companion/app/globals.css`. That means S04 should **not** invent a new design system. The research recommendation is to treat S04 as a **tightening and proof-assembly slice**: extend the existing Bento primitives across the remaining touched M002 flows, close visual inconsistency gaps, and produce milestone-close evidence using the surfaces S01–S03 already made inspectable.

The highest-value mobile surfaces for S04 are the assembled M002 flow screens: `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, `PeopleHomeView`, and `SyncStatusView`. These already use Bento tokens, but the current implementation is mostly a functional application of cards/sections rather than a finished premium system. On web, the relevant companion surfaces are already explicitly Bento-framed: `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, and `app/(app)/circles/page.tsx`. S04 should preserve existing data seams (`getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, `getCircles`) and focus on hierarchy, polish, consistency, and assembled proof rather than widening product scope.

The biggest risk is not missing raw functionality; it is **claiming a milestone-close premium refresh and proof without a coherent verification contract**. S01 and S03 explicitly warn that targeted `xcodebuild -only-testing` commands can report false-green `Executed 0 tests`, and S01 still carries the unresolved relaunch regression around unfinished scanned-draft recovery. Therefore S04 research recommends that milestone-close proof be anchored on: (1) `scripts/verify-s01-live-continuity.sh` for real executed hosted continuity coverage, (2) truthfully executed mobile/UI suites already proven in S02/S03, and (3) artifact-based design verification tied to the actual touched surfaces and shared Bento tokens/components.

## Recommendation

Take a **reuse-and-tighten** approach:

1. **Treat the existing Bento primitives as the design-system baseline** on both platforms.
   - iOS: extend `BentoTheme` / `BentoCard` / `BentoSection` / `BentoFieldSurface`; avoid ad hoc one-off view styling.
   - Web: extend `globals.css`, `BentoShell`, and `bento-primitives`; avoid route-local CSS divergence.
2. **Concentrate S04 implementation on the assembled milestone path**, not the whole app.
   - Mobile proof path: Capture launcher → imported/scan draft review → saved person detail → sync status / continuity state.
   - Web proof path: people overview → person detail → circles/read-model continuity.
3. **Use S03’s persisted truth surfaces instead of re-deriving UI state**.
   - Draft review should continue projecting `ContactDraft.matchCandidates`, `matchDecision`, `matchReviewState`, `matchAttentionState`.
   - Saved detail should continue projecting `PersonDetailSnapshot.sourceCaptureSummaries` and `mergeOutcomeSummary`.
4. **Do not hand-roll new verification surfaces** just to make the milestone look green.
   - Use `scripts/verify-s01-live-continuity.sh` as the primary integration proof.
   - Explicitly document any remaining selector/discovery caveat instead of hiding it.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already matches `DESIGN_DIRECTION.md` palette and card hierarchy; expanding it keeps surfaces coherent. |
| Mobile review trust presentation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust vs match trust with stable identifiers and persisted diagnostics. |
| Saved merged-history detail surface | `AllMyCircles/Features/People/Views/PersonDetailView.swift` | Already renders source continuity and merge outcomes from authoritative view-model projections. |
| Web Bento frame and primitives | `web-companion/components/bento-shell.tsx` + `web-companion/components/bento-primitives.tsx` + `web-companion/app/globals.css` | Provides a shared shell/token layer across people/circles/detail routes without inventing per-page styling patterns. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | S01 identifies this as the most trustworthy executed cross-surface proof. |

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove the touched mobile and web surfaces feel materially more premium, calm, and intentional.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 does not own live-adapter wiring, but the assembled milestone proof must show the refreshed UI still rides the real hosted continuity seam rather than seed-only stand-ins.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must be careful not to over-claim reliability. Existing selector/discovery caveats still matter.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and better present S03’s richer review and trust surfaces instead of flattening them for aesthetics.

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm editorial light theme, graphite dark theme, deep evergreen primary accent, warm support accent, restrained pills, one premium hero per screen.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS tokens already aligned to the documented palette for light/dark, spacing, radii, semantic confidence, and semantic status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS card/section/badge/field-surface primitives; this should be extended, not bypassed.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — current capture launcher already uses Bento structure and shows where premium polish can improve launcher hierarchy, density, and hero composition.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — central M002 assembly surface; already encodes section order, trust separation, finalize tone logic, and stable accessibility identifiers.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory projection surface for merged identity, encounter continuity, and source captures.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — likely milestone-close mobile recall/recovery assembly surface because it includes unfinished draft recovery, recall, and saved-detail presentation.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and directly relevant to R019/R020/R010 evidence.
- `web-companion/app/globals.css` — shared web token layer; already encodes palette, halos, shell, cards, pills, layout grids, and typography. Keep additions centralized here.
- `web-companion/components/bento-shell.tsx` — shared hero/app frame; preserves consistent page framing for people/circles/detail routes.
- `web-companion/components/bento-primitives.tsx` — reusable card/list/pill/panel/timeline components. Extend if necessary before inventing route-specific markup patterns.
- `web-companion/app/(app)/people/page.tsx` — people overview route on existing read-model seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route already showing merged history and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — circles companion surface already aligned to the Bento shell.
- `screens/bento-scan-review-screen.svg` — visual reference emphasizing calm scan-review hierarchy, strong save CTA, and restrained badges.
- `screens/bento-contact-memory-screen.svg` — visual reference for contact detail composition and encounter timeline prominence.
- `screens/bento-web-dashboard-screen.svg` — visual reference for desktop Bento shell and data-dense but calm layout.

## Constraints

- **Local-first remains non-negotiable.** S04 must not visually imply that backend availability is required for first-use capture or draft review.
- **Reuse the existing real continuity seam.** For R019 support, web/mobile proof must still route through S01’s environment-selected live adapters where appropriate; do not introduce new continuity bypasses for styling work.
- **Do not collapse trust surfaces.** S03 deliberately separated import trust and match trust in `DraftReviewView`; visual cleanup must preserve that distinction.
- **Use persisted/view-model truth, not UI heuristics.** `RelationshipMemoryStore` and `PeopleOrganizationViewModel` remain the authoritative boundaries for matching and saved detail.
- **Be explicit about proof caveats.** S01 and S03 both note that some targeted `xcodebuild -only-testing` invocations can report `Executed 0 tests`; S04 must not treat these as strong proof.
- **The unresolved relaunch regression is still real.** S01 documents the unfinished scanned-draft recovery anchor as unstable after relaunch.
- **Web routes are App Router server components.** `people/page.tsx`, `people/[id]/page.tsx`, and `circles/page.tsx` already fetch via async server components and should stay on their current seam.

## Relevant Technologies and Services

- **SwiftUI** — core mobile surface technology for S04’s Bento refresh.
- **Next.js App Router / React** — core web companion runtime for touched companion surfaces.
- **Hosted backend continuity seam** — S04 depends on S01’s live adapter selection and `scripts/verify-s01-live-continuity.sh` for truthful milestone proof.
- **xcodebuild / iOS UI tests** — still part of proof, but with known selector-discovery caveats.

## Skill Discovery

Installed skills already directly relevant:

- **`frontend-design`** — available and directly relevant for premium UI refinement across mobile/web.
- **`vercel-react-best-practices`** — available and directly relevant for the Next.js companion surfaces.
- **`swiftui`** — available and directly relevant for SwiftUI implementation and review.
- **`design-motion-principles`** — available and potentially useful if S04 adds or audits motion/interaction polish.

Promising external skills found (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | found via `npx skills find`; not installed |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | found via `npx skills find`; not installed |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | found via `npx skills find`; not installed |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | found via `npx skills find`; not installed |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | found via `npx skills find`; not installed |

Install commands if the user wants them later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Implementation Constraints and Slice Implications

### 1. The Bento system already exists, but it is still relatively shallow
The current iOS Bento layer covers palette, spacing, radius, semantic tones, cards, sections, badges, and field surfaces. The web layer covers shell, cards, pills, grid layout, typography, and panel styling. This means S04 should likely add **small reusable primitives or variants**, not restart the system. Likely gaps:
- stronger hero/summary composition variants
- more deliberate CTA hierarchy
- denser desktop layouts for companion overview/detail pages
- consistent surface states for warning/attention vs neutral detail blocks
- possibly shared list-row primitives on iOS to match the web shell’s polish

### 2. The most important mobile surface is `DraftReviewView`
S04 should likely treat `DraftReviewView` as the visual centerpiece because it is where S02 and S03’s user-visible value assembles:
- imported-source provenance
- confidence and diagnostics
- match candidates and ambiguity handling
- finalize readiness

Any Bento refresh that mostly styles `CaptureHomeView` and ignores `DraftReviewView` would under-deliver R024.

### 3. Saved-memory proof should anchor on `PersonDetailView`
S03 moved merged-history truth out of hidden store internals and into `PersonDetailSnapshot` + `PersonDetailView`. That is the right milestone-close surface to prove that imported sources, merged encounters, and source continuity are both present and premium-feeling.

### 4. Web companion pages are already structurally aligned
The web routes are already more coherent than the mobile side from a shell perspective. S04 web work should therefore emphasize:
- token consistency and reduced visual drift across cards/panels/list rows
- making the desktop information hierarchy feel less demo-like and more product-grade
- preserving server-component data access patterns and avoiding client-side fetch drift

### 5. Verification should distinguish “design proof” from “runtime proof”
S04 needs both:
- **runtime proof**: continuity + core flows still work on the real seam
- **design proof**: touched screens actually use a coherent Bento system

Design proof is best served by artifact checks against touched files and shared token usage, not by pretending visual quality is fully testable via unit tests.

## Common Pitfalls

- **Restyling the app screen-by-screen without strengthening shared primitives** — this creates visual drift and makes later milestones harder. Extend `BentoTheme`, `BentoCard`, and web primitives first.
- **Flattening trust distinctions for a cleaner look** — `DraftReviewView` must keep import trust separate from match trust; S03 made this a product-trust requirement, not just a UI preference.
- **Adding more colored pills because Bento exists** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and over-signaled surfaces.
- **Using visual polish to mask proof gaps** — S04 still needs truthful milestone proof; do not overstate UI-test stability while the selector/discovery quirk remains.
- **Building new web data hooks or API routes for page polish** — existing companion routes already sit on the intended seam; scope creep here would weaken the slice.
- **Losing accessibility/test hooks during visual cleanup** — many of the touched SwiftUI views already expose stable `accessibilityIdentifier`s used by proof surfaces.

## Open Risks

- **R020 milestone-close risk**: the Xcode selector/discovery quirk remains unresolved, and S01 still carries the relaunch recovery regression. S04 may need to frame milestone proof as “truthfully stronger assembled proof” rather than “every targeted selector is now trustworthy,” unless that issue is actually fixed.
- **R024 quality risk**: because Bento primitives already exist, S04 could accidentally become cosmetic token shuffling instead of a materially more premium assembled flow.
- **Cross-surface drift risk**: iOS and web both use Bento naming, but they are implemented independently. Without care, they may feel similar in palette but inconsistent in hierarchy and density.
- **Verification ambiguity risk**: design-refresh evidence can become vague if not tied to concrete touched surfaces and reusable components.

## Suggested Proof Plan for S04

1. **Design-system proof**
   - Show that touched mobile surfaces (`CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, `PeopleHomeView`, `SyncStatusView`) rely on shared Bento primitives/tokens.
   - Show that touched web routes (`people`, `people/[id]`, `circles`) rely on `BentoShell`, `bento-primitives`, and shared CSS tokens in `globals.css`.

2. **Runtime/integration proof**
   - Run `bash scripts/verify-s01-live-continuity.sh`.
   - Re-run the most truthful executed mobile/import/review/detail UI and unit suites from S02/S03 instead of relying only on selector-targeted commands that may execute 0 tests.

3. **Assembled milestone scenario proof**
   - Mobile: start capture/import → review trust surfaces → finalize → inspect saved detail → inspect sync status.
   - Web: inspect people overview → inspect person detail merged/source continuity → inspect circles/read-model continuity.

4. **Truthfulness note**
   - If targeted Xcode selectors still have the known discovery issue, record that explicitly in S04 proof rather than burying it.

## Sources

- Bento palette, tone, and component rules from `DESIGN_DIRECTION.md`.
- Existing iOS design-system implementation from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift`.
- Mobile assembled flow surfaces from `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, and `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`.
- Web shared shell/token surfaces from `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx`.
- Web touched M002 routes from `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx`.
- Visual references from `screens/bento-scan-review-screen.svg`, `screens/bento-contact-memory-screen.svg`, and `screens/bento-web-dashboard-screen.svg`.
- Slice dependency intelligence from the preloaded S01/S02/S03 summaries, especially S01’s verification caveats and S03’s authoritative persisted truth surfaces.
