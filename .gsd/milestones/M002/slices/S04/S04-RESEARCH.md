# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024** and materially supports **R019** and **R020** by turning the already-shipped S01–S03 runtime and trust surfaces into a coherent, premium, cross-surface proof story. The repo is in a favorable position for this slice: both iOS and web already have a shared Bento vocabulary in code, the touched mobile screens are mostly restyled, and the web companion already uses Bento shell/primitives on people, person-detail, and circles routes. That means S04 should not invent a new visual system; it should consolidate, harden, and truthfully verify the one that already exists.

The main slice risk is **not raw implementation effort** but proof credibility. S01 and S03 explicitly record that targeted `xcodebuild -only-testing` can still false-green with `Executed 0 tests`, and one broad mobile UI regression remains around relaunched scan-draft recovery. So S04 research should bias toward: (1) reusing the current durable proof surfaces that actually execute, (2) styling only on top of already-proven store/view-model seams, and (3) making milestone-close evidence explicit about which mobile/web surfaces are premium-refreshed versus which proof gaps still need replacement or truthful caveating.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Scope should focus on mobile capture/review/people/detail/sync surfaces touched by S02/S03 plus the relevant web companion routes already on the live continuity seam.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Primary owner was S01; S04 supports milestone-close assembled proof.
  - Research focus: ensure refreshed surfaces continue reading the real/live seam truthfully and do not introduce seed-only visual shortcuts.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Primary owner was S01; S04 supports final truthful proof strategy.
  - Research focus: use executed proof surfaces, not selector-only green outputs, and explicitly account for the remaining relaunch regression / selector quirk.

## Recommendation

Take a **consolidate-and-prove** approach:

1. **Treat the current Bento tokens/primitives as the canonical system** across SwiftUI and web.
2. **Finish the refresh on the already-touched M002 flows only**: Capture home, Draft review, People home/recovery/recall, Person detail, Sync status, and web people/person/circles routes.
3. **Avoid structural rewrites of data/view-model seams**. S03 established the truthful authority boundaries: persisted draft match state plus projected person-detail snapshots should remain the content sources.
4. **Close proof with executed surfaces first**:
   - `scripts/verify-s01-live-continuity.sh` for live continuity
   - broad / known-good mobile UI commands that actually execute tests
   - web companion node tests that exercise read-model continuity contracts
5. **If the broad relaunch regression remains**, do not hide it. Either fix it as part of S04 or replace it with stronger, truthful integrated proof and record the change explicitly.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento styling tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `web-companion/app/globals.css` | Both already encode the same palette/direction from `DESIGN_DIRECTION.md`; duplicating new token systems would fragment the milestone proof. |
| Reusable card/section chrome on iOS | `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge` | The M002 touchpoints already depend on these; extending them is cheaper and more consistent than bespoke per-screen styling. |
| Reusable companion shell on web | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` | People, person detail, and circles routes already compose through this shell; keep the same hierarchy rather than ad hoc route-level UI. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | This is still the most trustworthy executed integration proof because it reports mobile/web/smoke phases separately. |
| Truth surfaces for match/review/detail | `ContactDraft` persisted match state + `PeopleOrganizationViewModel.PersonDetailSnapshot` projections | S03 explicitly established these as the authoritative inspection surfaces; S04 should style/verify them, not re-derive or bypass them. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — Canonical SwiftUI Bento palette, spacing, radius, confidence, and status-tone system. It already matches `DESIGN_DIRECTION.md` closely, including the warm paper light theme and graphite/emerald dark theme.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — Shared SwiftUI primitives for hero cards, sections, pills/badges, and field surfaces. Reuse this layer for any additional premium polish before touching screen-specific code.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — Good model for Bento launcher hierarchy: one hero card, one primary entry card, compact secondary cards, and stable accessibility IDs. Strong candidate for minor polish only, not redesign.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — Highest-value S04 mobile surface. Already separates identity, encounter, import trust, match trust, diagnostics, and finalize readiness into Bento sections with stable identifiers like `draftSourceGuidanceText` and `draftMatchSectionTitle`.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Important assembly screen because it combines recovery, recall, recent people, and saved detail navigation. It also contains the recovery row (`recoveredDraftRow`) tied to the S01 relaunch regression.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — Strong S03 truth surface for merged history, circles, encounter timeline, and source continuity. Ideal for S04 proof because it visibly reflects merged/source behavior without needing store introspection.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Already Bento-styled and tied to durable sync diagnostics (`syncStatusBadge`, failure phase/code, retry CTA). Use as the mobile failure-visibility proof surface supporting R019/R020.
- `web-companion/components/bento-shell.tsx` — Shared web app frame with brand/topbar/navigation and Bento hero shell. This is the correct extension point for global companion polish.
- `web-companion/components/bento-primitives.tsx` — Shared web section/card/pill/panel/timeline building blocks. Prefer enriching these over route-local markup.
- `web-companion/app/globals.css` — Web token layer already mirrors the design doc and SwiftUI palette. Any S04 visual tightening should happen here before route-specific CSS changes.
- `web-companion/app/(app)/people/page.tsx` — Companion overview route already frames live continuity, recency, search, and retry state inside the Bento shell.
- `web-companion/app/(app)/people/[id]/page.tsx` — Companion detail route already proves merged profile/timeline/source continuity through the existing read-model seam.
- `web-companion/app/(app)/circles/page.tsx` — Companion circles route already shares the Bento shell and explicitly references preserved seam behavior.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — Best currently green mobile UI proof for imported-source + ambiguous-match review surfaces.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — Contains the remaining relaunch regression (`testFixtureScanReviewRecoversDraftStateAfterRelaunch`) and should be treated as a milestone proof risk, not a solved asset.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — Mobile recall proof surface, but note the broader S01/S03 warning about targeted selector commands sometimes reporting 0 executed tests.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — Mobile sync visibility proof surface with explicit healthy/local-only/attention-needed states.
- `web-companion/src/__tests__/people-live-continuity.test.js` — Trustworthy structured live continuity success/failure proof for the web seam.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — Companion continuity contract for authenticated synced people/search/detail/failure diagnostics.

## Constraints

- **Do not broaden the runtime boundary.** S01 only truthfully proved a hosted boundary centered on contacts/source captures plus matching live reads. S04 should present that boundary well, not imply full hosted coverage for circles/events/encounters beyond what is actually proven.
- **Local-first behavior remains mandatory.** The milestone context explicitly says backend availability cannot become a prerequisite for first useful capture.
- **Do not bypass S03 authority boundaries.** Matching/finalize logic remains store-owned; UI is a projection and decision surface.
- **Proof must remain truthful about execution.** S01/S03 both record that some `-only-testing` invocations may succeed with `Executed 0 tests`. S04 verification must distinguish executed tests from false-green selector output.
- **Design work must stay attached to real product surfaces and reusable components.** `DESIGN_DIRECTION.md` explicitly rejects screenshot-only polish and loud, gradient-heavy novelty.
- **Accessibility identifiers are part of the proof surface.** Existing UI tests depend on identifiers like `recoveredDraftRow`, `syncStatusBadge`, `draftMatchSectionTitle`, and `personDetailSourceCaptureRow_*`; visual work should preserve them.

## Common Pitfalls

- **Over-restyling already-good screens** — The mobile and web Bento direction is already largely present. Avoid spending S04 on cosmetic churn; focus on consistency gaps, hierarchy, and premium-feel tightening across the assembled flow.
- **Breaking UI-test anchors during visual cleanup** — Many screens encode stable accessibility IDs directly in the view layer. Preserve these while refactoring reusable chrome.
- **Claiming “full-surface proof” from targeted xcodebuild selectors** — S01 and S03 explicitly warn that some targeted commands can report success with 0 executed tests. Verify execution counts or rely on broader commands/scripts that actually run.
- **Masking the relaunch regression behind new polish** — The unfinished scan-draft recovery path is a real risk because it is tied to People recovery UI, one of the assembled milestone surfaces.
- **Creating drift between SwiftUI and web tokens** — The palette is already mirrored well. S04 should update both in lockstep if token values or semantic names evolve.
- **Turning Bento into “more pills everywhere”** — `DESIGN_DIRECTION.md` warns against too many colored pills and toy-like cards. Premium feel should come from composition, spacing, restraint, and one strong hero area per screen.

## Key Unknowns / Research Findings

### 1. The Bento refresh is already partially shipped
This slice is not greenfield design work. The codebase already contains:
- shared SwiftUI Bento primitives
- shared web Bento shell/primitives
- Bento-applied mobile screens: Capture, Draft Review, People, Person Detail, Sync, Circles
- Bento-applied web routes: people overview, person detail, circles

Implication: S04 should likely be framed as **system refinement + milestone proof assembly**, not “introduce Bento from scratch.”

### 2. The strongest mobile proof surfaces are the touched M002 flows
The highest-signal screens for S04 acceptance are:
- `CaptureHomeView`
- `DraftReviewView`
- `PeopleHomeView`
- `PersonDetailView`
- `SyncStatusView`

These are exactly where S02/S03 introduced the new source, trust, and merge behavior that R024 needs to make feel premium.

### 3. The strongest web proof surfaces are read-model and continuity views, not generic landing UI
The companion routes already embody the milestone assembly story:
- people overview shows recent people, search, and retry state
- person detail shows merged history and source continuity
- circles page shows shared shell and retry context

So S04 web work should preserve and sharpen this read-model continuity narrative instead of adding unrelated workspace UI.

### 4. Motion is currently minimal
The available code inspected here shows strong static hierarchy and styling, but little obvious motion choreography on either SwiftUI or web. That is consistent with the design direction, but S04 could still add restrained polish through:
- subtle appear/transition staging for hero cards and lists
- consistent button/hover/focus transitions on web
- tasteful state-change animation for match/failure/recovery cards

Any motion should stay in the Jakub/Emil range: purposeful, restrained, production-grade.

## Verification and Proof Strategy Research

### What is trustworthy today
- `bash scripts/verify-s01-live-continuity.sh`
  - Most trustworthy integrated proof because it executes real mobile/web continuity phases separately.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Trustworthy for import entrypoints, trust surfaces, ambiguous match UI, and finalize blocking.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - Trustworthy for sync visibility states.
- `web-companion/src/__tests__/people-live-continuity.test.js`
  - Trustworthy for structured live web success/failure behavior.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - Trustworthy for authenticated companion continuity contract.

### What remains risky
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`
  - Still recorded as failing in S01 summary; directly impacts milestone-close proof credibility.
- Targeted `xcodebuild -only-testing` selector shape
  - Still known to sometimes produce `Executed 0 tests` even when commands appear green.

### Recommended S04 closeout verification mix
Use a combination of:
1. `bash scripts/verify-s01-live-continuity.sh`
2. a broad mobile UI command that actually executes the relevant suites for capture/people/sync
3. explicit mention of whether the relaunch regression is fixed or replaced by a stronger truthful proof boundary
4. web node tests for companion continuity/detail routes
5. if UI/browser screenshots are used for human proof, treat them as **supporting evidence**, not the only verification

## Implementation Constraints for S04

### Mobile
- Prefer modifying `BentoCard`, `BentoSection`, `BentoFieldSurface`, and small supporting primitives first.
- Preserve existing accessibility identifiers on all touched flows.
- Keep one hero area per screen; do not saturate all cards with emphasis gradients.
- The People recovery row is both a UX and proof-critical surface because of the relaunch issue.
- The Draft Review screen should remain clearly segmented into:
  - identity
  - encounter context
  - import trust
  - match trust
  - diagnostics
  - finalize readiness

### Web
- Keep route composition on `BentoShell` and `bento-primitives`.
- `globals.css` is the right place for token/interaction refinements.
- Preserve current route seams (`protectAppRoute`, `getRecentPeople`, `getPersonDetail`, `getSyncPanel`, `getCircles`) and do not create style-only fake data paths.
- If adding richer visual emphasis, keep semantic mapping to retry/continuity state intact.

## Open Risks

- **R020 may still block clean milestone closeout** if the capture relaunch test remains red and no stronger truthful replacement proof is defined.
- **Visual inconsistency risk**: although Bento is broadly present, some screens may still feel like “same tokens, different hierarchy” rather than one assembled system.
- **False confidence risk**: because the UI-test selector/discovery quirk still exists, S04 could accidentally report broader proof than actually executed.
- **Cross-surface drift risk**: SwiftUI and web currently share palette intent but not a formally shared source of truth; small changes can desynchronize them.
- **Over-polish risk**: adding too much color, motion, or decoration would violate `DESIGN_DIRECTION.md` and make the product feel less premium, not more.

## Skill Discovery

Installed and directly relevant skills from `<available_skills>`:
- **frontend-design** — available; relevant for premium UI refinement across web surfaces and overall visual direction.
- **design-motion-principles** — available at `/Users/solvely/.agents/skills/design-motion-principles/SKILL.md`; relevant if S04 adds or audits motion polish.
- **swiftui** — available; relevant to the iOS Bento surface work.
- **vercel-react-best-practices** — available; relevant to React/Next-style companion route cleanup/performance if needed.

Additional promising skills discovered via `npx skills find` (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | Found, not installed — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | Found, not installed — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js / App Router | `wshobson/agents@nextjs-app-router-patterns` | Found, not installed — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | Found, not installed — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Suggested Slice Focus Areas

1. **Tighten shared Bento primitives**
   - Improve consistency of hero emphasis, field density, and section rhythm on both mobile and web.
2. **Polish the assembled mobile journey**
   - Capture home → import/review → people recovery/recall → person detail → sync status.
3. **Polish the assembled companion journey**
   - people overview → person detail → circles with consistent shell and retry/read-model hierarchy.
4. **Retire or truthfully replace the remaining proof caveat**
   - especially the relaunch recovery path and selector-based false green risk.
5. **Produce milestone-close evidence that connects design + real continuity + trust surfaces**
   - not isolated screenshots or isolated tests.

## Sources

- Active requirement ownership/support from the preloaded milestone roadmap, context, and requirements.
- Bento visual direction and palette/token guidance from `DESIGN_DIRECTION.md`.
- Existing SwiftUI Bento tokens and primitives from:
  - `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
  - `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- Touched mobile M002 surfaces from:
  - `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
  - `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
  - `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
  - `AllMyCircles/Features/People/Views/PersonDetailView.swift`
  - `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- Existing web Bento shell/primitives and M002 companion routes from:
  - `web-companion/components/bento-shell.tsx`
  - `web-companion/components/bento-primitives.tsx`
  - `web-companion/app/globals.css`
  - `web-companion/app/(app)/people/page.tsx`
  - `web-companion/app/(app)/people/[id]/page.tsx`
  - `web-companion/app/(app)/circles/page.tsx`
- Verification/proof constraints from:
  - `scripts/verify-s01-live-continuity.sh`
  - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - `web-companion/src/__tests__/people-live-continuity.test.js`
  - `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
