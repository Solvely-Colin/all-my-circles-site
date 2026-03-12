# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the final assembly burden for M002 rather than one isolated subsystem. From the preloaded roadmap and requirements, this slice directly owns **R024 (Bento-guided premium UI refresh for M002 surfaces)** and supports **R019 (production-ready backend continuity)**, **R020 (stable full-surface verification for capture, recall, and sync)**, and **R021 (higher-quality capture review, enrichment, and draft confidence handling)** at milestone-proof time. Research indicates the codebase already contains a substantial Bento token/component foundation on both iOS and web, but the slice still needs to unify that work into a coherent, milestone-level proof across the touched flows instead of leaving Bento as a collection of individually refreshed screens.

The strongest path is to treat S04 as an **assembly and proof slice** with two parallel goals: (1) finish the Bento refresh on the exact user-facing M002 flow surfaces that were changed in S01–S03, and (2) produce truthful integrated evidence that those flows work together through the real hosted continuity seam where supported. The repository already has reusable Bento primitives (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface` on iOS; `bento-shell` and `bento-primitives` on web), plus refreshed screens in capture, people, sync, circles, and web companion routes. The main risks are therefore not “can Bento exist?” but rather **consistency drift**, **proof gaps around UI execution**, and **over-claiming live continuity beyond the S01-proven contact/source-capture boundary**.

## Recommendation

Take a **component-first assembly approach**, not a screen-by-screen cosmetic pass.

1. **Use the existing Bento primitives as the only styling authority** for S04-touched surfaces.
   - iOS: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift`
   - web: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, and `web-companion/app/globals.css`
2. **Scope the refresh to milestone-critical flows**, not every app surface:
   - mobile capture launcher/import entry/review/finalize
   - mobile people recovery/recall/detail
   - mobile sync status/attention state
   - web people overview/detail and circles overview
3. **Use S03’s persisted review/detail truth surfaces as the proof contract** rather than inspecting raw storage internals.
   - draft match/import trust sections and finalize CTA state on mobile
   - person detail merged history/source continuity projections on mobile and web
   - sync status/failure visibility on mobile and web
4. **Do not hand-roll a new design system or parallel proof harness.** Reuse the current token/component seams and the existing highest-signal verification entrypoints, especially `scripts/verify-s01-live-continuity.sh` for hosted continuity.
5. **Be explicit about proof boundaries.** S04 can truthfully claim assembled milestone proof only on the hosted boundary S01 actually verified: contact/source-capture continuity plus web live reads. It should not imply full live write/read coverage for circles/events/encounters beyond what existing proof supports.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared Bento styling across iOS surfaces | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the design-direction palette, spacing, tones, confidence badges, and section shells used by capture/people/sync screens. |
| Shared Bento styling across web surfaces | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | Already provides the warm editorial Bento shell, metric cards, pills, panels, and timeline/list primitives; avoids fragmented page-local styling. |
| Live continuity verification | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy executed proof surface because it reports mobile, web, and smoke phases separately on the real hosted seam. |
| Review and merge truth surfaces | `DraftReviewView` + `PeopleOrganizationViewModel` projections + `PersonDetailView` | S03 already moved truth out of ad hoc UI heuristics into persisted/projection-based state; S04 should style and verify these surfaces, not re-derive them. |
| Web companion page composition | Existing server components in `web-companion/app/(app)/people/page.tsx`, `[id]/page.tsx`, and `circles/page.tsx` | These already compose around stable read-model data seams and Bento primitives. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm editorial light theme, restrained graphite dark theme, deep evergreen accent, limited warm/support accents, and explicit anti-patterns like neon/purple-gradient AI aesthetics.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS token layer for palette, spacing, radii, confidence states, and semantic tones. Reuse rather than introducing page-local constants.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS surface primitives: card shell, section shell, confidence badge, and field surface. These are the correct reuse seams for any additional S04 visual work.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher/home; likely part of the final assembled proof path because S02 added new import entrypoints here.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — key milestone review surface combining import trust, match trust, diagnostics, and finalize readiness. This is the most important mobile proof surface for R021 + R024 interaction.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — recovery, recall, filters, recent people, and results now live inside Bento sections. Also contains the `recoveredDraftRow` anchor that matters for the unresolved relaunch proof gap.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-memory proof surface for encounter history, merge continuity, and source captures using Bento cards/sections.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Bento-styled sync hero, detail, failure summary, and retry surface; relevant to both R010 support and milestone proof assembly.
- `web-companion/app/globals.css` — canonical web token layer; mirrors `DESIGN_DIRECTION.md` with warm paper light theme, graphite dark theme, halo treatment, typographic hierarchy, card radii, pill tones, and responsive layout rules.
- `web-companion/components/bento-shell.tsx` — top-level app frame and hero shell. Reuse this for any new companion pages or refinements so navigation and hero framing stay consistent.
- `web-companion/components/bento-primitives.tsx` — web card/panel/pill/timeline primitives. Keep page work at composition level rather than inventing route-specific wrappers.
- `web-companion/app/(app)/people/page.tsx` — web overview already follows the Bento shell and keeps continuity/status context visible alongside recent people and search results.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail page already projects read-model identity, encounter continuity, source continuity, and circle presence through Bento structures.
- `web-companion/app/(app)/circles/page.tsx` — circles overview is already Bento-aligned and useful for milestone-level cross-surface coherence proof.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still contains the relaunch recovery test that failed in S01; this is the main outstanding mobile proof risk for assembled S04 proof.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — reliable-seeming proof surface for recent people, recall query, circle filtering, empty-state diagnostics, and detail navigation.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — reliable-seeming proof surface for local-only, healthy, and attention-needed sync states.

## Constraints

- **S04 directly owns R024 and only supports R019/R020/R021.** The slice should not quietly expand into a broad redesign or backend scope change.
- **Local-first remains non-negotiable.** S04 cannot make premium refreshed flows depend on hosted auth/backend availability for first-use capture.
- **Hosted continuity proof is intentionally narrow.** S01 explicitly proved contact/source-capture continuity and matching web live reads. S04 must avoid implying broader hosted coverage for circles, events, or encounters as independent entities unless new proof is added.
- **UI proof is still partially fragile.** S01 and S03 both recorded that some `xcodebuild -only-testing` invocations can return success with `Executed 0 tests`; milestone-close proof must prefer commands that are known to execute real tests or explicitly call out selector quirks.
- **The unresolved relaunch recovery anchor still matters.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains the clearest named red path in the milestone context.
- **Design work must stay attached to reusable primitives.** The roadmap/context explicitly rejects screenshot-only polish or cosmetic churn detached from real touched product surfaces.
- **Web work uses stable App Router server-component composition.** The current companion pages are server-rendered composition surfaces around read-model helpers; avoid unnecessary client-only rewrites for active-state or visual polish.

## Common Pitfalls

- **Treating S04 as a pure polish slice** — Avoid this by tying every visual update to milestone-touched workflows and proof surfaces: capture/import review, recall/detail, sync attention, and companion continuity pages.
- **Forking the Bento system per screen** — Avoid page-local palette/radius/shadow constants. Reuse `BentoTheme` on iOS and the CSS custom properties plus Bento web primitives on the web.
- **Overusing accent colors and pills** — `DESIGN_DIRECTION.md` explicitly warns against noisy colored UI. Preserve one hero emphasis area per screen and use support/warm states semantically.
- **Breaking test selectors during visual cleanup** — iOS views already contain important `accessibilityIdentifier` hooks (`draftFinalizeButton`, `recoveredDraftRow`, `peopleRecallQueryField`, `syncStatusBadge`, etc.). Keep these stable while refactoring layout.
- **Claiming milestone proof from selector-green runs that executed 0 tests** — Prefer broader truthful commands or the S01 continuity script; when targeted selectors are used, verify actual test execution counts.
- **Re-deriving merge/match state in the UI** — S03 intentionally made persisted draft state and projected person detail snapshots the source of truth. Styling should consume these surfaces, not recreate logic in views.
- **Creating web-only or mobile-only visual semantics for the same concept** — Sync tone, source continuity, merge continuity, and trust cues should stay semantically aligned across platforms even if the layout differs.

## Open Risks

- The biggest milestone-close risk remains **R020 proof credibility**, not primitive availability. If S04 closes with beautiful screens but still relies on selector-false-green commands, the milestone proof caveat survives.
- The unresolved mobile relaunch recovery path may require product/UI adjustment in `PeopleHomeView` and/or the draft recovery flow, not just a test change.
- Because Bento primitives already exist, the real implementation risk is **consistency drift**: subtle divergence in spacing, pill usage, hero emphasis, and list/detail layout across iOS and web could weaken the “assembled milestone” feel even if each screen is individually acceptable.
- Web companion pages appear visually refreshed, but the research found no obvious dedicated visual regression or snapshot tests for Bento composition. S04 may need stronger artifact-level assertions or route-level tests if milestone proof requires explicit web UI evidence beyond continuity contract tests.
- If S04 tries to extend the live backend boundary while also finishing design and proof, scope could sprawl into a second S01. Keep proof on the already-supported hosted seam unless an explicit new contract is added.

## Skill Discovery

Directly relevant installed skills already present in the environment:

- **`frontend-design`** — installed; highly relevant for turning the touched web/mobile surfaces into a distinctive, non-generic premium Bento assembly.
- **`building-components`** — installed; highly relevant because S04 should lean on reusable Bento primitives, accessibility hooks, and composable component APIs instead of page-local styling.
- **`vercel-react-best-practices`** — installed; relevant on the web companion because S04 composes Next.js/React App Router pages around stable server-component seams.
- **`swiftui`** — installed; relevant for SwiftUI surface refinement and verification-safe component reuse on iOS.

Promising non-installed skills discovered via `npx skills find` (do **not** install automatically):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — 8K installs |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — 2.7K installs |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — 7.8K installs |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — 2.9K installs |
| React | `vercel-labs/agent-skills@vercel-react-best-practices` | already installed in this environment |

Suggested install commands if the user wants them later:

- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`

## Technology Notes

### SwiftUI

Relevant Apple guidance confirms that S04 should continue using adaptive color behavior and reusable view composition instead of hardcoding one-theme assumptions. Current repo practice already aligns with this by wrapping `UIColor`-backed light/dark values in `Color(light:dark:)` and centralizing visual tokens in `BentoTheme`. Previewing light/dark variants is also a useful low-cost verification step for any additional S04 work.

### Next.js / React

The web companion is already following the right high-level pattern for App Router: route pages are server components that fetch data from stable seams and compose reusable UI primitives. If S04 needs active-navigation behavior or small client interactivity, keep it isolated in small client components rather than converting whole pages.

## Suggested Research-to-Execution Focus

1. **Audit all S04-touched screens for primitive reuse consistency**
   - iOS: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, `CirclesHomeView`
   - web: people overview/detail, circles overview, app frame
2. **Close the remaining relaunch proof gap truthfully**
   - Investigate why `recoveredDraftRow` is not reliable after relaunch in the scanned-draft case.
   - Prefer a product-surface fix over weakening the test.
3. **Define milestone-close proof around trustworthy commands**
   - keep `bash scripts/verify-s01-live-continuity.sh`
   - include real-executing mobile UI coverage for capture/recall/sync
   - avoid depending solely on selector forms known to return `Executed 0 tests`
4. **Use artifact checks for Bento system coherence**
   - confirm mobile screens import/reuse `BentoTheme`/`BentoCard`
   - confirm web routes reuse `bento-shell`/`bento-primitives` and root CSS tokens
5. **Keep continuity/error/trust surfaces visible during polish**
   - import trust vs match trust separation in review
   - merge/source continuity in detail
   - sync retry/failure metadata on mobile and web

## Sources

- M002 roadmap, context, decisions, and requirements (preloaded milestone context in prompt)
- `DESIGN_DIRECTION.md` — Bento visual direction and anti-patterns
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token layer
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — iOS shared Bento primitives
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — milestone-critical mobile review surface
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — recovery and recall surface with existing relaunch anchor
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — mobile sync attention/status surface
- `web-companion/components/bento-shell.tsx` — web app frame and hero shell
- `web-companion/components/bento-primitives.tsx` — reusable web Bento components
- `web-companion/app/globals.css` — web Bento tokens and layout styling
- `web-companion/app/(app)/people/page.tsx` — web overview composition
- `web-companion/app/(app)/people/[id]/page.tsx` — web detail composition
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — outstanding relaunch proof gap
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — recall proof surface
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — sync proof surface
- Apple SwiftUI documentation via Context7 (`/websites/developer_apple_swiftui`) — adaptive color scheme and reusable SwiftUI theming patterns
- Next.js documentation via Context7 (`/vercel/next.js`) — App Router composition and client/server boundary patterns
- `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "React"` — external skill discovery results
