# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports closing **R019**, **R020**, and **R021** at the assembled milestone level. The codebase already contains a meaningful Bento foundation on both iOS and web: shared iOS tokens/components live in `AllMyCircles/Features/Shared/Bento/`, and the web companion already uses a parallel Bento shell/primitives layer in `web-companion/components/` plus tokenized CSS in `web-companion/app/globals.css`. This means S04 should **not** invent a second design system. The right move is to finish the refresh by aligning the touched M002 flows around the existing Bento primitives, closing visual inconsistencies, and proving the assembled end-to-end story across capture, review, recall/detail, sync, and web continuity.

The biggest non-design risk is that milestone proof can still drift into false confidence if it leans on the known fragile `xcodebuild -only-testing` selectors. S01 and S03 both explicitly warn that targeted UI commands may report green with `Executed 0 tests`. For S04, assembled proof should therefore treat `scripts/verify-s01-live-continuity.sh` as the highest-trust integration signal and pair it with either broader truthful UI runs or explicit replacement proof that clearly states what executed. Design work also needs to stay attached to the persisted truth surfaces introduced in S02/S03: imported-source provenance, match-review state, merge outcome summaries, and source continuity should remain inspectable rather than being visually flattened.

## Recommendation

Take a **polish-and-proof** approach rather than a greenfield redesign:

1. **Reuse the existing Bento systems** on iOS and web instead of creating new tokens/components.
2. **Concentrate on the M002 touched flow chain**: capture launcher → imported/review flow → people home recovery/recall → person detail merged/source truth → sync status → web people/circles/detail.
3. **Normalize visual hierarchy and trust signaling** so import trust, match trust, sync attention, and merge continuity feel like one coherent product language.
4. **Close milestone proof with truthful executed verification**, explicitly distinguishing between real executed tests and selector-based commands that may still be false-green.

If time is constrained, prioritize the surfaces that directly prove the milestone vision: `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, and the web companion people/detail/circles routes.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS Bento tokens and surfaces | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift` | Already encodes the milestone palette, spacing, radii, tone system, and reusable card/field/section patterns. |
| Web Bento shell and primitives | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | Already gives the companion a tokenized warm-paper Bento shell, hero framing, pills, panels, list cards, and metric cards. |
| Capture/review trust surfaces | `DraftReviewView.swift` | Already separates import trust from match trust and exposes stable identifiers the milestone proof can rely on. |
| Saved-memory continuity surfaces | `PersonDetailView.swift` and `PeopleOrganizationViewModel.PersonDetailSnapshot` | Already projects merge outcomes, encounter timelines, and source capture summaries into UI-safe truth surfaces. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Most trustworthy executed integration surface in M002 so far; reports mobile/web/smoke phases separately. |

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the owning slice.
  - Research focus: ensure the refresh is visible on real touched flows, uses reusable tokens/components, and does not regress trust surfaces.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must prove the refreshed surfaces still use the real hosted continuity path and do not fall back to seed-only assumptions in milestone proof.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must be careful about proof quality because targeted iOS selectors remain fragile.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and clarify the S03 review-quality/trust work rather than cosmetically obscuring it.

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — canonical Bento direction: warm editorial paper light theme, graphite dark theme, restrained evergreen accent, warm support color, limited blue usage, one hero area per screen, premium calm over flashy gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — source of truth for iOS palette, spacing, radius, and status/confidence tones; already mirrors `DESIGN_DIRECTION.md` closely.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS primitives for cards, sections, confidence badges, and field surfaces; S04 should extend usage before inventing new containers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher with draft resume state and new M002 ingestion entrypoints; likely needs refinement for hierarchy consistency and premium composition, not structural rewrite.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — highest-value M002 mobile surface; already contains distinct sections for identity, encounter context, import trust, match trust, diagnostics, and finalize readiness.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — M001/M002 proof-critical surface because it carries recovery, recall, recent people, and detail navigation; also contains the unstable recovery anchor (`recoveredDraftRow`) implicated in S01 follow-up.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already exposes merge continuity and source captures; key surface for proving S03 + S04 together.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-aligned and should be part of the final premium/continuity story because R010/R019/R020 depend on visible sync state.
- `web-companion/app/globals.css` — tokenized warm-paper Bento CSS already exists, including display/body font choices, accent tokens, card radii, hero styling, and panels; S04 should keep additions within this system.
- `web-companion/components/bento-shell.tsx` — shared web app frame and hero shell; reuse for any new or refined companion routes.
- `web-companion/components/bento-primitives.tsx` — shared pills, panels, timeline, list cards, metric cards, status cards, and section headers; these should remain the default building blocks.
- `web-companion/app/(app)/people/page.tsx` — current Bento people overview already maps recent people, sync state, and search/read-model framing.
- `web-companion/app/(app)/people/[id]/page.tsx` — current Bento detail route already maps merged profile, grouped timeline, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — web circles route already shares the shell/tokens and is part of the visible milestone polish story.

## Constraints

- **Do not create a second Bento system.** iOS and web already have tokenized foundations; S04 should consolidate and extend them.
- **The refresh must stay attached to touched product surfaces**, per `DESIGN_DIRECTION.md`, M002 roadmap, and D032. Screenshot-only polish or isolated mock styling does not satisfy R024.
- **Trust surfaces must remain explicit.** S03 deliberately separated import trust and match trust in `DraftReviewView`; S04 should not collapse them into one generic “confidence” area.
- **Local-first boundaries remain intact.** Design polish cannot assume backend availability and cannot weaken offline-first behavior.
- **Hosted proof remains intentionally narrow.** S01 only truthfully proved the hosted contact/source-capture boundary; S04 should avoid over-claiming broader entity continuity.
- **UI-proof commands are still fragile.** S01 and S03 both record that some `-only-testing` invocations can report `Executed 0 tests`; milestone proof must account for this explicitly.

## Implementation Constraints and Unknowns

- The largest unresolved milestone-quality issue is still the **relaunch recovery UI regression** from `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`. Because `PeopleHomeView` owns the recovery row surface, S04 design changes here must avoid making that area even less stable.
- The current iOS Bento primitives cover cards/sections/field surfaces but not a richer library of list rows, hero stats, or timeline components. S04 may need to extract **small additional primitives**, but should do so by extending the existing shared Bento folder instead of per-screen duplication.
- Web and iOS token systems are visually aligned but live in separate implementations. S04 should preserve conceptual parity rather than attempt risky full cross-platform token unification in one slice.
- Some web copy still describes seams and contracts in a somewhat implementation-explicit way (“read-model seam”, “stable detail seam”). That may be acceptable for now as proof-oriented language, but S04 should decide whether final UX wants those phrases user-facing or reserved for tests/docs.

## Common Pitfalls

- **Over-polishing the shell while leaving core trust moments unchanged** — The slice will miss R024 if it only refines hero cards and spacing but ignores the key M002 interaction points in review, merge continuity, and sync attention.
- **Flattening diagnostics into decorative UI** — Imported-source diagnostics, ambiguity warnings, failure codes, and merge outcomes are part of product trust. Keep them readable and visually secondary-but-present, not hidden.
- **Creating one-off per-screen styling** — Reuse or extend `BentoTheme`, `BentoCard`, `BentoSection`, and the web Bento primitives instead of scattering bespoke colors/radii/spacing.
- **Claiming full verification based on selector-green output** — Any S04 proof plan that depends on `Executed 0 tests` commands should explicitly label them as non-authoritative or replace them with broader truthful execution.
- **Using too many colored pills** — `DESIGN_DIRECTION.md` explicitly warns against this; some existing web pages already use many pills. S04 should ensure pills are informative, not wallpaper.
- **Making circles/tags visually equivalent** — Design direction says circles should feel more important than generic tags. Keep circle identity prominent and support metadata quieter.

## Open Risks

- **R020 may remain only partially retired** if S04 does not either fix or truthfully replace the remaining fragile iOS proof surfaces.
- **The recovery row could regress further** if `PeopleHomeView` styling changes affect accessibility identifiers, navigation affordance, or relaunch discoverability.
- **The web refresh may drift toward proof-demo copy** instead of premium product language if no effort is made to tune user-facing phrasing.
- **Visual parity may remain uneven** if iOS continues to use Bento surfaces on all key flows while web only partially applies the same hierarchy/tone discipline.
- **The existing Bento primitives may be too low-level** for a fully coherent final polish, requiring careful shared extraction rather than ad hoc per-view fixes.

## Skill Discovery

### Installed / already available in this environment

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI / iOS app work | `swiftui` | installed |
| Frontend visual system work | `frontend-design` | installed |
| Component-system work | `building-components` | available |
| Motion / interaction review | `design-motion-principles` | available |
| Tailwind/design-system work | `tailwind-design-system` | available |

### Promising external skills found via `npx skills find` (not installed)

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | promising external skill — install manually if desired |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | promising external skill — install manually if desired |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | promising external skill — install manually if desired |
| Next.js best practices | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | promising external skill — install manually if desired |
| Design systems | `wshobson/agents@tailwind-design-system` | promising external skill — install manually if desired |
| Design systems | `wshobson/agents@design-system-patterns` | promising external skill — install manually if desired |

Install commands if the user wants them later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`
- `npx skills add wshobson/agents@tailwind-design-system`
- `npx skills add wshobson/agents@design-system-patterns`

## Slice-Specific Research Notes

### Best candidate surfaces for S04 implementation

1. **`AllMyCircles/Features/Capture/Views/DraftReviewView.swift`**
   - Most direct R024 + R021 surface.
   - Already contains the milestone’s strongest trust architecture.
   - Should likely receive the most premium hierarchy treatment.

2. **`AllMyCircles/Features/People/Views/PeopleHomeView.swift`**
   - Critical to assembled proof because it bridges recovery, recall, recent people, and detail entry.
   - Also the recovery anchor involved in the S01 relaunch gap.

3. **`AllMyCircles/Features/People/Views/PersonDetailView.swift`**
   - The best place to visibly prove conservative matching, merge continuity, and imported-source truth survived the refresh.

4. **`AllMyCircles/Features/Sync/Views/SyncStatusView.swift`**
   - Important supporting surface because premium UX in this product still needs explicit failure visibility.

5. **`web-companion/app/(app)/people/page.tsx` and `[id]/page.tsx`**
   - Most important web counterparts for the assembled continuity proof.

6. **`web-companion/app/(app)/circles/page.tsx`**
   - Secondary but useful for showing the Bento system is shared across touched companion routes.

### Suggested proof framing for S04

Use a milestone-close proof stack that clearly separates **truthful execution** from **supporting visual verification**:

- **Primary executed proof**
  - `bash scripts/verify-s01-live-continuity.sh`
- **Mobile UI proof**
  - Broad or class-name-based runs that execute real capture/recall/sync UI surfaces, avoiding known false-green selector shapes when possible.
- **Web proof**
  - Existing node-based continuity/read-model tests plus, if needed, local browser verification of the refreshed companion routes.
- **Human/UAT proof**
  - Screenshot or artifact review showing the Bento refresh across the touched mobile/web surfaces and preserved trust cues.

### Concrete things to verify during implementation

- Draft review still shows:
  - import provenance and diagnostics
  - separate match-review section
  - explicit ambiguous guidance
  - finalize CTA reflecting merge/new choice
- People home still shows:
  - `recoveredDraftRow`
  - recall field/filter affordances
  - recent/recall result navigation
- Person detail still shows:
  - merge outcome summary
  - encounter timeline
  - source capture summaries
- Sync status still shows:
  - failure phase/code/summary when present
  - retry affordance
- Web companion still shows:
  - sync panel context
  - people/detail/circles continuity surfaces
  - no regression to seed-only empty-state behavior

## Sources

- M002 roadmap and context (preloaded milestone documents)
- `.gsd/DECISIONS.md` — especially D032, D034, D035, D043–D047
- `.gsd/REQUIREMENTS.md` — R019, R020, R021, R024
- `DESIGN_DIRECTION.md`
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `web-companion/app/globals.css`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `scripts/verify-s01-live-continuity.sh`
- `npx skills find "SwiftUI"`
- `npx skills find "Next.js"`
- `npx skills find "design system"`
