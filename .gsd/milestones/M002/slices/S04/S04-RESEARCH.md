# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** and supports milestone-close proof for **R019**, **R020**, and the already-validated **R021** surfaces it visually refreshes. The codebase is no longer starting from zero on Bento: both iOS and web already have real Bento primitives, shared tokens, and multiple touched surfaces migrated. The real S04 work is therefore not “invent Bento,” but **finish the refresh coherently across the assembled M002 flows and produce truthful integrated proof that uses the real seams established in S01–S03**.

The strongest execution path is to treat S04 as a **design-system consolidation + proof assembly slice**, not a broad redesign. On iOS, the core touched surfaces already using `BentoTheme` are `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`. On web, the companion already has a Bento shell and primitives across `/people`, `/people/[id]`, and `/circles`, backed by tokenized CSS in `web-companion/app/globals.css`. Research indicates the main remaining risk is not missing styling primitives, but **incomplete flow coverage, duplication of component patterns, and milestone proof getting weakened by the still-fragile targeted Xcode UI selector behavior**.

## Recommendation

Take S04 in two coordinated tracks:

1. **Finish Bento coverage only on the actual M002 flow surfaces**
   - iOS: prioritize import entry screens (`EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`) and any remaining touched states around recovery, ambiguous review, sync attention, and saved detail continuity.
   - web: keep using the existing `BentoAppFrame`, `BentoShell`, and `bento-primitives`, but verify that people overview, person detail, and circles remain visually and structurally aligned with the same token system instead of drifting page-by-page.

2. **Close S04 with truthful assembled proof, not selector optimism**
   - Reuse `scripts/verify-s01-live-continuity.sh` as the authoritative live integration spine for R019.
   - Use the already-executing S02/S03 mobile UI suites (`AdditionalIngestionSourcesUITests`) as a major proof surface because they exercise real M002 flows and actually run.
   - Treat older targeted `-only-testing` selectors cautiously because S01/S03 explicitly document that some green runs can still report `Executed 0 tests`.
   - If milestone-close proof needs broader UI coverage, prefer class-name or broader suite invocations that are known to execute real tests rather than the fragile class-path form.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Tokens, status tones, confidence tones, field surfaces, spacing, and radii already encode the milestone’s visual language. |
| Shared web Bento shell/layout | `web-companion/components/bento-shell.tsx` | Already provides a common top bar, hero treatment, and route-level frame for companion pages. |
| Shared web Bento content primitives | `web-companion/components/bento-primitives.tsx` | Avoids page-local card/pill/panel drift and keeps hierarchy consistent. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | It is the most trustworthy executed cross-surface continuity proof in milestone context. |
| Saved-memory truth surfaces for review/merge outcomes | `PeopleOrganizationViewModel.PersonDetailSnapshot` projections rendered by `PersonDetailView` and web detail pages | S03 established these as the inspectable truth surface; S04 should style and verify them, not bypass them. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento token surface. Colors closely match `DESIGN_DIRECTION.md` and already encode light/dark palettes, semantic tones, spacing, and radii.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS primitives for hero cards, sections, confidence badges, and field surfaces. Use these instead of introducing new one-off card styles.
- `DESIGN_DIRECTION.md` — authoritative visual philosophy: restrained neutral base, warm editorial light theme, graphite/dark emerald dark theme, one hero area per screen, color as emphasis rather than wallpaper.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already embodies the best S04 mobile pattern: hero card, clearly separated trust surfaces (“Import trust” vs “Match trust”), diagnostics section, and a distinct finalize card.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — shows how recovery, recall, recent people, and empty/result states can live under one Bento hierarchy with stable accessibility anchors.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already exposes merge continuity and source continuity through Bento sections and stable identifiers; this is a key M002 proof surface.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — established pattern for a calm, premium “attention state” instead of an alarmist failure page.
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift` — still uses plain `Form` + `Section`; functionally correct but visually under-rotated relative to the rest of the refreshed M002 surfaces.
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` — same gap as above; important because it is one of the headline new M002 entrypoints.
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` — also still plain-form oriented; likely the clearest remaining mobile Bento refresh opportunity inside scope.
- `web-companion/app/globals.css` — canonical web token source. It mirrors the design direction with warm light surfaces, restrained dark mode, typography split between display/body, soft halos, hero cards, and semantic pill tones.
- `web-companion/components/bento-shell.tsx` — the route shell is already App Router-friendly and keeps structural layout in shared components.
- `web-companion/components/bento-primitives.tsx` — shared cards, pills, panels, timelines, and section headers. New web Bento work should extend here rather than page-local class invention.
- `web-companion/app/(app)/people/page.tsx` — assembled companion overview for continuity, search, retry state, and navigation to detail/circles.
- `web-companion/app/(app)/people/[id]/page.tsx` — projects merged profile, timeline continuity, source continuity, and circle presence through shared Bento primitives.
- `web-companion/app/(app)/circles/page.tsx` — confirms circles already share the same shell/tokens and should be treated as part of S04’s assembled coherence proof.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — contract test for companion continuity surfaces; important proof support for the assembled milestone story.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest currently executing mobile UI proof for M002-specific flows including import review and ambiguous matching.

## Requirements Focus

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owning slice.
  - Research conclusion: R024 should be interpreted as **coherent cross-surface adoption on touched flows**, not universal whole-app restyling.

### Supporting / proof-adjacent
- **R019 — Production-ready backend continuity**
  - S04 supports this by proving the refreshed surfaces still ride the real hosted continuity seam and do not regress back to seed-only assumptions.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must be honest about the remaining selector/discovery fragility documented in S01/S03.
  - If S04 claims milestone-close proof, it should distinguish between **real executed suites** and **selector shapes that can false-green**.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03.
  - S04 should preserve and amplify these trust surfaces visually, especially the separation between import trust and match trust.

## Constraints

- **Do not broaden scope beyond touched M002 surfaces.** `DESIGN_DIRECTION.md` and D032 make Bento an M002 requirement, but only for surfaces actually touched in this milestone.
- **Local-first remains non-negotiable.** UI polish must not introduce UX assumptions that require backend availability before capture becomes useful.
- **Reuse the S03 truth surfaces.** Review and detail UIs must keep using persisted draft match state and projected detail snapshots rather than inventing presentation-only logic.
- **Do not weaken failure visibility.** R010 remains validated and must stay visible through any visual refresh, especially on sync and ambiguous-match states.
- **Be careful with UI verification claims.** S01 and S03 explicitly note that some `xcodebuild -only-testing` invocations can report success with `Executed 0 tests`.
- **Web companion is App Router-based.** Layout structure should stay in shared route/layout components and server-rendered page components where possible, consistent with Next.js App Router guidance.

## Common Pitfalls

- **Restyling plain forms ad hoc** — The three import entry views are still plain `Form`-based. Avoid solving each one independently with custom styles; instead bring them into the same Bento card/section vocabulary used elsewhere.
- **Collapsing trust surfaces together** — S03 deliberately separated import trust and match trust. Do not merge those into a single “confidence” blob during visual polish.
- **Over-coloring the experience** — `DESIGN_DIRECTION.md` explicitly warns against loud gradients, neon green dominance, too many colored pills, and toy-like over-rounding.
- **Using page-local web styles instead of token primitives** — the web companion already has a usable token system in `globals.css` and shared Bento primitives; page-specific styling drift will erode the milestone’s coherence.
- **Claiming R020 closure from false-green targeted selectors** — if a command reports green with zero execution, it is not truthful proof.
- **Breaking stable accessibility identifiers while polishing** — the mobile UI tests rely on identifiers like `draftFinalizeButton`, `draftMatchKeepSeparateAction`, `syncStatusBadge`, `recoveredDraftRow`, and `peopleRecallQueryField`.

## Open Risks

- **Remaining mobile proof caveat may survive into S04.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` was still red in S01’s summary, and the selector-discovery quirk remains unresolved in S03.
- **Import entry screens are visually behind the rest of the milestone.** If left unchanged, the milestone could feel partially refreshed instead of assembled.
- **Web/mobile Bento may diverge subtly.** Both stacks have token systems, but they are independently implemented; spacing, emphasis levels, and pill semantics can drift if changes are not deliberate.
- **The milestone could over-claim “assembled proof.”** The most truthful closeout will likely combine live continuity script output, executing UI suites, and selective web contract tests rather than pretending one perfect full-suite command exists.

## Verification and Proof Implications

### Highest-signal existing proof surfaces
- `bash scripts/verify-s01-live-continuity.sh` — best current cross-surface proof for R019 support.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — best current real-executing mobile UI proof for M002 flows.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — best companion contract proof that continuity/search/detail/circle surfaces still align.
- `web-companion/src/__tests__/people-live-continuity.test.js` — best live continuity failure/success proof on web adapter seams.

### Proof gaps S04 should explicitly account for
- Older targeted iOS suite selectors can still false-green with `Executed 0 tests`.
- The capture relaunch recovery regression from S01 may still need either repair or explicit milestone-close caveating/replacement proof.
- Visual refresh proof should not rely only on screenshots; it should cite the shipped shared token/component wiring plus executable route/test surfaces.

## Skill Discovery

Directly relevant core technologies for this slice are SwiftUI (mobile refreshed surfaces), Next.js App Router (web companion refreshed surfaces), and Playwright/test automation patterns only insofar as UI proof conventions may matter. Existing installed skills already cover the most important areas.

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Web UI design / premium interface work | `frontend-design` | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available, not installed |
| Next.js App Router | `wsimmonds/claude-nextjs-skills@nextjs-app-router-fundamentals` | available, not installed |
| Playwright verification patterns | `playwright-dev` | installed |
| Playwright testing best practices | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available, not installed |
| SwiftUI advanced patterns | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available, not installed |
| SwiftUI advanced patterns | `twostraws/swiftui-agent-skill@swiftui-pro` | available, not installed |

### Suggested install commands the user could choose later
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`

## Relevant External Guidance

### Next.js App Router
Research from Context7 confirms that App Router route structure should keep **layout composition in shared `layout.tsx`/route-segment layouts** and that structural rendering can stay in server components while interactive logic is split as needed. That aligns with the current web companion shape using `app/layout.tsx`, shared `BentoAppFrame`, and route pages under `app/(app)/...`.

### Testing guidance
Context7 also confirms React Testing Library/Jest-style page/component testing is a normal App Router proof surface. That matches this repo’s reality better than pretending browser E2E is the only truthful proof mode.

## Implementation Notes for S04

1. **Start with the visually weakest touched screens**
   - `EmailSignatureImportView.swift`
   - `LinkedInImportView.swift`
   - `PhoneContactImportView.swift`
   These are functional but visually inconsistent with the already-refreshed review/home/detail/sync surfaces.

2. **Keep iOS Bento expansion primitive-led**
   - Use `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoTheme`.
   - If a missing primitive is discovered, add it centrally under `Features/Shared/Bento/` instead of duplicating screen-local styling.

3. **Preserve all accessibility/test identifiers during refactors**
   - UI proof depends on them.
   - If structure changes, identifiers should move with the semantic element rather than disappear.

4. **Keep web changes inside existing token/primitives architecture**
   - Prefer extending `bento-primitives.tsx` or `globals.css` tokens/utilities.
   - Avoid introducing a second visual language or page-only styling islands.

5. **Assembled proof should be layered**
   - live continuity script
   - executing M002 mobile UI suite(s)
   - web companion continuity contract(s)
   - optionally browser verification for local visual spot-checking if a local app server is running

## Sources

- Bento tokens, spacing, status tones, and confidence surfaces already exist in iOS shared components (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- The authoritative visual direction emphasizes restrained, premium, calm Bento styling rather than loud AI aesthetics (source: `DESIGN_DIRECTION.md`)
- Core refreshed iOS M002 surfaces already use Bento patterns for review, people, detail, and sync (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Import entry screens remain comparatively plain and are likely the largest remaining mobile visual inconsistency (source: `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift`, `LinkedInImportView.swift`, `PhoneContactImportView.swift`)
- Web companion already has shared Bento shell, primitives, and tokenized global CSS across people/detail/circles pages (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- The best current milestone-proof spine is the live continuity script plus executing M002 UI/contract suites, not fragile targeted selectors alone (source: `scripts/verify-s01-live-continuity.sh`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, S01/S03 summaries from preloaded context)
- Next.js App Router guidance supports shared layouts and component tests as truthful structural/testing surfaces (source: Context7 `/vercel/next.js`, query: “App Router layouts server components styling colocated components and testing guidance for route pages”)
