# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** and directly supports the milestone-close proof for **R019**, **R020**, and the already-validated but newly restyled **R021** surfaces. The slice is not green by default just because Bento code exists: most of the shared token and screen-level refresh work is already present in-repo, but the remaining risk is that milestone proof can still fail if the refreshed flows break or obscure the existing truth surfaces, or if proof leans on false-green targeted UI commands that still report `Executed 0 tests`.

The strongest path for S04 is to treat it as an **assembly-and-proof slice**, not a greenfield design-system slice. The cross-surface Bento foundation already exists in `AllMyCircles/Features/Shared/Bento/*`, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx`. The real work left is to verify that the touched mobile and web screens stay faithful to M002’s persisted trust seams, then close the remaining proof gaps with truthful commands and milestone evidence that explicitly distinguishes real executed tests from selector quirks.

## Recommendation

Use the existing Bento primitives and refreshed screens as the implementation baseline, then focus S04 execution on three things:

1. **Preserve truth surfaces, don’t redesign data semantics**
   - Mobile refresh must continue projecting persisted draft match state, import diagnostics, source continuity, merge outcome, and sync attention from the same view-model/store seams established in S01–S03.
   - Web refresh must continue reading through `protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getCircles`, and `getSyncPanel` rather than introducing a styling-only or alternate read path.

2. **Retire or truthfully replace shaky UI proof**
   - Do not trust class-path `-only-testing` selectors that return `Executed 0 tests`.
   - Use the already-proven hosted continuity script, real node web tests, and whichever iOS commands demonstrably execute tests as the milestone-close proof basis.
   - If the broad relaunch regression or ambiguous seeded launch flow remains red, document that truthfully and either fix the launch path/tests or replace the proof claim with stronger executed evidence.

3. **Keep Bento restrained and componentized**
   - The design direction calls for one hero/status moment per screen, calm paper/graphite surfaces, restrained accent usage, and content-first hierarchy.
   - Avoid “card spam,” excessive colored pills, or view-local styling drift that weakens the shared system.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento token system | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`, `web-companion/app/globals.css` | The palette already matches `DESIGN_DIRECTION.md` almost exactly, including light/dark support and semantic status tones. |
| Mobile premium section/card composition | `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge` | These already wrap real data surfaces without changing underlying semantics or accessibility IDs. |
| Web shell and dashboard primitives | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx` | They provide a stable shared shell/cards/pills/panels layer so page files stay focused on read-model truth. |
| Hosted continuity milestone proof | `scripts/verify-s01-live-continuity.sh` | S01/S03 identify this as the most trustworthy executed integration proof because it runs real mobile and web checks and reports phases separately. |
| Ambiguous match seed data | `AllMyCircles/App/UITestSeeder.swift` (`.ambiguousMatchReview`) | The seeded scenario already creates the exact persisted ambiguous draft state S03 proof depends on; debugging should start here rather than inventing new fixtures. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm paper light theme, graphite dark theme, restrained evergreen accent, one premium hero area per screen, minimal blue usage, premium not flashy.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile token source already mirrors the documented palette in light and dark mode.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared mobile primitives for hero cards, sections, field surfaces, and confidence badges.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — refreshed launcher already follows the “single hero + grouped entry cards” rule and preserves entrypoint accessibility identifiers.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — key S04 mobile truth surface; preserves separation of **import trust**, **match trust**, **diagnostics**, and **finalize readiness** while moving onto Bento composition.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — uses a hero, recovery card, recall controls, and grouped recent/results sections while preserving `recoveredDraftRow`, recall field/filter hooks, and result identifiers.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative mobile detail surface for encounter/source/merge continuity; should remain driven by `PersonDetailSnapshot`, not recomputed view state.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already refactored into Bento status dashboard while preserving badge, pending, failure, and retry identifiers.
- `web-companion/app/globals.css` — root web token contract with matching palette, type, shells, cards, panels, pills, timelines, and dark-mode variables. Imported globally from App Router root layout, which matches Next.js guidance.
- `web-companion/components/bento-shell.tsx` — shared application frame and page hero shell for the touched web routes.
- `web-companion/components/bento-primitives.tsx` — reusable web section headers, status cards, metric cards, list cards, pills, panels, and timeline components.
- `web-companion/app/(app)/people/page.tsx` — keeps page data on `getRecentPeople`, `getSyncPanel`, and `searchPeople`; Bento is a presentation layer only.
- `web-companion/app/(app)/people/[id]/page.tsx` — keeps person detail on `getPersonDetail`; source continuity and encounter timeline remain read-model driven.
- `web-companion/app/(app)/circles/page.tsx` — keeps circles page on `getCircles` and `getSyncPanel`; Bento shell is visual only.
- `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md` — critical forward intelligence: mobile Bento code is present, but targeted verification still fails on the ambiguous-match path and seeded launch flow, and this is likely not a rendering bug.
- `AllMyCircles/App/UITestSeeder.swift` — ambiguous seeded scenario creates two saved “Alex Rivera” contacts and one imported LinkedIn draft, then precomputes match candidates via `store.matchCandidates(forDraftID:)`.
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — current unit-level ambiguous proof expects finalize to block until decision, then expects explicit `.mergeIntoExisting` and `.keepSeparate` selection to persist.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — current UI-level ambiguous proof assumes seeded launch lands on a discoverable review surface immediately.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative web live-continuity test surface proving structured success/failure behavior via the existing people data seam.

## Active Requirements This Slice Owns or Supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: **M002/S04**
  - S04 must prove the touched mobile and web surfaces visibly follow the Bento direction and feel materially more premium than the M001 baseline.

### Supported
- **R019 — Production-ready backend continuity**
  - S04 supports milestone-close proof by showing the refreshed web/mobile continuity surfaces still ride the real hosted seam introduced in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must not rely on false-green selectors and should contribute truthful assembled milestone proof that explicitly names which commands actually execute tests.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 touches these exact review/detail surfaces; the refresh must preserve import trust, match trust, diagnostics, and saved continuity.

## Constraints

- **Local-first remains non-negotiable.** S04 cannot make the premium refresh depend on live backend availability; offline/recovery surfaces must remain visible and primary where appropriate.
- **Do not bypass established data seams.** Mobile must continue using `RelationshipMemoryStore`, `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, and `SyncStatusViewModel`. Web must continue using `protectAppRoute` and `lib/data/people` accessors.
- **One hero/status moment per screen.** This is called out in the design direction and reinforced by T03 summary; over-highlighting everything would violate the premium Bento intent.
- **Stable accessibility/test identifiers must survive layout changes.** Existing proof depends on identifiers like `draftMatchSectionTitle`, `draftFinalizeButton`, `recoveredDraftRow`, `personDetailMergeOutcome`, `syncStatusBadge`, etc.
- **Targeted iOS selector commands are still unreliable in this repo.** S01/S03 explicitly warn that some `xcodebuild -only-testing` invocations can return success with `Executed 0 tests`.
- **The known unresolved relaunch proof gap still matters.** S01 says `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains a real red path. S04 milestone proof has to either retire this or truthfully scope around it.

## Common Pitfalls

- **Treating S04 like a fresh design-system build** — Avoid rebuilding tokens or primitives. The Bento foundation already exists; duplicating it will create drift and wasted work.
- **Collapsing trust surfaces into generic UI polish** — `DraftReviewView` must keep source trust and match trust separate. `PersonDetailView` must keep source continuity and merge outcome explicit. `SyncStatusView` must keep failure/retry state inspectable.
- **Using web styling that hides data-contract provenance** — The web routes should continue signaling that they are read-model / continuity surfaces, not freeform marketing dashboards.
- **Relying on targeted selector success without checking execution counts** — A green exit code is not enough in this repo; milestone proof must mention whether tests actually executed.
- **Assuming the ambiguous-match UI failure is caused by Bento layout** — T03 summary says the likelier issue is seeded launch/root navigation or stale test assumptions, not the visual refactor itself.
- **Overusing colored pills and tinted cards** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and generic AI-tooling visual noise.

## Open Risks

- **Milestone-close proof may still be caveated if the ambiguous seeded UI path is not repaired.** `AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave` currently assumes immediate landing on the review state after seeded launch, but that path no longer appears discoverable.
- **R020 may remain partially unresolved if S04 leans too hard on hosted continuity script alone.** The script is trustworthy, but the milestone still needs honest accounting of broad capture/recall/sync UI execution status.
- **Visual-system drift across mobile and web is still possible.** The tokens largely match today, but future changes could diverge because SwiftUI and CSS are separate implementations rather than one generated token source.
- **Premium feel can regress into density/card clutter.** Several touched screens now use multiple nested cards; this needs restraint review against the “one premium hero area per screen” rule.
- **Web routes currently look production-shaped but remain seed/demo-driven by default.** That is fine for visual research, but assembled proof must tie back to the live continuity seam where appropriate instead of implying every route is live-backed by default.

## Skill Discovery

Directly relevant technologies for this slice:
- SwiftUI
- Next.js App Router
- Cross-surface design systems / component primitives

Installed/available skills already present in system prompt:
- **Installed:** `frontend-design` — relevant for premium UI composition and visual direction.
- **Installed:** `building-components` — relevant for token/primitives/component-system work.
- **Installed:** `design-motion-principles` — potentially useful if S04 extends to motion/polish audit, though not core to current blocking proof.
- **Installed:** `vercel-react-best-practices` — relevant to touched Next.js/React page composition.

Promising external skills discovered (do not install automatically):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | Available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | Available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | Available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | Available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Design systems | `refoundai/lenny-skills@design-systems` | Available — `npx skills add refoundai/lenny-skills@design-systems` |

## Library / Framework Notes

### SwiftUI
- Official SwiftUI docs confirm using adaptive colors and environment-aware color scheme handling is the correct approach for light/dark styling.
- The current `BentoTheme` implementation already uses dynamic light/dark `Color` values and is aligned with Apple’s adaptive theming model.
- For S04, the main SwiftUI concern is not unfamiliar API usage but preserving semantics and identifiers while composing via `ScrollView` and custom cards.

### Next.js App Router
- Official Next.js docs confirm that global CSS belongs in the root `app/layout.tsx`; the current `web-companion/app/layout.tsx` + `app/globals.css` setup matches that guidance.
- Because global styles persist across routes in App Router, S04 should keep `globals.css` truly app-wide and avoid route-specific hacks that could create style conflicts.

### React / component composition
- React guidance continues to favor extracting reusable presentational components and keeping list rendering stable with proper keys.
- The current web Bento primitives follow this well; S04 should keep page files data-driven and use component composition rather than hand-inlined duplicate markup.

## Research Findings by Slice Concern

### 1. Bento foundation is already largely implemented
The repo already contains both sides of the cross-surface Bento system:
- mobile tokens and primitives in `AllMyCircles/Features/Shared/Bento/*`
- web CSS tokens, shell, and primitives in `web-companion/app/globals.css` and `web-companion/components/*`

These match `DESIGN_DIRECTION.md` closely, including:
- warm paper light theme
- graphite dark theme
- evergreen primary accent
- warm support accent
- restrained status colors

This means S04 should spend little to no time researching palette or primitive invention unless drift is detected.

### 2. The slice’s highest risk is proof integrity, not missing UI code
T03 summary is explicit: the Bento code landed, but verification stayed red because:
- the ambiguous-match unit test still hits `finalizeBlocked([.ambiguousMatchDecisionRequired])`
- the ambiguous-match seeded UI test no longer lands on an immediately discoverable review surface after launch

That means milestone research should prioritize:
- seeded launch/navigation assumptions
- whether tests should navigate into the draft review surface rather than expecting immediate landing
- whether the unit test expectation drifted from the store-owned matching contract

### 3. The assembled proof should treat mobile and web differently
Web proof is comparatively strong:
- `web-companion/src/__tests__/people-live-continuity.test.js` exercises real success/failure continuity behavior on the actual read-model seam.
- The refreshed web pages still read through the same seam.

Mobile proof is comparatively fragile:
- targeted selector discovery can be false-green
- relaunch recovery remains historically fragile
- the ambiguous seeded UI path currently appears broken at launch/navigation level

So the assembled milestone proof should likely combine:
- hosted continuity script for end-to-end continuity
- node web tests for continuity/read-model surfaces
- explicit mobile commands whose xcresult/output shows real executed tests
- honest written caveats where the broader selector bug still exists

### 4. S04 must preserve the trust-separation invented in S03
The premium refresh touches the exact surfaces that gained product trust in S03:
- `DraftReviewView` keeps **import trust** and **match trust** in separate sections
- `PersonDetailView` projects **source captures** and **merge outcome** explicitly
- `SyncStatusView` keeps **failure summary**, **failure phase/code**, and **retry** visible

If S04 collapses these into prettier but flatter summaries, it would violate both R010’s spirit and R021’s supporting role.

## Suggested Execution Checks for the Next Agent

1. **Read current screen code before editing proof assumptions**
   - `DraftReviewView.swift`
   - `PeopleHomeView.swift`
   - `PersonDetailView.swift`
   - `SyncStatusView.swift`
   - `web-companion/app/(app)/people/page.tsx`
   - `web-companion/app/(app)/people/[id]/page.tsx`
   - `web-companion/app/(app)/circles/page.tsx`

2. **Debug the ambiguous seeded launch path first**
   - inspect `UITestSeeder.seedAmbiguousMatchReview`
   - inspect app launch behavior with that seed
   - verify whether the app opens on People, Capture, or another root tab
   - only then update `AdditionalIngestionSourcesUITests.testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave`

3. **Treat the unit test failure as a contract check, not a visual bug**
   - compare the current `RelationshipMemoryStore` finalize blocking contract against the test expectation in `CaptureFlowAdditionalSourcesTests.testAmbiguousImportedDraftBlocksFinalizeUntilUserChoosesMergeOrKeepSeparate`
   - verify whether the test is missing an expected refresh/reload step after blocked finalize

4. **Assemble milestone proof from truthful surfaces**
   - prefer `bash scripts/verify-s01-live-continuity.sh`
   - use real node test commands in `web-companion`
   - only include iOS `xcodebuild` commands in final proof if execution counts are real and inspectable

## Sources

- Bento visual direction and palette rules (source: `DESIGN_DIRECTION.md`)
- Shared mobile Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Refreshed mobile M002 surfaces (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Shared web Bento shell, primitives, and globals (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`)
- Refreshed web companion routes (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Current T03 blocker details (source: `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md`)
- Ambiguous match seeded scenario and failing proof surfaces (source: `AllMyCircles/App/UITestSeeder.swift`, `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`)
- Web live continuity proof surface (source: `web-companion/src/__tests__/people-live-continuity.test.js`)
- SwiftUI adaptive color / color scheme guidance (source: Apple SwiftUI docs via Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router global CSS guidance (source: Next.js docs via Context7 `/vercel/next.js`)
- React reusable component/list composition guidance (source: React docs via Context7 `/websites/react_dev`)
