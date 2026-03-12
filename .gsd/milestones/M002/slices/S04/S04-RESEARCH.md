# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close confidence for **R019**, **R020**, and **R021**. The codebase already contains most of the Bento refresh implementation, plus partial closeout artifacts, so the real research need is not “how to invent the design system” but **how to judge whether the slice is actually complete, truthful, and robust against the known proof caveats**. The highest-value execution path remains the one already implied by S01–S03: keep all runtime truth on the existing `RelationshipMemoryStore`, `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and web `people/live-people` seams, then layer Bento styling and shell composition around them without re-deriving state or introducing styling-only proof.

The main risk is not visual implementation difficulty. It is **false confidence**. S04 can appear “done” because the shared Bento tokens, refreshed SwiftUI surfaces, and refreshed web companion routes already exist, but milestone proof is only honest if the slice still preserves the real hosted continuity seam and the actually executing import/review/detail regression surfaces. Current slice artifacts already record that web proof is green while mobile proof remains partially red. That means S04 should be treated as a **truthful partial closeout** unless the ambiguous imported-draft unit failure, seeded ambiguous-review UI path failure, and broader R020 caveats are retired by real execution.

## Recommendation

Treat S04 as a **finish-and-verify slice**, not a greenfield design slice.

Recommended approach:
1. Preserve the shared Bento foundations already established in `AllMyCircles/Features/Shared/Bento/*` and `web-companion/components/*` / `app/globals.css`.
2. Preserve the authoritative runtime/data seams from S01–S03 exactly as they are: mobile draft/review/detail state comes from store/view-model projections; web routes continue through `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and the live/seed runtime seam in `web-companion/lib/data/people.ts`.
3. Judge completion against **executed proof**, not visual polish alone: `scripts/verify-s01-live-continuity.sh`, mobile import/review/detail tests, web continuity tests, and browser/UAT on the local companion.
4. Keep the unresolved R020 language explicit unless direct execution truly retires it. S04 must not claim the milestone proof caveat is gone merely because the touched surfaces now look premium.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already mirrors `DESIGN_DIRECTION.md`, is compiled into app/test targets, and is reused across touched SwiftUI screens. |
| Shared web Bento shell/primitives | `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx` | Already establishes the warm-paper / graphite / evergreen system for the companion without bypassing route/data seams. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal truthful integration surface across mobile/backend/web; S01–S03 explicitly call it authoritative. |
| Saved detail truth surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView.swift` and `web-companion/app/(app)/people/[id]/page.tsx` | S03 established this as the inspectable merge/source/encounter continuity boundary; views should not reconstruct it locally. |
| Review trust separation | `DraftReviewView.swift` source trust + match trust + diagnostics + finalize sections | S03 explicitly separated these trust surfaces; collapsing them for style reasons would weaken product trust and break proof hooks. |

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: **M002/S04**
  - Research focus: whether touched mobile/web surfaces now share one real design system, whether the system is reusable rather than ad hoc, and whether the refresh stays attached to real runtime surfaces.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Primary owner: M002/S01
  - S04 support responsibility: prove the Bento refresh did not regress the hosted mobile/backend/web continuity seam and preserve truthful closeout language.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Primary owner: M002/S01
  - S04 support responsibility: use only actually executing proof surfaces and explicitly retain the still-open relaunch / selector / ambiguous-review caveats if they remain red.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Primary owner: M002/S03
  - S04 support responsibility: ensure the refreshed review/detail UI keeps provenance, confidence, diagnostics, match attention, merge outcomes, and saved source continuity legible instead of flattening them into premium chrome.

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction. The strongest implementation constraints are: restrained neutrals, one deep evergreen accent, one warm support accent, semantic hierarchy over gradients, one hero moment per screen, and explicit avoidance of neon/AI-tooling aesthetics.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical SwiftUI token system. It already mirrors the design-direction palette (`canvas`, `elevated`, `subtle`, `border`, `ink*`, `evergreen`, `support`, `warm`, semantic success/warning/danger), plus spacing/radius/status confidence mappings.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical SwiftUI composition primitive. Reuse `BentoCard`, `BentoSection`, and `BentoFieldSurface`; do not reintroduce one-off rounded rectangles and local color fills in touched screens.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already refreshed into a hero + launcher-card composition. Important pattern: it uses Bento wrappers while preserving the existing `NavigationLink` entrypoints and accessibility identifiers.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most sensitive surface for S04. It already composes identity, encounter, source trust, match trust, diagnostics, and finalize sections via Bento primitives while preserving stable identifiers such as source/match/finalize hooks. This is the authoritative trust-surface composition to preserve.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento hero/recovery/recall/recent/result sections. Important pattern: refresh uses projected store/view-model state and does not invent page-local derived truth.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative mobile saved-detail surface for S03 outputs. It renders encounter history, circle membership, merge outcome, and source captures through projected `PersonDetailSnapshot` data and stable IDs.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — authoritative mobile sync attention surface; it preserves failure code/phase/summary/pending/retry UI on top of Bento cards.
- `web-companion/app/globals.css` — canonical web Bento token and shell system. It already mirrors the design palette, top bar, hero shell, card/list/panel/timeline patterns, and dark-mode variants.
- `web-companion/components/bento-shell.tsx` — authoritative root companion shell with warm halo background, topbar, and shared page framing.
- `web-companion/components/bento-primitives.tsx` — authoritative web hero/metric/status/list/pill/timeline primitives.
- `web-companion/app/(app)/people/page.tsx` — refreshed people overview that still reads from `getRecentPeople`, `getSyncPanel`, and `searchPeople`.
- `web-companion/app/(app)/people/[id]/page.tsx` — refreshed person detail that still reads from `getPersonDetail` and preserves timeline/source continuity.
- `web-companion/app/(app)/circles/page.tsx` — refreshed circles route that still reads from `getCircles` and `getSyncPanel`.
- `scripts/verify-s01-live-continuity.sh` — still the most authoritative assembled proof surface for R019 support.

## What The Current Codebase Implies For S04

### 1. The Bento system already exists and is the contract
This slice does **not** need a new design-system abstraction. The shared token/primitives layer is already present on both platforms. The practical S04 rule is: **downstream touched views should compose from these primitives and stay visually coherent**, not create a second-generation Bento variant.

### 2. The truth surfaces are already separated correctly
S03’s best handoff is visible in code:
- import/source trust lives in the `DraftReviewView` source section,
- match/merge trust lives in the `DraftReviewView` match section,
- saved merge/source/encounter continuity lives in `PersonDetailSnapshot` → `PersonDetailView`,
- sync attention state lives in `SyncStatusViewModel` → `SyncStatusView`,
- web continuity remains on the existing people/live-people seam.

Any S04 execution that blends these into one “premium summary card” would violate the slice’s real product trust requirements even if it looks cleaner.

### 3. Web refresh must preserve App Router + local server mirroring
The codebase and task summaries indicate two truthful web surfaces:
- App Router modules (`app/(app)/...`) as the main route composition contract.
- `web-companion/server.mjs` as the lightweight local verification surface that mirrors the Bento shell for browser/UAT.

That means future work should not bypass the route render helpers just to make the local server easier.

### 4. R020 remains the hardest slice-support risk
S04 artifacts already report that mobile proof is still partial. Current failure shape:
- `CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate` remains red with `finalizeBlocked([ambiguousMatchDecisionRequired])`.
- `AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave` remains red because `draftMatchKeepSeparateAction` does not appear in the seeded scenario.
- The earlier S01 relaunch recovery and selector-discovery caveat remains part of truthful milestone language.

So the biggest implementation constraint is not UI code. It is **keeping summary/proof artifacts honest**.

## Constraints

- **Do not bypass established runtime seams.** Mobile surfaces must keep reading from `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and store-backed projections. Web surfaces must keep reading from `web-companion/lib/data/people.ts` / `live-people.ts` and authenticated session guards.
- **Do not collapse trust surfaces.** Source/import trust, match trust, diagnostics, finalize readiness, merge outcomes, and sync attention state must remain separately inspectable.
- **Do not claim R020 is closed without direct execution.** Green commands that show `Executed 0 tests` are not sufficient proof.
- **Do not introduce screenshot-only or fake preview proof.** S04’s proof boundary is execution-based plus focused human/UAT.
- **Keep identifiers stable.** The existing UI and persistence/view-model tests depend on stable accessibility/test IDs in `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, and companion route output.
- **Preserve local-first/offline-first behavior.** S04 should not accidentally make the premium shell dependent on the hosted path being available.

## Common Pitfalls

- **Premium styling that hides real diagnostics** — Avoid hero cards that replace failure codes, merge outcomes, or provenance details with vague copy. Preserve the underlying structured surfaces and render them more clearly instead.
- **Ad hoc design drift between iOS and web** — Avoid local one-off colors, radii, or spacing scales once shared Bento primitives exist. Reuse the established token layers.
- **Overstating proof because web is green** — Web continuity and browser/UAT can be fully green while mobile proof remains partial. Keep requirement language split by requirement, not by overall mood.
- **Breaking tests by changing hooks during visual cleanup** — Accessibility identifiers in review/detail/sync surfaces are part of the contract. Styling cleanup must not rename or remove them casually.
- **Misreading the ambiguous-match failure** — The current failure suggests either a store-owned finalize contract mismatch or a seeded navigation path issue, not a Bento rendering issue. Fix the runtime/test path, not the theme layer.

## Open Risks

- **R020 closeout risk:** milestone proof still depends on unresolved mobile ambiguous-review failures plus the older relaunch/selector caveat.
- **Semantic drift risk:** future visual refinement could accidentally flatten source trust, match trust, or merge/source continuity into generic summary UI.
- **Server mirroring risk:** if `web-companion/server.mjs` drifts from App Router composition, browser/UAT could validate a shell that no longer matches the route modules.
- **Artifact honesty risk:** S04 already has summary/UAT artifacts present; if execution changes, those docs must be updated carefully to avoid stale milestone claims.

## Skill Discovery

Directly relevant core technologies for this slice are:
- **SwiftUI** for iOS touched surfaces
- **Next.js / App Router** for companion routes
- **Tailwind CSS** was checked because of possible web design-system relevance, but this codebase uses custom global CSS rather than Tailwind, so Tailwind skills are only tangential and not recommended for core S04 execution

Installed skills already relevant:
- `frontend-design` — installed; directly relevant for Bento-quality UI work
- `vercel-react-best-practices` — installed; relevant for Next.js route/component discipline and performance-sensitive composition

Promising non-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — promising, 8.1K installs |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — promising, 2.9K installs |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — promising, 7.9K installs |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — promising, 2.9K installs |
| Tailwind CSS | `josiahsiegel/claude-plugin-marketplace@tailwindcss-advanced-layouts` | available but low relevance here because the companion uses custom CSS, not Tailwind |

Install commands the user could choose later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`

## Docs / External Guidance

No additional Context7 library lookup was necessary for this research slice because the core implementation constraints are already explicit in repo code and local design docs, and the relevant installed skills (`frontend-design`, `vercel-react-best-practices`) plus the discovered skill candidates cover the main framework guidance surfaces.

## Recommended Execution Checklist For S04

1. **Verify ownership and truth boundary first**
   - Primary requirement: R024
   - Supporting: R019, R020, R021
   - Authoritative proof surfaces: hosted continuity script, mobile import/review/detail tests, web continuity tests, browser/UAT

2. **Use the shared Bento contract only**
   - iOS: `BentoTheme.swift`, `BentoCard.swift`
   - web: `app/globals.css`, `bento-shell.tsx`, `bento-primitives.tsx`

3. **Preserve these runtime truth surfaces**
   - `DraftReviewView.swift` source trust / match trust / diagnostics / finalize sections
   - `PersonDetailView.swift` merge/source/encounter continuity projections
   - `SyncStatusView.swift` failure codes, failure summary, pending/retry state
   - `web-companion` route render functions and `live-people.ts` structured failures

4. **Treat current red mobile proof as real**
   - ambiguous finalize-block unit behavior
   - seeded ambiguous-review UI path not reaching the asserted control
   - historical relaunch / selector quirk remains open unless directly retired

5. **Keep closeout artifacts honest**
   - If web remains green and mobile remains partial, requirement reporting must continue to say exactly that.

## Sources

- Bento visual constraints and palette/system direction (source: `DESIGN_DIRECTION.md`)
- Shared SwiftUI Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Touched mobile S04 surfaces and preserved trust/detail/status composition (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Shared web Bento shell and refreshed companion routes (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful proof boundary and remaining caveats (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`, `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`, S01/S02/S03 summaries from preloaded context)
- Installed-skill guidance for UI quality and Next.js/React discipline (source: `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`, `/Users/solvely/.agents/skills/vercel-react-best-practices/SKILL.md`)
- Available external skill candidates for SwiftUI and Next.js (source query: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Tailwind CSS"`)
