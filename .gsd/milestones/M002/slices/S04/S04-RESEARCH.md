# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019**, **R020**, and **R021**. The codebase is already partially moved into a Bento system on both iOS and the web companion: shared SwiftUI tokens/components exist in `AllMyCircles/Features/Shared/Bento/`, and the web companion already has a parallel shell/primitives layer in `web-companion/components/` plus tokenized CSS in `web-companion/app/globals.css`. That means S04 should **finish and unify** the refresh across the specific M002-touched flows instead of inventing a second design system or doing one-off restyling.

The highest-value S04 target surface is the assembled user journey created by S01–S03: **mobile capture launcher → import/review/match flow → people/recall/detail → sync status**, plus the **web companion people/circles/detail routes** that prove continuity and read-model truth. The research shows the most important implementation constraint is not raw styling but **keeping proof truthful**: S01/S03 still record the `xcodebuild -only-testing` 0-executed selector quirk and one broad relaunch UI regression, so S04 verification should lean on already-executing UI tests and `scripts/verify-s01-live-continuity.sh`, while adding milestone-close evidence that focuses on refreshed surfaces and stable identifiers rather than fragile selector assumptions.

## Recommendation

Take a **finish-the-system, not a redesign-from-scratch** approach:

1. **Treat the existing Bento tokens as the source of truth** and close the remaining gap between design direction and implementation by tightening hierarchy, tone usage, and hero/card discipline on the already touched mobile/web flows.
2. **Keep one premium hero area per screen** and reduce repeated emphasis. The current system has the right palette, but many screens still risk feeling uniformly carded rather than intentionally tiered.
3. **Use S03’s projected truth surfaces as the visual/proof boundary**: draft import trust, match trust, finalize readiness, merge outcome, source continuity, sync status, and web read-model continuity should remain explicit and inspectable after styling.
4. **Close milestone proof with a combined artifact strategy**: truthful mobile UI test commands that actually execute, the S01 continuity script, and targeted web route verification on the live/read-model surfaces already running through `getRecentPeople`, `getPersonDetail`, `getCircles`, and `getSyncPanel`.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS visual tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already codifies the warm paper / evergreen / support / warm warning palette from `DESIGN_DIRECTION.md` and supports light/dark adaptation. |
| Shared iOS card/section/field treatment | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Prevents ad hoc SwiftUI card styling and keeps radius, borders, and emphasis patterns coherent. |
| Shared web Bento shell | `web-companion/components/bento-shell.tsx` | Already gives app frame, halo treatment, hero shell, and primary navigation without bypassing current routes. |
| Shared web primitives | `web-companion/components/bento-primitives.tsx` + `web-companion/app/globals.css` | Reuse for pills, panels, metrics, lists, and section headers instead of route-local bespoke markup/classes. |
| Hosted continuity regression proof | `scripts/verify-s01-live-continuity.sh` | Most trustworthy milestone integration signal because it runs real mobile/web proof phases and reports failures per phase. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual contract. Key rules to preserve: restrained neutral foundation, one deep accent, one warm support color, semantic hierarchy, one premium hero area per screen, less color/more structure.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — current iOS token set already mirrors the design doc palette almost exactly; S04 should extend usage, not replace it.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — current iOS reusable surfaces: `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — mobile capture launcher already uses Bento hierarchy and is a key S04 surface because it exposes all M002 ingestion entrypoints.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — central assembled M002 review flow; already separates **Identity**, **Encounter context**, **Capture source / Import trust**, **Possible existing matches / Match trust**, **Diagnostics**, and **Finalize**. This is the strongest candidate for premium refinement and milestone proof.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — stable status card pattern for save readiness and processing issues; should stay visually distinct from match/import trust rather than being collapsed.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already provides Bento hero, recovery row, recall surface, recent people, and recall results. S04 can use this as the assembled “memory workspace” on mobile.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — key saved-memory truth surface for merge continuity, encounter timeline, source captures, and memberships. Keep these durable identifiers intact while polishing hierarchy.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled; S04 likely needs proof integration and hierarchy tuning, not structural replacement.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — already using Bento shell and likely part of the polished assembled experience, though it is secondary to capture/review/detail/sync for milestone-close proof.
- `web-companion/app/(app)/people/page.tsx` — people overview already has Bento shell + metrics + sync status; this is a direct M002 assembled continuity surface.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail page is the web proof surface for merged profile, encounter continuity, and source continuity; preserve its `getPersonDetail` seam.
- `web-companion/app/(app)/circles/page.tsx` — circles page already reflects the Bento shell and sync panel; useful supporting proof for consistency across touched web routes.
- `web-companion/lib/data/people.ts` / `web-companion/lib/data/live-people.ts` — S04 should not bypass these seams; all web refresh work should continue reading through the same route/data contracts established in S01.

## Constraints

- **R024 is the owned requirement.** S04 must prove a real Bento-guided premium refresh across the mobile and relevant web surfaces touched by M002, not just document design intent.
- **S04 also supports R019 and R020.** Milestone-close proof must acknowledge that the live backend seam and UI-proof reliability are still part of what users judge as “assembled M002.”
- **Do not weaken local-first behavior.** The roadmap/context explicitly says backend availability cannot become a prerequisite for first useful capture.
- **Do not restyle by bypassing proven seams.** Mobile should continue to use store/view-model truth surfaces; web should continue through `protectAppRoute`, `getRecentPeople`, `searchPeople`, `getPersonDetail`, `getCircles`, and `getSyncPanel`.
- **Keep trust surfaces separate.** S03 deliberately split import trust from match trust; S04 should enhance that distinction visually, not blur it.
- **Proof must remain truthful about current test reality.** S01 and S03 both record that some targeted `xcodebuild -only-testing` commands can succeed with `Executed 0 tests`, and that `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still a known broad regression.
- **Web proof in this repo is node-test-based, not browser-E2E-first.** `web-companion/package.json` maps `test` and `test:e2e` to `node scripts/run-tests.mjs`; S04 should not assume a Playwright/browser harness exists as the primary truthful proof surface.

## Active Requirements This Slice Owns or Supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: `M002/S04`
  - What research implies: the slice should focus on **mobile capture/review/people/detail/sync** and **web companion people/circles/detail** because those are the actual M002-touched surfaces already carrying S01–S03 functionality.

### Supports
- **R019 — Production-ready backend continuity**
  - Support role: ensure refreshed web/mobile continuity surfaces still route through real hosted/read-model seams and are validated with the S01 continuity script.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Support role: assembled milestone proof should use the actually-executing verification surfaces and explicitly note remaining selector/relaunch caveats if still unresolved.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Support role: S04 should visually reinforce the new trust model rather than flatten it into generic styling.

## Implementation Implications by Surface

### 1. Mobile capture and review are the primary S04 premium moment
`CaptureHomeView` and `DraftReviewView` are already Bento-based, but they are where the milestone’s new value is concentrated:
- additional import entrypoints from S02
- explicit import trust and diagnostics
- ambiguous match review and decision-required behavior from S03
- finalize readiness / blockers

This means S04 should bias its polish effort toward:
- hero hierarchy and copy restraint
- stronger distinction between **hero / section / field / warning / action** layers
- reducing visual sameness across stacked cards
- making the finalize card feel like the single end-of-flow decision surface
- keeping import trust and match trust clearly distinct via tone and layout

### 2. People/detail/sync are the assembled continuity proof surfaces on iOS
`PeopleHomeView`, `PersonDetailView`, and `SyncStatusView` already expose the product truth S04 needs:
- recovery and recall
- saved detail and merge continuity
- source capture continuity
- sync status and retry/failure visibility

S04 should prefer small, coherent refinements here over structural churn. The design proof should show these screens feel like the same product family as capture/review.

### 3. The web companion already has a parallel Bento system
The web app is not starting from zero. It already has:
- `BentoAppFrame` / `BentoShell`
- card/list/panel/pill/metric primitives
- tokenized CSS using the same palette logic as iOS
- people overview, person detail, and circles routes with Bento treatment

Therefore S04 should focus on:
- closing inconsistencies between route shells
- making priority information hierarchy more obvious
- ensuring the web companion reads like the same visual system as the iOS refresh
- preserving continuity diagnostics and read-model truth in visible, styled surfaces

### 4. S04 verification should be “assembled proof,” not just style checks
The slice title includes **assembled milestone proof**. Based on S01–S03 forward intelligence, the right proof set is likely:
- the authoritative hosted regression command: `bash scripts/verify-s01-live-continuity.sh`
- mobile UI tests that actually execute for additional ingestion / review flows
- targeted sync and recall UI verification where selectors are stable and executed
- web node tests for continuity/read-model routes
- optional local browser verification only for polished local web visuals, not as the sole proof source

## Common Pitfalls

- **Over-emphasizing every card** — `DESIGN_DIRECTION.md` explicitly says one premium hero area per screen. Avoid turning every section into a gradient/tinted focal point.
- **Collapsing trust surfaces together** — S03 intentionally separated import trust and match trust; merging them into one generic “status” cluster weakens the product’s trust model.
- **Adding route-local colors/classes** — both iOS and web already have token layers. One-off colors will break the Bento system quickly.
- **Mistaking green commands for executed UI proof** — some `xcodebuild -only-testing` paths can still report success with `Executed 0 tests`. Verify executed counts or rely on known truthful commands.
- **Using browser-only proof for the web companion** — this repo’s truthful web proof surfaces are node tests. Browser checks can support visual QA, but should not replace executable proof.
- **Restyling away diagnostics** — sync failure phase/code, import diagnostics, merge outcome, and source continuity are product trust surfaces, not clutter.

## Open Risks

- **R020 may still remain partially open at milestone close** if S04 does not either retire or explicitly truthfully replace the lingering selector/relaunch caveats from S01/S03.
- **The iOS design system may still feel “samey”** because current Bento usage is broad; without hierarchy tuning, the product could be cleaner but not materially more premium.
- **Web/mobile drift risk** remains because there are parallel Bento implementations rather than one shared cross-platform token package.
- **Milestone proof could overclaim** if it presents polished visuals without anchoring them to executed continuity, recall, capture, and sync verification.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed / available in system prompt |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discoverable via `npx skills find "SwiftUI"` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | discoverable via `npx skills find "SwiftUI"` |
| Next.js App Router | `vercel-react-best-practices` | installed / relevant supporting skill |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discoverable via `npx skills find "Next.js"` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | discoverable via `npx skills find "Next.js"` |
| Playwright / web UI verification | `playwright-dev` | installed but likely secondary here because current web proof is node-test-based |
| Playwright / test authoring | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | discoverable via `npx skills find "Playwright"` |

### Suggested install commands for user consideration only
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`

## Sources

- Bento palette, hierarchy rules, and “one premium hero area per screen” constraint (source: `DESIGN_DIRECTION.md`)
- Existing iOS Bento token and primitive implementation (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile M002-touched surfaces already using Bento system (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`)
- Existing truthful UI proof surfaces and remaining caveats (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Hosted continuity proof entrypoint (source: `scripts/verify-s01-live-continuity.sh`)
- Web Bento shell/primitives and tokenized CSS (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web companion touched routes that should anchor S04 proof (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful web test runner contract (source: `web-companion/package.json`, `web-companion/src/__tests__/people-live-continuity.test.js`)
