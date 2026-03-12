# S04 — Research

**Date:** 2026-03-11

## Summary

S04 directly owns **R024** and supports milestone-close truth for **R019**, **R020**, and assembled presentation/proof of the already-validated **R021** surfaces. The slice depends much more on disciplined reuse than invention: the repo already contains a meaningful Bento foundation on both iOS and web, and the live continuity seam from S01 plus the imported-source and conservative-matching truth surfaces from S02/S03 are already the correct runtime boundaries. The research conclusion is that S04 should be executed as a **finish-and-prove** slice: complete the premium cross-surface composition using the shared Bento primitives, preserve all existing identifiers and data seams, and close the milestone with truthful evidence that explicitly separates what is green from what remains caveated.

The most important implementation constraint is that S04 must not drift into a broad redesign or a fake “all green” closeout. The product already has working mobile and web surfaces that expose the right truth: imported-source provenance, explicit match decisions, source continuity, merge outcomes, and sync failure visibility. The job is to bring those touched surfaces into one calm, premium Bento hierarchy without changing the authoritative data path or invalidating stable proof hooks. At the same time, S04 must not overclaim R020: the continuity script is the highest-trust integration proof surface, while targeted iOS selector-based proof remains fragile and must be described honestly if still unresolved.

## Recommendation

Take S04 as a **design-system completion + milestone-proof assembly** slice.

1. **Use the existing Bento foundation as the source of truth**
   - iOS: extend `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` only if a touched screen truly needs one more primitive.
   - Web: compose from `web-companion/components/bento-shell.tsx`, `bento-primitives.tsx`, and `app/globals.css` rather than page-local styling.

2. **Refresh only the touched M002 surfaces**
   - Mobile: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `CirclesHomeView`, `SyncStatusView`
   - Web: `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, `app/(app)/circles/page.tsx`, plus root shell/layout.

3. **Preserve truth surfaces exactly**
   - Keep import trust separate from match trust in `DraftReviewView`.
   - Keep saved source/merge/encounter continuity projected through `PersonDetailView` and related view-model snapshots.
   - Keep sync attention/failure state on the existing S01 seam.
   - Keep stable accessibility identifiers and semantic markers used by UI tests and contract tests.

4. **Close proof truthfully, not cosmetically**
   - Use `bash scripts/verify-s01-live-continuity.sh` as the primary assembled live-continuity proof.
   - Use actually executing mobile/web verification surfaces.
   - If any iOS targeted selectors still report `Executed 0 tests` or red-path failures remain, record that plainly under R020 instead of laundering it behind the visual refresh.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface premium styling | `BentoTheme.swift`, `BentoCard.swift`, `globals.css`, `bento-shell.tsx`, `bento-primitives.tsx` | These already encode the warm-paper/graphite/evergreen Bento system and reduce design drift. |
| Mobile review trust presentation | `DraftReviewView.swift` + existing review identifiers | This already separates import trust from match trust and preserves proof hooks from S02/S03. |
| Saved detail continuity display | `PersonDetailView.swift` + `PeopleOrganizationViewModel.PersonDetailSnapshot` | This is the authoritative S03 projection for source continuity and merge outcomes; do not re-derive in the view. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the most truthful assembled integration proof and reports failures by phase. |
| Web route composition | App Router pages + `render*Page` helpers | Keeps the existing auth/read-model seam intact while allowing presentation refresh. |
| Web companion shell | `BentoAppFrame` and `BentoShell` | Already centralizes the frame and hero composition so route refreshes stay consistent. |

## Existing Code and Patterns

### iOS design-system and touched flows

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative iOS token palette for canvas/elevated/subtle surfaces, text hierarchy, evergreen/support/warm accents, confidence tones, and status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface` primitives. Prefer extending here over creating screen-local wrappers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already organized around a Bento hero plus entry sections. Good pattern for “one hero moment + grouped actionable cards.”
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — central M002 truth surface. It already separates identity, encounter, import trust, match trust, diagnostics, and finalize concerns inside Bento sections. This is the most important screen not to destabilize.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — People surface already uses Bento hero/recovery/recall/results grouping and contains the `recoveredDraftRow` accessibility anchor that remains relevant to the unresolved relaunch proof caveat.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — strong reference implementation for premium Bento hierarchy while preserving saved detail truth (`personDetail*` identifiers, encounter/source/merge sections).
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — simpler but already aligned: hero + card-based circle summaries with persisted counts and smart-rule context.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync attention surface already maps onto Bento cards/field surfaces and should remain the canonical mobile failure-visibility UI.

### Web design-system and touched routes

- `web-companion/app/layout.tsx` — root shell entrypoint; currently wraps all content in `BentoAppFrame`.
- `web-companion/app/globals.css` — web token layer already mirrors the design language: warm paper canvas, restrained shadows, serif display/body font split, status colors, shell/card/list/panel primitives, and dark-mode values.
- `web-companion/components/bento-shell.tsx` — app frame, topbar, nav, hero shell, and route-level composition contract.
- `web-companion/components/bento-primitives.tsx` — reusable section headers, status cards, metric cards, list cards, pills, panels, and timeline components.
- `web-companion/app/(app)/people/page.tsx` — already composes overview metrics, sync panel, recent people, and search results from the shared Bento shell and the established `getRecentPeople` / `getSyncPanel` / `searchPeople` seam.
- `web-companion/app/(app)/people/[id]/page.tsx` — detail page already keeps `getPersonDetail` as the read-model source of truth while rendering identity, timeline, sources, and circles through the Bento shell.
- `web-companion/app/(app)/circles/page.tsx` — circles route already uses the Bento shell and keeps `getCircles` / `getSyncPanel` as the authoritative seam.

### Verification and milestone-close surfaces

- `scripts/verify-s01-live-continuity.sh` — most trustworthy live mobile/backend/web proof boundary.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — executes real mobile imported-source and ambiguous-match review flows using stable identifiers like `draftSourceProvenanceTitle`, `draftMatchKeepSeparateAction`, `draftFinalizeButton`.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — authoritative unit-level proof for ambiguous-match blocking, match decision persistence, and imported-source draft behavior.

## Constraints

- **R024 is scoped to touched M002 surfaces, not the whole app.** Do not broaden this into a full-repo restyle.
- **Local-first remains non-negotiable.** S04 cannot introduce UI assumptions that require live backend availability for first useful capture.
- **The S01 hosted continuity boundary is intentionally narrow.** S04 proof should stay on the actually-supported contact/source-capture seam rather than implying full hosted entity coverage.
- **Do not change the authoritative review/data boundaries.** `RelationshipMemoryStore`, `CaptureFlowViewModel`, and `PeopleOrganizationViewModel.PersonDetailSnapshot` remain the truth; views should project them, not reinterpret them.
- **Preserve stable test hooks.** Accessibility identifiers and semantic markers used by UI tests and contract tests must survive the refresh.
- **R020 is still fragile.** A selector returning `Executed 0 tests` is not evidence; S04 must use real-execution proof or explicitly retain the caveat.
- **Web route composition should remain App Router-first.** The Bento refresh must wrap the existing session/read-model seam, not bypass it with a separate local-only render path.

## Common Pitfalls

- **Restyling with one-off components** — Avoid screen-local wrappers when `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoShell`, and `Bento*Card` primitives already exist.
- **Flattening trust surfaces into generic hero copy** — `DraftReviewView` must keep import trust and match trust visibly separate.
- **Losing proof identifiers during cleanup** — Many tests assert specific identifiers like `recoveredDraftRow`, `draftMatchCandidateCard_0`, `draftFinalizeButton`, `personDetailSourceKind_0`, or web `data-testid` hooks. Preserve them.
- **Overclaiming milestone green status** — R019 can be kept proven and R024 can be delivered even if R020 still has honest caveats.
- **Re-deriving read-model state in web pages** — Stick with `renderPeoplePage`, `renderPersonDetailPage`, `renderCirclesPage`, and the underlying `get*` helpers.
- **Turning the Bento pass into visual card spam** — The better pattern in current code is one hero/status moment per screen plus quieter grouped sections beneath it.

## Open Risks

- The unresolved iOS proof caveat may still block a clean R020 close, even if the Bento refresh itself is complete.
- A visual pass could accidentally disturb the seeded ambiguous-match or relaunch recovery paths because those flows are already brittle.
- The existing Bento primitives may be enough for most screens but still insufficient for one or two layout cases; any additions should be centralized, not local.
- Web browser/UAT may not match route-module output if local serving paths diverge; any local verification mirror must still render through the same read-model helpers and shell semantics.
- Without careful restraint, the refresh can become decorative rather than “premium, calm, intentional.” The current token system is strong, but execution still matters.

## Skills Discovered

Installed skills already directly relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend/UI design | `frontend-design` | installed |
| Design motion review | `design-motion-principles` | installed |
| React / Next.js performance | `vercel-react-best-practices` | installed |
| Component system work | `building-components` | installed |

Promising non-installed skills found via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI deep patterns | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Design motion | `kylezantos/design-motion-principles@design-motion-principles` | available, but similar capability already installed |
| Playwright/web testing | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Design-system docs/components | `google-labs-code/stitch-skills@design-md` | available — install with `npx skills add google-labs-code/stitch-skills@design-md` |

## Directly Relevant Skill Guidance to Apply

- **`frontend-design`** — useful for keeping the Bento pass intentional and non-generic. The strongest applicable guidance is to commit to a clear aesthetic direction and reuse a strong typography/color/spatial system instead of falling back to safe generic dashboard styling.
- **`swiftui`** — relevant because the iOS work is declarative composition, not imperative mutation. S04 should continue describing the UI from view state and avoid introducing manual refresh or imperative layout workarounds.
- **`vercel-react-best-practices`** — relevant to the web companion because these are App Router pages and shared components. The highest-value reminders for S04 are: keep data fetching parallel where independent, avoid unnecessary client-side complexity, and preserve route/component composition that minimizes extra rendering or serialization churn.
- **`design-motion-principles`** — relevant only as a light audit lens. If motion polish is added, keep it restrained and productivity-tool-appropriate; do not add decorative transitions that would compromise calmness or accessibility.

## Implementation Notes for S04

1. **Best mobile quality bar**
   - `PersonDetailView.swift` is currently the strongest example of Bento hierarchy + preserved truth surfaces. Use it as the standard for the other touched mobile screens.

2. **Most dangerous mobile screen**
   - `DraftReviewView.swift` is both the most important UX surface and the most fragile proof surface. Styling work here must preserve:
     - import trust section
     - match trust section
     - diagnostics section
     - finalize CTA behavior and identifiers

3. **Most dangerous proof surface**
   - `PeopleHomeView.swift` contains `recoveredDraftRow`, which is implicated in the remaining relaunch proof gap from S01. Visual changes here should be especially conservative around recovery semantics.

4. **Web quality bar**
   - `web-companion/app/(app)/people/page.tsx` already shows the right composition pattern: one hero shell, a strong status aside, metrics, then grouped information cards. Extend this pattern consistently rather than redesigning each route independently.

5. **Recommended closeout evidence set**
   - Hosted continuity script
   - Executing mobile imported-source/match/detail tests
   - Executing web contract/integration/lint coverage
   - Optional browser assertions/screenshots for `/people`, `/people/person-jordan`, `/circles`
   - Written milestone-close note that explicitly distinguishes:
     - what remains proven for R019
     - what is materially delivered for R024
     - what S04 supports for R021
     - what still remains open under R020

## Sources

- M002 roadmap/context/decisions/requirements from preloaded milestone context.
- iOS Bento token and primitive system from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift`.
- Touched mobile surfaces from:
  - `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
  - `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
  - `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
  - `AllMyCircles/Features/People/Views/PersonDetailView.swift`
  - `AllMyCircles/Features/People/Views/CirclesHomeView.swift`
  - `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- Web Bento system and touched routes from:
  - `web-companion/app/layout.tsx`
  - `web-companion/app/globals.css`
  - `web-companion/components/bento-shell.tsx`
  - `web-companion/components/bento-primitives.tsx`
  - `web-companion/app/(app)/people/page.tsx`
  - `web-companion/app/(app)/people/[id]/page.tsx`
  - `web-companion/app/(app)/circles/page.tsx`
- Verification/proof surfaces from:
  - `scripts/verify-s01-live-continuity.sh`
  - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
- Skill template from `~/.gsd/agent/extensions/gsd/templates/research.md`.
- Installed skill guidance from:
  - `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`
  - `/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md` (discovered as installed)
  - `/Users/solvely/.agents/skills/vercel-react-best-practices/SKILL.md`
  - `/Users/solvely/.agents/skills/design-motion-principles/SKILL.md`
- Skill discovery queries run:
  - `npx skills find "swiftui"`
  - `npx skills find "next.js"`
  - `npx skills find "design motion"`
  - `npx skills find "playwright testing"`
  - `npx skills find "design system components"`
