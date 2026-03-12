# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019, R020, and R021** at milestone assembly time. The core execution risk is not inventing new product behavior, but proving that the already-shipped S01–S03 behaviors feel coherent, premium, and truthful across the touched mobile and web surfaces. The repo already contains a meaningful Bento foundation on both iOS and web: shared SwiftUI primitives in `AllMyCircles/Features/Shared/Bento/`, Bento-styled mobile surfaces for capture/people/sync/detail, and matching web primitives in `web-companion/components/bento-*`. That means S04 should behave like **system consolidation + proof assembly**, not a broad redesign.

The main delivery gap is proof, not raw styling coverage. Mobile has strong Bento treatment on `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`, and web has Bento shells for people, person detail, and circles. But R020 still carries the known truthful-proof caveat from S01/S03: some targeted `xcodebuild -only-testing` invocations can report success with `Executed 0 tests`, and `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains the known red/reliability surface. S04 therefore needs milestone-close evidence that explicitly distinguishes **real executed proof** from fragile selector-only green output.

## Recommendation

Treat S04 as four tightly coupled workstreams:

1. **Lock the touched-surface set** around already-changed M002 flows: mobile capture launcher/import/review, people recall/detail/recovery, sync status, and web people/detail/circles.
2. **Finish Bento coherence work through shared primitives/tokens**, not screen-by-screen bespoke restyling. Reuse `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface` on iOS and `BentoShell` / `bento-primitives` on web.
3. **Assemble milestone proof around truthful commands that actually execute**, with `scripts/verify-s01-live-continuity.sh` as the most trustworthy integration anchor and broader UI runs used only when they execute real tests.
4. **Write the closeout evidence honestly**: if a selector shape still yields 0 tests, S04 should replace it with a documented truthful command contract rather than pretending the requirement is retired by green-but-empty output.

Primary implementation bias: prefer small refinements to hierarchy, spacing, visual consistency, and verification harnesses over new functionality. The repo is already near the design target; the remaining work is to make the touched system feel intentionally assembled and to produce milestone-proof artifacts that match runtime reality.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium mobile styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the M002 palette, spacing, radius, confidence, and status-tone system from `DESIGN_DIRECTION.md`. |
| Premium review/detail composition | `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView` | These already implement the intended Bento hierarchy and stable accessibility surfaces; S04 should refine and unify them, not replace them. |
| Shared premium web styling | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Web already has reusable layout/status/list/timeline primitives aligned with the mobile Bento direction. |
| Live continuity milestone proof | `scripts/verify-s01-live-continuity.sh` | Most trustworthy executed integration proof in the milestone; runs real mobile/web checks and reports phases separately. |
| Conservatively truthful live web errors | `web-companion/lib/data/live-people.ts` | Already exposes structured `sync.live.*` failure codes and should remain the authoritative read-path failure surface. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction. The implemented Bento palette in code matches the documented warm-paper + evergreen + restrained support/warm accents almost exactly.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS token file for palette, spacing, radius, field confidence, and status tones. S04 should extend this before introducing new one-off colors or spacing values.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical iOS card/section/field-surface primitives. Reuse for any remaining touched mobile surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher with real M002 entrypoints for quick add, email signature, LinkedIn, phone contacts, business card, and event badge. Good base for premium-flow consistency.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — strongest existing M002 truth surface: separate import-trust and match-trust cards, stable identifiers, and premium review hierarchy. S04 should treat this as the anchor surface for R021 + R024 proof.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already Bento-styled recovery/recall/recent-results screen and contains the known relaunch recovery anchor `recoveredDraftRow` used by the still-fragile UI proof.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects merge continuity, encounter history, memberships, and imported source truth via Bento surfaces. Best mobile evidence that S03’s richer truth surfaces have been visually assembled.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled sync health/failure/retry surface, important for demonstrating R010 continuity and support for R019/R020.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the known still-red relaunch test `testFixtureScanReviewRecoversDraftStateAfterRelaunch`; this is the highest-risk mobile proof surface for S04.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — current truthful recall UI surface using `recentPeopleSectionHeader`, `peopleRecallQueryField`, `peopleRecallResultRow_*`, and person-detail anchors.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — current truthful sync UI surface using seeded local-only/healthy/attention states and stable identifiers.
- `web-companion/components/bento-shell.tsx` — shared topbar/app-frame/hero-shell composition for the web companion.
- `web-companion/components/bento-primitives.tsx` — shared web Bento status, metrics, list, pill, panel, and timeline primitives.
- `web-companion/app/(app)/people/page.tsx` — premium people overview already wired to existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams; should remain seam-faithful in S04.
- `web-companion/app/(app)/people/[id]/page.tsx` — premium person detail that keeps merged identity/timeline/source continuity on the existing `getPersonDetail` seam.
- `web-companion/app/(app)/circles/page.tsx` — Bento circles route already aligned visually with people routes; likely part of assembled milestone proof because circles are user-visible in the touched workspace shell.
- `web-companion/lib/data/people.ts` — seed/live runtime switch and stable companion read-model contract. S04 should preserve this seam and verify styled routes still read through it.
- `web-companion/lib/data/live-people.ts` — structured live continuity adapter and authoritative failure/error semantics for web hosted proof.
- `scripts/verify-s01-live-continuity.sh` — best existing integrated proof command; S04 should reuse or wrap it instead of inventing an entirely separate fragile proof path.

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research implication: identify exactly which mobile and web surfaces were touched by S02/S03 and ensure they share one coherent token/component language rather than drifting into per-screen variations.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports milestone-close proof that the refreshed surfaces still exercise the real hosted continuity path where supported.
  - Research implication: do not let styling changes bypass `LiveSyncBackendClient`, `getLiveCompanionSnapshot`, or the current sync/read-model seams.

- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports final proof assembly and is where the milestone must either retire or truthfully replace the remaining S01 caveat.
  - Research implication: plan around real executed test commands, not just targeted selectors that may yield `Executed 0 tests`.

- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must present the review surfaces as an intentionally assembled premium system.
  - Research implication: the key proof surface is `DraftReviewView` plus saved detail projections, not raw store internals.

## Constraints

- The product must remain **local-first**; S04 cannot assume hosted backend availability for basic capture or for UI composition.
- The proven hosted continuity boundary is still intentionally narrow: **contact/source-capture continuity**, not arbitrary full-entity hosted parity.
- The web companion must stay on the **existing session + read-model seams** (`protectAppRoute`, `getRecentPeople`, `getCircles`, `getSyncPanel`, `getPersonDetail`, `searchPeople`) rather than introducing styling-only data bypasses.
- Mobile UI proof is constrained by the existing Xcode selector/discovery quirk: some `-only-testing` invocations can still report **0 executed tests**.
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still the known fragile/red relaunch surface tied to the recovery row in `PeopleHomeView`.
- The design direction explicitly forbids loud AI aesthetics: no neon-green-first brand experience, no gradient-heavy wallpapering, no excessive colored pills, and no toy-like card styling.
- iOS touched surfaces should continue using semantic SwiftUI patterns and existing accessibility identifiers because those identifiers are already part of the proof surface.

## Common Pitfalls

- **Mistaking “already Bento-ish” for “done”** — Several screens already use Bento tokens, but premium coherence depends on shared hierarchy, density, and restraint across the entire touched flow. Audit hero-card usage, pill frequency, and section rhythm instead of only checking for token presence.
- **Breaking UI proof while polishing visuals** — `CaptureReviewFlowUITests`, `ContextualRecallUITests`, and `AccountSyncStatusUITests` depend on current identifiers and navigation structure. Visual changes should preserve these hooks or replace them deliberately with updated tests.
- **Treating 0-executed `xcodebuild` runs as evidence** — S04 closeout must explicitly differentiate empty-success selector runs from commands that executed real tests.
- **Adding web styling that bypasses existing seams** — The web pages already read through stable data adapters. New visual proof should preserve those seams so R019 support remains real.
- **Collapsing trust surfaces together** — S03 intentionally separated import trust from match trust in `DraftReviewView`. S04 should not visually merge them into a single generic “AI confidence” block.
- **Restyling untouched forms ad hoc** — `QuickAddView`, `EmailSignatureImportView`, `LinkedInImportView`, and `PhoneContactImportView` still use more standard `Form` layouts; if S04 refreshes them, it should do so through Bento primitives and shared composition, not per-view bespoke styling.

## Open Risks

- The biggest milestone-close risk remains **proof credibility**, not implementation mechanics. If S04 ships visually strong surfaces but still relies on selector paths that execute 0 tests, R020 support remains caveated.
- The unresolved relaunch recovery issue could block a clean assembled mobile proof if the People recovery anchor is still not stably surfaced after restart.
- The mobile and web Bento systems are conceptually aligned but not obviously token-shared across platforms; visual drift can still happen in spacing, emphasis density, and tone mapping.
- Some touched import entry screens (`QuickAddView`, `EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`) are less premium than the downstream review/detail surfaces; if left unchanged, the milestone may feel uneven even if the main screens are polished.
- Web proof currently appears more seam-faithful than browser-visual. If the milestone needs “assembled premium proof,” screenshots/manual verification may still be needed in addition to node-based route tests.

## Skill Discovery

Directly relevant technologies for this slice:
- SwiftUI / iOS UI composition
- Next.js App Router web companion
- Hosted Postgres/backend continuity seam (repo context strongly suggests Supabase-style runtime patterns, though S04 should stay seam-focused rather than backend-expansion-focused)

Installed skills already available in this environment:
- `frontend-design` — available, directly relevant for premium UI refinement across web/mobile touched surfaces.
- `swiftui` — available, directly relevant for SwiftUI screen/system refinement.
- `vercel-react-best-practices` — available, relevant for Next.js/React route-level refinement and keeping App Router surfaces disciplined.

Promising external skills found but **not installed**:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Supabase / Postgres patterns | `supabase/agent-skills@supabase-postgres-best-practices` | available via `npx skills add supabase/agent-skills@supabase-postgres-best-practices` |

## Slice-Specific Research Notes

### What appears already done for R024
- The mobile token system in `BentoTheme.swift` is already closely aligned to `DESIGN_DIRECTION.md`.
- The most important touched mobile surfaces already render as Bento compositions: capture home, draft review, people home, person detail, sync status, circles home.
- The web companion already has a shared Bento shell and premium route layouts for people, person detail, and circles.

### What still looks like likely S04 work
- Unify the less-refreshed mobile entry forms (`QuickAddView`, `EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`) with the stronger Bento system used by downstream screens.
- Verify whether `PeopleHomeView` recovery affordance is visually and behaviorally stable enough to support the relaunch proof case.
- Add or document a milestone-level proof command that combines:
  - truthful hosted continuity verification,
  - real mobile UI proof for recall/sync/capture surfaces,
  - and possibly web route proof / local visual verification.
- Close the gap between “Bento components exist” and “assembled milestone proof exists” by identifying one real end-to-end scenario spanning:
  - import or scan,
  - review with trust cues,
  - save/merge or keep separate,
  - sync continuity,
  - web read-model visibility.

### High-signal proof surfaces for S04
- `DraftReviewView` — best evidence for R021 + R024 on mobile.
- `PersonDetailView` — best evidence that saved merge/source truth remains visible and premium.
- `SyncStatusView` — best evidence that R010/R019 support remains inspectable under Bento styling.
- `scripts/verify-s01-live-continuity.sh` — best evidence that milestone assembly still exercises the real hosted continuity seam.
- `ContextualRecallUITests.swift` and `AccountSyncStatusUITests.swift` — best current mobile UI proof surfaces that appear stable and truthfully keyed to current identifiers.
- `CaptureReviewFlowUITests.swift` — highest-value but highest-risk proof surface because of the unresolved relaunch scenario.

## Sources

- Design direction, palette rules, and component constraints (source: `DESIGN_DIRECTION.md`)
- Mobile Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched M002 surfaces and proof identifiers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Mobile UI proof status and current relaunch risk (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Web Bento shell/primitives and route composition (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Web continuity/runtime seam and structured live error semantics (source: `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`)
- Existing truthful milestone continuity proof command (source: `scripts/verify-s01-live-continuity.sh`)
- Skill-discovery results for SwiftUI, Next.js, and Supabase (source: `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Supabase"`)
