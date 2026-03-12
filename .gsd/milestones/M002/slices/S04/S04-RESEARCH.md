# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019**, **R020**, and **R021**. The codebase is already partially shifted into a Bento system on both iOS and web: mobile has shared `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` primitives, while the web companion has parallel `bento-primitives.tsx`, `bento-shell.tsx`, and matching global CSS tokens. That means S04 should not invent a new design system. The slice should instead finish the refresh by standardizing the touched M002 flows around the existing Bento tokens/components and by producing truthful assembled proof across mobile capture/review/people/sync and web people/circles continuity surfaces.

The biggest product risk is no longer “is there a Bento direction?” but “is the milestone-close proof honest?” S01 left two verification caveats active: the iOS relaunch recovery regression for scanned drafts and the Xcode targeted `-only-testing` discovery quirk that can report success with `Executed 0 tests`. S02 and S03 shipped real product capability and additional UI surface area, but their summaries explicitly say that milestone-close proof must distinguish selector-green from actually executed verification. So S04 research should treat visual refresh and proof assembly as one unit: use the existing Bento components to refresh the exact touched surfaces, and define final verification around proof surfaces that actually execute, especially `scripts/verify-s01-live-continuity.sh` plus carefully chosen mobile/web UI checks that are truthful on this repo.

## Recommendation

Take a **reuse-and-tighten** approach:

1. **Reuse the existing Bento primitives and tokens** on both mobile and web rather than restyling screen-by-screen with custom one-offs.
2. **Refresh only M002-touched user flows**: mobile capture launcher, draft review, people/recovery/recall, person detail, sync status, and the web people/circles companion routes.
3. **Assemble milestone proof around truthful execution surfaces**, not around nominal targeted commands that may 0-run. The research and implementation should explicitly separate “styled correctly” from “proven correctly.”
4. **Lean on the design-direction document as the acceptance filter**: warm paper/light, restrained neutrals, deep evergreen accent, limited warm/support accents, one hero area per screen, and calm content-first hierarchy.

This is the lowest-risk path because the repo already contains a Bento foundation and partial adoption. The slice should finish consistency, remove obvious one-off drift, and document verification boundaries clearly enough that milestone closeout does not repeat the M001/S01 caveat pattern.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the approved palette, spacing, radii, tone system, and card/section/field primitives used by touched mobile surfaces. |
| Shared web Bento shell | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` + `app/globals.css` | Already provides the companion shell, hero, pills, cards, panels, and tokenized CSS needed for S04 web refresh without introducing another styling layer. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | S01/S02/S03 all identify this as the most trustworthy executed integration proof surface for real hosted continuity. |
| Existing trust separation in review UI | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust and match trust; S04 should style and verify that contract, not collapse it. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual target: restrained neutral foundation, deep evergreen accent, warm support color, calm hierarchy, one premium hero area per screen, limited colored pills, and avoidance of flashy gradient-heavy AI visuals.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — source of truth for iOS light/dark palette, spacing, radii, confidence badges, and status tones. Reuse these tokens instead of introducing ad hoc colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical mobile primitives for hero cards, sections, confidence badges, and field surfaces. S04 should extend usage through touched screens rather than cloning similar containers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher with hero + launcher section. Good base for polishing hierarchy, card consistency, and premium feel on all M002 capture entrypoints.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — key S04 mobile proof surface. Already uses Bento sections for identity, encounter context, import trust, match trust, diagnostics, and finalize. The slice should preserve this semantic separation while tightening visual hierarchy.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already follows the Bento pattern with hero, recovery, recall, and recent/results sections. Important because it contains the unstable relaunch recovery row (`recoveredDraftRow`) called out by S01.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already heavily Bento-based and now projects S03’s merge/source continuity truth. This is the primary “assembled milestone truth” detail surface for saved-memory proof.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Bento-styled sync status with failure visibility. This supports R019/R020/R010 closeout because it is the inspectable user-facing continuity diagnostics surface.
- `web-companion/components/bento-shell.tsx` — shared web shell with hero/brand/nav framing. This is the web-side analogue to the premium hero treatment requested by R024.
- `web-companion/components/bento-primitives.tsx` — shared cards/pills/panels/section headers for people and circles routes. Avoid custom route-level styling drift.
- `web-companion/app/globals.css` — tokenized web palette and shell rules mirroring the design doc: warm paper background, evergreen/warm halos, restrained surfaces, display typography, and shared metrics/list/panel styles.
- `web-companion/app/(app)/people/page.tsx` — already treats people overview as a Bento workspace shell and explicitly references the sync/read-model seam. Strong candidate for S04 final web proof.
- `web-companion/app/(app)/circles/page.tsx` — same for circles route; useful as assembled proof that circles share the refreshed shell without bypassing `getCircles`/`getSyncPanel`.
- `scripts/verify-s01-live-continuity.sh` — authoritative integration proof entrypoint for hosted mobile/backend/web continuity and smoke flow.

## Requirements This Slice Must Target

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove the mobile and relevant web surfaces touched by M002 visibly follow the Bento direction, not just contain a few tokens.

### Supporting requirements with slice-close impact
- **R019 — Production-ready backend continuity**
  - S04 does not own the runtime seam, but milestone-close proof must show the refreshed UI still presents real hosted continuity truthfully.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must truthfully assemble final proof and explicitly account for the remaining targeted-selector / relaunch caveats from S01.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S03 validated the behavior. S04 should preserve and visually reinforce the distinct trust surfaces in the refreshed UI.

## Constraints

- **Do not replace the existing Bento system with a new one.** Both mobile and web already have shared tokens/primitives; S04 should consolidate around them.
- **Keep the product local-first.** Refresh work must not assume always-on backend behavior or hide local draft/recovery state.
- **Do not weaken failure visibility.** Sync attention, import diagnostics, and ambiguous-match cues must remain explicit per R010/R019/R021.
- **Use the persisted/projection truth surfaces already established by S03.** Draft match state and person-detail snapshot projections are the trusted boundaries; UI should project them, not invent duplicate client logic.
- **Do not rely on Xcode targeted selectors alone as proof.** S01 and S03 both document that some `-only-testing` invocations can return success with `Executed 0 tests`.
- **S04 proof must call out executed-vs-nonexecuted commands explicitly.** Anything else risks repeating the M001 caveat problem under new wording.

## Common Pitfalls

- **Mistaking partial Bento adoption for completed R024** — Several touched screens already use Bento components, but S04 still needs consistency and milestone-level evidence that the assembled flows feel coherent across mobile and web.
- **Using custom per-screen colors or shapes** — The design system already encodes palette/radius/spacing; ad hoc additions will drift from `DESIGN_DIRECTION.md` quickly.
- **Collapsing import trust and match trust into one generic “review” block** — S03 explicitly separated these surfaces for user trust and stable verification. Preserve that distinction.
- **Optimizing for screenshots instead of reusable components** — The milestone requires a real product refresh, not cosmetic one-off polish.
- **Claiming UI verification from 0-executed commands** — This is a known repo-level issue and must remain explicit in S04 proof planning.
- **Styling over the recovery regression without fixing/acknowledging it** — The unstable relaunch recovery anchor (`recoveredDraftRow`) remains a key blocker to honest R020 closeout.

## Open Risks

- The remaining scanned-draft relaunch regression from S01 may still block a fully clean milestone-close mobile UI proof even if the refreshed UI looks complete.
- The targeted test discovery quirk may force S04 to define a stronger alternative proof contract rather than “fix” all Xcode selector behavior in-slice.
- Web and iOS Bento systems are conceptually aligned but implemented separately; token drift can creep in if S04 modifies one side without checking the other against the design direction.
- Person detail and sync status already look more complete than some capture entry surfaces; the premium feel risk is inconsistency, not lack of primitives.

## Direct Research Findings

### 1. Mobile already has a real Bento token system
`BentoTheme.swift` maps almost exactly to `DESIGN_DIRECTION.md`:
- warm paper light canvas + graphite dark canvas
- restrained evergreen accent
- support blue and warm ochre as secondary/status colors
- semantic `StatusTone` and `FieldConfidence` layers

This means S04 implementation risk is mostly around **coverage and consistency**, not palette selection.

### 2. The key M002 mobile screens are already partially refreshed
The following touched surfaces are already using Bento primitives:
- `CaptureHomeView.swift`
- `DraftReviewView.swift`
- `PeopleHomeView.swift`
- `PersonDetailView.swift`
- `SyncStatusView.swift`
- `CirclesHomeView.swift`

S04 should therefore research/implement around:
- hierarchy consistency
- CTA emphasis consistency
- pill density / visual restraint
- section ordering and scanability
- whether subviews still use older/plain styling inside otherwise-Bento shells

### 3. Web already has a parallel Bento shell
The web companion is not starting from scratch either. `globals.css` plus `bento-shell.tsx` and `bento-primitives.tsx` already implement:
- warm halo background
- restrained cards/panels/pills
- editorial display typography
- shell framing and metrics grids

The likely S04 web work is to ensure people/circles/detail routes all share these primitives consistently and that proof ties them back to the live continuity seam.

### 4. The best assembled milestone proof surfaces are already known
Per S01/S03 forward intelligence:
- `scripts/verify-s01-live-continuity.sh` is the highest-trust integration signal.
- The saved-memory truth surfaces are now `PersonDetailSnapshot.sourceCaptureSummaries` and `.mergeOutcomeSummary`, not raw store introspection.
- The draft-side truth surfaces are persisted `ContactDraft.matchCandidates`, `matchDecision`, and `matchAttentionState`.

S04 proof should use UI/tests/screens that expose these truths rather than inventing fresh inspection methods.

### 5. The biggest unfinished proof risk remains mobile UI execution honesty
S01 explicitly says:
- class-path `-only-testing:AllMyCirclesUITests/Capture/...` can return `Executed 0 tests`
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still red because the relaunch recovery anchor is unstable after restart

S04 cannot safely close R020 without either:
- actually repairing that behavior and proving broad execution, or
- truthfully replacing the old proof claim with stronger executed evidence and an explicit residual caveat

## Implementation Implications for S04

### Mobile
Prioritize the assembled user path, not isolated screens:
1. `CaptureHomeView` → choose source
2. `DraftReviewView` → inspect import trust + match trust + finalize state
3. `PeopleHomeView` → recovery / recall / recent people
4. `PersonDetailView` → merged continuity + source captures
5. `SyncStatusView` → hosted continuity diagnostics

Specific research-driven checks:
- confirm all these use shared Bento primitives instead of bespoke containers
- check if finalize CTA styling is consistently the “one hero action” pattern per screen
- ensure colored pills stay sparse; the design doc explicitly warns against too many colored pills
- verify the recovery surface remains visually and semantically distinct, since it is both a UX and proof-critical anchor

### Web
Prioritize consistency on the routes already wired to shared data seams:
- `app/(app)/people/page.tsx`
- `app/(app)/circles/page.tsx`
- any person detail route that projects merged/source continuity

Specific research-driven checks:
- keep route rendering on `getRecentPeople`, `getSyncPanel`, `getCircles`, `searchPeople`, and related read-model seams
- avoid route-specific styling bypasses of `BentoShell`/`bento-primitives`
- keep sync/failure context explicit in the shell so the premium refresh does not hide operational truth

## Verification / Proof Guidance

Prefer a milestone-close proof stack like this:

1. **Hosted continuity execution**
   - `bash scripts/verify-s01-live-continuity.sh`
   - reason: authoritative, phase-separated, known to execute real tests

2. **Mobile UI proof on actually executed surfaces**
   - broad or class-name commands that are known to execute real UI tests on this repo
   - explicitly record whether each command executed tests or exhibited the selector quirk
   - do not rely on class-path selector syntax without checking output

3. **Web route proof**
   - existing node-based companion tests around people/circles/live continuity
   - if visual/browser verification is added locally, it should supplement, not replace, the executed route/data contract tests

4. **Human-visible Bento proof**
   - capture screenshots or other artifacts for the touched mobile/web surfaces showing consistent Bento hierarchy
   - map each artifact back to an actual M002 flow, not isolated static previews

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Design-forward frontend / UI refresh | `frontend-design` | installed |
| Playwright / browser verification | `playwright-dev` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Bento visual target, palette, typography, and restraint rules (source: `DESIGN_DIRECTION.md`)
- iOS Bento token and tone system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- iOS Bento primitives for cards, sections, badges, and field surfaces (source: `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile capture launcher Bento implementation and recovery hero pattern (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`)
- Mobile draft review trust-surface structure (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`)
- Mobile people/recovery/recall surface and relaunch recovery anchor (source: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`)
- Mobile sync diagnostics surface (source: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web shared Bento shell and primitives (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`)
- Web palette/layout/token implementation (source: `web-companion/app/globals.css`)
- Web people/circles routes and read-model seam usage (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/lib/data/people.js`)
- Most trustworthy continuity proof command and known execution caveats (source: preloaded summaries for M002/S01, S02, and S03)
