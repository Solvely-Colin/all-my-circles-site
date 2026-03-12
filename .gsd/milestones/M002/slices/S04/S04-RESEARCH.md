# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 directly** and materially supports closing **R019** and **R020** at the assembled milestone level, with supporting carry-through for the already-validated **R021** trust surfaces. The codebase is no longer starting from a blank Bento exploration: both iOS and web already contain a real Bento token/component layer plus several refreshed screens. The slice is therefore less about inventing a new design system and more about finishing a coherent cross-surface rollout, tightening proof around the touched flows, and making sure the final milestone evidence is truthful about what executed versus what only compiled.

The strongest implementation path is to treat S04 as an **assembly-and-proof slice** over the proven S01–S03 seams. On iOS, the key touched surfaces are already Bento-based: capture home, draft review, people home, person detail, circles home, and sync status. On web, the people overview, person detail, and circles routes already use shared Bento shell/primitives. The remaining risk is not “can Bento be added?” but “is the Bento language coherent across the actual M002 journey, and can milestone-close verification prove the refreshed surfaces while staying honest about the known Xcode selector quirk and the remaining relaunch regression?”

## Recommendation

Take a **finish-the-system, not screen-by-screen restyling** approach:

1. **Use the existing Bento primitives as the only styling authority** on touched surfaces.
   - iOS: `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge`
   - web: `BentoAppFrame`, `BentoShell`, `BentoSectionHeader`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPanel`, `BentoPill`, `BentoTimeline`
2. **Polish the end-to-end M002 flow surfaces that matter for user proof**, not unrelated app areas:
   - capture launcher/import entry
   - review with import trust + match trust + finalize state
   - people recall/recovery list
   - person detail merged/source continuity
   - sync attention/status
   - web people/circles/detail continuity views
3. **Close the milestone with explicit proof boundaries**, likely combining:
   - `bash scripts/verify-s01-live-continuity.sh` for the most truthful executed live integration proof
   - targeted/passing UI tests where they really execute
   - explicit written caveat or replacement proof for the still-fragile `-only-testing` selector behavior and the relaunch regression if not fixed
4. **Do not hand-roll a second visual language**. S04 should refine spacing, emphasis hierarchy, and consistency within the current Bento primitives instead of introducing one-off cards, ad hoc colors, or per-screen custom chrome.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface premium styling | iOS `BentoTheme` + `BentoCard`/`BentoSection`; web `bento-shell.tsx` + `bento-primitives.tsx` | These already encode the M002 palette, hierarchy, and reusable structure. Reusing them keeps the refresh coherent and lowers regression risk. |
| Review trust presentation | `DraftReviewView.swift` separate “Import trust” and “Match trust” sections | S03 already proved this trust separation; S04 should visually strengthen it, not collapse it. |
| Milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | It is the most trustworthy existing phase-separated executable proof across mobile hosted contract + web live continuity. |
| Web route composition | `renderPeoplePage`, `renderPersonDetailPage`, `renderCirclesPage` using existing data/auth seams | The routes already stay on protected/read-model seams. S04 should avoid bypassing those seams for cosmetic work. |
| Failure visibility on sync | `SyncStatusView.swift` and web sync panel/status cards | R010/R019 proof depends on visible persisted failure state. Styling must preserve or improve legibility, not hide it. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento visual direction: warm editorial light surfaces, graphite/dark mode, deep evergreen primary accent, restrained support blue, warm ochre for warning/supporting emphasis. This is the style contract S04 should measure against.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS design token source for palette, spacing, radius, field confidence, and status tones. Reuse instead of adding screen-local colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — core iOS composition primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`). These should remain the shared base for touched mobile surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher for quick add, card scan, email signature, LinkedIn URL, and phone contacts. Good reference for the M002 capture entry hierarchy.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — central M002 trust surface. Already separates identity, encounter context, import trust, match trust, diagnostics, and finalize readiness with stable accessibility IDs. This is the highest-value iOS refresh surface.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Bento people landing page with recovery row, recall search, recent people, and recall results. Important because it contains the unresolved relaunch recovery anchor (`recoveredDraftRow`).
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — enriched saved-memory detail surface for merged outcome and source continuity. S04 should use this as the mobile proof target for S03’s persisted truth.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Bento sync/failure visibility surface. Critical for supporting R019 and R020 without hiding failure context.
- `web-companion/components/bento-shell.tsx` — shared web frame and hero layout; already defines the consistent app shell.
- `web-companion/components/bento-primitives.tsx` — web component vocabulary for cards, pills, panels, metrics, lists, and timelines. Primary web reuse layer.
- `web-companion/app/(app)/people/page.tsx` — current people overview on top of the existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams. Good proof surface for cross-surface Bento consistency.
- `web-companion/app/(app)/people/[id]/page.tsx` — current person detail on top of `getPersonDetail`; preserves merged profile, timeline, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — current circles route on top of `getCircles` and `getSyncPanel`; important because roadmap/summaries explicitly mention circles inheriting the warm Bento shell.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still includes the unresolved relaunch regression path. S04 must either fix this or truthfully replace it with stronger milestone proof.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — good stable UI proof surface for local-only / healthy / attention-needed sync states.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — authoritative exercised UI surface for S02/S03 import + match review behavior, with stable IDs for trust UI.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative web live-read proof with explicit structured errors and no silent fallback.
- `scripts/verify-s01-live-continuity.sh` — milestone-close integration anchor unless a stronger assembled command is added in S04.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research focus: ensure the refresh is present on the actual M002 user journey, uses reusable tokens/components, and avoids cosmetic one-offs.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports milestone-close proof by showing the refreshed surfaces still sit on the real hosted continuity path and do not regress into seed-only or cosmetic-only demos.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports milestone-close proof by either retiring remaining UI caveats or documenting stronger truthful replacement proof.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve and visually elevate the trust surfaces rather than weaken them.

## Constraints

- **Local-first remains non-negotiable.** S04 cannot make the premium refresh depend on live backend availability; offline/recovery states must stay first-class.
- **Do not bypass established seams.** Mobile sync stays behind runtime-selected backend clients; web surfaces stay behind `protectAppRoute` and the current people/circles read-model functions.
- **Failure visibility must remain legible.** Sync failures, import diagnostics, and ambiguous match states are product trust surfaces, not clutter to hide.
- **The proven hosted continuity boundary is still intentionally narrow.** S01 only truthfully proves the contact/source-capture continuity seam; S04 should not over-claim circles/events/encounters as independently live-synced unless newly proven.
- **Targeted Xcode `-only-testing` selectors remain fragile.** Some invocations still report green with `Executed 0 tests`; proof plans must prefer commands that demonstrably execute tests.
- **One relaunch regression remains real.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still the known blocker from S01.
- **Design work must stay tied to shipped surfaces and reusable primitives.** The roadmap explicitly rejects screenshot-only polish or detached style churn.

## Common Pitfalls

- **Mistaking existing Bento adoption for completed S04 proof** — Many touched screens are already styled, but S04 still needs milestone-level coherence and proof. Avoid assuming “already Bento” means “requirement closed.”
- **Adding ad hoc tones per screen** — The current palette is intentionally restrained. Reuse `BentoTheme.StatusTone`/web tone classes instead of adding new accent colors to solve local styling problems.
- **Collapsing trust surfaces for visual simplicity** — `DraftReviewView` deliberately separates import trust from match trust. Combining them would regress S03’s proven product clarity.
- **Over-polishing web shell while ignoring mobile proof caveats** — R024 alone is insufficient; S04 also needs assembled milestone proof. Leaving the relaunch/proof caveat unaddressed risks incomplete milestone closeout.
- **Using false-green selector commands in milestone evidence** — Commands that report `Executed 0 tests` are not trustworthy proof. Prefer the continuity script and known-executing suites.
- **Cosmetic rewrites that break accessibility hooks** — iOS UI tests depend on identifiers like `recoveredDraftRow`, `draftMatchSectionTitle`, `draftFinalizeButton`, `syncStatusBadge`, etc. Web tests similarly rely on `data-testid` seams. Preserve them.

## Open Risks

- The **relaunch recovery regression** may be deeper than styling and could continue blocking a “fully retired” R020 story unless explicitly fixed in S04.
- The **selector/discovery quirk** can still produce misleading success output, making milestone-close proof easy to overstate if the command contract is not tightened.
- The web Bento system currently appears **componentized but lightweight**; without discipline, later page tweaks could drift from the iOS hierarchy even while using the same names.
- The current refreshed surfaces may still feel **incrementally nicer rather than materially premium** unless S04 sharpens hierarchy, hero usage, density, and consistency across the entire path.
- If S04 expands proof scope too broadly beyond the already-proven hosted entity boundary, it could create claims the repo cannot execute truthfully.

## Skill Discovery

Per the available installed skills and targeted discovery, the directly relevant technologies are SwiftUI, React/Next.js, and reusable component systems.

### Installed skills already available
- **`swiftui`** — installed project/user skill; directly relevant for mobile surface refinement and iOS verification-aware UI changes.
- **`frontend-design`** — installed; directly relevant for premium Bento refinement and visual hierarchy decisions.
- **`building-components`** — installed at `/Users/solvely/.agents/skills/building-components/SKILL.md`; directly relevant because S04 depends on reusable Bento primitives rather than one-off screens.
- **`vercel-react-best-practices`** — installed at `/Users/solvely/.agents/skills/vercel-react-best-practices/SKILL.md`; relevant for the web companion’s Next/React route composition and avoiding avoidable performance/structure regressions.

### Promising not-installed skills discovered
- **SwiftUI**
  - `avdlee/swiftui-agent-skill@swiftui-expert-skill` — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
  - `twostraws/swiftui-agent-skill@swiftui-pro` — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- **Next.js**
  - `wshobson/agents@nextjs-app-router-patterns` — `npx skills add wshobson/agents@nextjs-app-router-patterns`
  - `sickn33/antigravity-awesome-skills@nextjs-best-practices` — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`
- **React**
  - `vercel-labs/agent-skills@vercel-react-best-practices` — `npx skills add vercel-labs/agent-skills@vercel-react-best-practices`

## Skill Notes Applied During Research

- **frontend-design** reinforces that S04 should choose and execute a clear premium aesthetic direction rather than drift into generic “AI startup polish.” This aligns exactly with `DESIGN_DIRECTION.md`.
- **building-components** is directly applicable because the repo already has reusable Bento primitives on both platforms; S04 should deepen those rather than fork them.
- **vercel-react-best-practices** is relevant on the web side because the people route already parallelizes independent reads with `Promise.all`, a good pattern to preserve during any S04 route refinements.

## Technology Notes

### SwiftUI / iOS
- The mobile app already has a **shared tokenized Bento layer** and broad adoption on the M002 surfaces.
- The most valuable surface for S04 is `DraftReviewView.swift` because it embodies the M002 trust model from S02/S03 and has many stable accessibility hooks for proof.
- `PeopleHomeView.swift` is both a design target and a verification risk because it contains the `recoveredDraftRow` used by the failing relaunch test.

### React / Next-style web companion
- The web companion is already organized around **reusable Bento primitives and route-level render functions**.
- `renderPeoplePage` uses `Promise.all` to fetch recent people, sync panel, and search results together; preserve this pattern.
- S04 should continue to keep routes on `protectAppRoute` and shared data seams instead of inlining mock-shaped UI data.

## Implementation Implications for S04

1. **Best candidate surfaces for final M002 proof**
   - Mobile: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`
   - Web: `/people`, `/people/[id]`, `/circles`
2. **Best reusable levers for visual refinement**
   - iOS: spacing/radius/tone in `BentoTheme`, card emphasis rules in `BentoCard`, section hierarchy in `BentoSection`
   - web: hero/frame consistency in `BentoShell`, card/list/panel primitives in `bento-primitives.tsx`
3. **Best milestone-close proof anchor**
   - Keep `scripts/verify-s01-live-continuity.sh` in the closeout path, because it is still the highest-confidence executed live proof.
   - Add any new S04 proof commands carefully and verify they actually execute, especially on iOS UI.
4. **Most important non-visual acceptance criterion**
   - The refreshed UI must still project real imported-source diagnostics, ambiguous-match decision state, merged continuity, and sync failure visibility. If these become harder to inspect, S04 fails the milestone’s trust intent even if it looks nicer.

## Sources

- Bento design intent, palette, hierarchy, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Shared iOS Bento tokens and component primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Central mobile M002 trust/review surface and stable accessibility hooks (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`)
- Mobile people recovery/recall and relaunch anchor (`recoveredDraftRow`) (source: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`)
- Mobile sync status/failure visibility surface (source: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Shared web Bento shell/primitives (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`)
- Web people overview/detail/circles routes on existing data/auth seams (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful live continuity proof and structured error behavior (source: `scripts/verify-s01-live-continuity.sh`, `web-companion/src/__tests__/people-live-continuity.test.js`)
- Remaining mobile UI-proof caveat and relaunch failure surface (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`)
- Stable sync UI proof surface (source: `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Existing import/match review UI proof surface with stable identifiers (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`)
