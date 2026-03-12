# M002/S04 — Research

**Date:** 2026-03-11

## Summary

Slice S04 owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and supports **R019 — Production-ready backend continuity**, **R020 — Stable full-surface verification for capture, recall, and sync**, and **R021 — Higher-quality capture review, enrichment, and draft confidence handling** at milestone-assembly time. Based on the shipped code, the project already has a meaningful Bento foundation on both iOS and web: shared tokenized palettes, card/section primitives, warm/editorial web CSS, and Bento-styled mobile surfaces for capture, people, person detail, and sync. S04 should therefore focus less on inventing a new visual system and more on finishing the assembled story: align the still-rough touched screens, close remaining visual inconsistencies, and produce truthful integrated proof that the refreshed mobile and web flows work together on the already-proven live continuity seam.

The most important execution constraint is that the visual refresh cannot drift away from the existing truth surfaces created by S01–S03. The strongest trustworthy product surfaces now are: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, plus the web companion people list/detail routes built on `BentoShell` and `bento-primitives`. These already encode the milestone’s runtime and trust semantics through stable accessibility IDs, persisted diagnostics, and read-model projections. S04 should style and verify *those* seams rather than introducing decorative replacement UIs that bypass them.

A second major constraint is verification honesty. S01 and S03 both record that targeted `xcodebuild -only-testing` can still return false-green `Executed 0 tests`. For S04, milestone-close proof should lean on: (1) the S01 continuity script as the authoritative live integration check, (2) targeted UI commands that are known to execute real tests, and/or (3) a truthful replacement proof bundle if selector-level targeting still lies. S04 should explicitly document which verification commands truly execute and which remain discovery-quirky.

## Recommendation

Take an **assembly-first Bento refresh** approach:

1. **Treat existing Bento tokens/components as the design system source of truth** on both iOS and web.
2. **Audit all M002-touched surfaces for consistency gaps** rather than redesigning from scratch.
3. **Prioritize the milestone acceptance corridor**:
   - mobile capture launcher/import/review
   - mobile people recall/recovery/detail
   - mobile sync status
   - web people list/detail continuity surfaces
4. **Keep diagnostics and trust cues visually distinct**:
   - import trust
   - match trust
   - sync/failure trust
   - recovery/relaunch state
5. **Close with truthful milestone proof** that combines live continuity plus visible Bento-guided assembled surfaces.

This is the lowest-risk path because the repo already contains both the design language and the runtime seams S04 needs. The biggest likely failure mode is not “missing tokens”; it is ending with a partially refreshed, inconsistent set of surfaces and overstating proof while the selector-discovery quirk still exists.

## Owned / Supported Active Requirements

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary slice owner: **M002/S04**
  - Research target: which touched mobile/web surfaces need alignment, what reusable tokens/primitives already exist, and what visual/runtime constraints must be preserved.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must not break the already-proven live contact/source continuity path.
  - The web people surfaces are already tied to the live/seed runtime seam in `web-companion/lib/data/people.ts` and `live-people.ts`.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 milestone proof must account for the known false-green selector issue and the unresolved relaunch-related proof caveat from S01.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and elevate the trust surfaces added in S02/S03 instead of flattening them into generic styling.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS color/spacing/tone language | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already codifies the exact palette from `DESIGN_DIRECTION.md`, including light/dark colors, status tones, spacing, and radii. |
| Shared iOS premium card/section treatment | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` (`BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge`) | Prevents screen-by-screen visual drift and keeps hierarchy, card tone, and field treatment consistent. |
| Shared web Bento shell and primitive composition | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Already provides reusable hero, panel, pill, metric, list, and timeline patterns consistent with the design direction. |
| Web Bento token palette and layout system | `web-companion/app/globals.css` | Contains the editorial/warm palette, typography, radius, halo, card, and panel system. Reusing it avoids ad hoc per-page styling. |
| Truthful hosted continuity verification | `scripts/verify-s01-live-continuity.sh` | Highest-signal proof surface for the supported live mobile→backend→web seam; do not replace with screenshot-only proof. |
| Saved-memory truth surfaces for merged/imported detail | `PeopleOrganizationViewModel.PersonDetailSnapshot` and `PersonDetailView` | S03 already shaped these as inspectable runtime outputs; S04 should style around them rather than invent new projections. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative mobile Bento tokens. Mirrors the roadmap design palette closely: warm paper light mode, graphite dark mode, evergreen primary accent, support blue, and warm warning tone.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable mobile surface system. Important because `BentoCard` supports emphasis gradients by status tone, which is already how hero areas communicate state without loud color.
- `DESIGN_DIRECTION.md` — design intent is explicit: premium, calm, product-led, restrained, minimal neon, semantic hierarchy, and one hero area per screen.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — strongest example of the desired mobile Bento direction already in production: one hero card, grouped launcher sections, measured accent use, and stable identifiers for UI proof.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — central S04 surface. It already separates identity, encounter, import trust, match trust, diagnostics, and finalize readiness. Visual work must preserve that semantic separation.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — important because it combines recovery, recall, recent people, and navigation to detail. This is likely the key mobile “assembled milestone” screen for S04 proof.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — canonical mobile read-model projection for recent people, recall results, source continuity, circle membership, and merge outcome summaries.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already exposes merge history and source continuity via Bento sections/cards. S04 should ensure the detail hierarchy feels premium and not overloaded.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and exposes failure vs healthy state with hero, detail rows, attention section, and retry card. Good candidate for milestone proof because it reflects S01 continuity observability.
- `web-companion/app/globals.css` — authoritative web visual system. It already implements the design-direction palette and premium shell patterns; likely only needs refinement/coverage rather than replacement.
- `web-companion/components/bento-shell.tsx` — shared web app frame and hero shell. Reinforces that S04 should keep the “one hero per page” pattern.
- `web-companion/app/(app)/people/page.tsx` — assembled companion screen combining sync panel, metrics, recent people, search, and continuity messaging. Strong S04 proof surface for web.
- `web-companion/app/(app)/people/[id]/page.tsx` — companion detail surface showing merged profile, encounter continuity timeline, and source continuity. Should remain aligned with mobile detail semantics.
- `web-companion/lib/data/people.ts` — environment seam for seed vs live continuity; S04 must not hard-code UI assumptions that only work in seed mode.
- `web-companion/lib/data/live-people.ts` — authoritative structured live-read error surface (`sync.live.*` codes). Useful for milestone proof around graceful failure visibility on the web side.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — currently the richest real mobile UI proof for S02/S03 flows; good candidate to extend or reuse for S04 assembled proof.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the unresolved relaunch recovery proof surface from S01. S04 must account for this known fragility.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — validates the people recall and detail navigation surfaces that are visually central to assembled M002 proof.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — validates sync status hero, attention state, and retry presence across seeded states; useful for milestone-close proof but must be checked for actual execution.

## Relevant Technology / Service Inventory

Directly relevant core technologies for this slice:
- **SwiftUI** — mobile Bento surfaces and component system
- **Next.js / React App Router** — web companion list/detail pages and Bento shell
- **Playwright / browser-driven verification** — potentially useful for truthful web surface verification if local app proof is expanded beyond current node tests (only as needed)

## Skills Discovered

Installed skills already relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| UI component systems | `building-components` | installed |
| Frontend visual design | `frontend-design` | installed |
| Motion / interaction review | `design-motion-principles` | installed |
| Next.js / React performance patterns | `vercel-react-best-practices` | installed |

Promising not-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available — install with `npx skills add microsoft/playwright-cli@playwright-cli` |

Notes:
- I did **not** install any new skills.
- The built-in installed skills already cover most of S04’s design/component needs.
- The external Next.js and Playwright skills are only worth considering if S04 expands web verification breadth materially.

## Constraints

- **Do not bypass the existing local-first and persisted-truth boundaries.** S04 is presentation and milestone assembly work on top of store/view-model/runtime seams established in S01–S03.
- **Use the existing Bento token systems, not a second parallel theme.** Mobile already has `BentoTheme`; web already has CSS custom properties in `globals.css`.
- **Keep trust surfaces separate.** `DraftReviewView` explicitly separates import trust, match trust, diagnostics, and finalize readiness. This is a requirement-level UX decision from S03, not a styling accident.
- **Use one premium hero area per screen.** This is stated directly in `DESIGN_DIRECTION.md` and already reflected in `CaptureHomeView`, `PeopleHomeView`, `SyncStatusView`, and `BentoShell`.
- **Do not overuse saturated pills or gradients.** The design direction explicitly warns against too many colored pills and flashy gradients.
- **Do not break stable accessibility identifiers.** Existing UI tests depend on IDs like `quickAddEntryLink`, `draftFinalizeButton`, `recoveredDraftRow`, `peopleRecallQueryField`, `syncStatusBadge`, and web `data-testid` hooks.
- **Do not overstate verification.** S01/S03 document that some targeted `-only-testing` invocations still report `Executed 0 tests`; S04 proof must say what truly ran.
- **Web continuity must remain runtime-selectable.** `web-companion/lib/data/people.ts` chooses seed vs live mode; styling should not assume one backend mode only.
- **Failure visibility is part of product quality, not debug-only chrome.** `SyncStatusViewModel.failureSummary`, web `syncPanel.lastFailure*`, and live `sync.live.*` codes are product surfaces.

## Common Pitfalls

- **Creating a second design system beside Bento** — Avoid adding ad hoc colors, radii, and spacing constants per screen. Reuse `BentoTheme` and `globals.css` tokens.
- **Flattening trust cues into generic cards** — `DraftReviewView` has a requirement-backed separation between import trust and match trust. Preserve that distinction visually and structurally.
- **Refreshing only the “happy path” screens** — S04 milestone proof needs the assembled corridor, including sync/failure and recovery states, not just pretty capture entry screens.
- **Treating web pages like marketing pages** — The design direction is product-led, calm, and content-first. `BentoShell` and current pages are already application UI, not splashy landing page design.
- **Breaking test identifiers while polishing copy/layout** — Many current tests locate hidden or lightweight text anchors and accessibility IDs; preserve or consciously update proof surfaces together with test changes.
- **Relying on selector-targeted xcodebuild output without checking execution count** — Known false-green risk remains. Any S04 proof plan must verify actual executed tests.
- **Introducing overly bright accent usage in dark mode** — `DESIGN_DIRECTION.md` calls for restrained dark neutrals and muted emerald, not glowing AI-tool visuals.

## Open Risks

- **Milestone proof risk:** S04 may assemble a visually polished story while R020 remains only partially retired if the iOS targeted selector/relaunch issues are not truthfully addressed.
- **Consistency risk:** Some touched screens already use Bento heavily while others may still feel uneven; S04 needs an explicit audit or it may close with a patchwork premium feel.
- **Verification-surface drift risk:** Visual cleanup could inadvertently remove hidden labels or accessibility anchors used by UI tests, regressing proof while improving appearance.
- **Web/mobile divergence risk:** Mobile and web share palette intent but separate implementations. Without careful alignment, the experience may feel “Bento-ish” on each side but not like one coherent milestone.
- **Over-restyling risk:** The fastest path is refinement; deep component rewrites would add regression surface without helping milestone acceptance.

## Highest-Value Research Findings for Execution

1. **The Bento system is already real, not aspirational.** Both iOS and web have implemented the design-direction palette and primitives. S04 should refine and complete coverage, not invent first principles.
2. **The strongest mobile assembled proof surface is likely `PeopleHomeView` plus `DraftReviewView` plus `PersonDetailView` plus `SyncStatusView`.** Together they cover recovery, recall, review, detail continuity, and sync attention state.
3. **The strongest web assembled proof surface is the people list/detail pair.** They already reflect sync state, recent people, search, merged identity, timeline continuity, and source continuity.
4. **Visual requirement R024 is already partially advanced by shipped code in S02/S03, but not yet milestone-proven.** S04 should close the proof gap by showing coherence across the full touched corridor.
5. **R020 remains the main milestone-close trap.** Even if design work is done, S04 must either retire or truthfully bound the remaining execution quirks.

## Suggested Research-to-Execution Checklist

- Audit all M002-touched mobile screens for Bento consistency:
  - `CaptureHomeView`
  - import entry views
  - `DraftReviewView`
  - `PeopleHomeView`
  - `PersonDetailView`
  - `SyncStatusView`
- Audit web companion consistency:
  - `app/(app)/people/page.tsx`
  - `app/(app)/people/[id]/page.tsx`
  - `app/(app)/circles/page.tsx`
  - shared shell/primitives/CSS token usage
- Preserve or update in lockstep all UI-proof IDs and `data-testid` hooks.
- Use `scripts/verify-s01-live-continuity.sh` as the integration regression guardrail during styling work.
- For milestone-close proof, explicitly separate:
  - real executed integration proof
  - real executed UI proof
  - known selector/discovery caveats if any remain
- If web visual proof needs browser verification, use local browser automation only against the local app runtime and finish with explicit assertions.

## Sources

- Existing research template structure (source: `~/.gsd/agent/extensions/gsd/templates/research.md`)
- Bento visual direction, palette, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Mobile Bento token system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- Mobile Bento card/section primitives (source: `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Capture launcher Bento implementation (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`)
- Draft review trust-surface structure (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`)
- People home assembled surface with recovery/recall/recent states (source: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`)
- Saved detail projection structure (source: `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`)
- Person detail Bento presentation of merge/source continuity (source: `AllMyCircles/Features/People/Views/PersonDetailView.swift`)
- Sync hero/failure/retry presentation and observability (source: `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web Bento shell and primitive component system (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`)
- Web Bento tokens and layout CSS (source: `web-companion/app/globals.css`)
- Web people assembled screen (source: `web-companion/app/(app)/people/page.tsx`)
- Web person detail continuity surface (source: `web-companion/app/(app)/people/[id]/page.tsx`)
- Seed/live runtime seam for companion data (source: `web-companion/lib/data/people.ts`)
- Structured live continuity web errors (source: `web-companion/lib/data/live-people.ts`)
- Executable mobile UI proof surfaces for imports, recovery, recall, and sync (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- External skill discovery results for SwiftUI, Next.js, and Playwright (source: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Playwright"`)
