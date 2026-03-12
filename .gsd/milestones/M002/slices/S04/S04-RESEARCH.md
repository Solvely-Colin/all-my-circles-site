# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024** and supports milestone-close proof for **R019**, **R020**, and **R021**. In practice that means this slice is not just a styling pass: it needs to (1) make the already-touched M002 mobile and web surfaces feel coherently Bento-guided, (2) avoid breaking the proven live continuity and saved-memory truth seams established in S01–S03, and (3) produce truthful milestone proof that distinguishes between real executed verification and still-fragile selector-based signals.

The good news is the codebase is already partway there. iOS now has a real `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` system, and the highest-value mobile surfaces for S04 are already using it: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`. The web companion also already has a Bento shell and primitives in `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx`, with Bento-styled `people`, `people/[id]`, and `circles` routes. So S04 should focus on **coherence, consistency, and assembled proof**, not inventing a second design system.

The main risk is over-claiming completion. R024 can be closed if the touched surfaces clearly share one visual system and feel meaningfully more premium than M001. But R020 remains fragile because S01 and S03 both explicitly document that some targeted `xcodebuild -only-testing` invocations still report `Executed 0 tests`, and the broad relaunch regression remains part of the honest milestone context. S04 research therefore recommends a proof strategy that anchors milestone closeout on the **real executed continuity script plus explicit targeted contract/UI runs that actually execute**, and treats any still-false-green selector forms as non-authoritative until replaced or documented.

## Slice Requirement Targeting

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owning slice.
  - Research focus: shared design tokens, consistency across touched mobile/web surfaces, and evidence that the refresh is present in shipped product surfaces rather than only screenshots or prose.

### Supporting / milestone-close requirements
- **R019 — Production-ready backend continuity**
  - S04 supports final integrated proof only; the runtime seam is already owned by S01.
  - Research focus: do not restyle in ways that bypass or obscure live sync/read-model truth surfaces.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports milestone-close proof and truthful caveat retirement/replacement.
  - Research focus: identify authoritative verification commands and avoid relying on selector shapes known to return `0 tests`.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve and present those trust surfaces clearly.
  - Research focus: Bento refresh must keep import trust, match trust, diagnostics, and saved merge/source continuity legible rather than cosmetically flattening them.

## Recommendation

Use the **existing Bento primitives as the single source of UI truth** across both apps, then spend S04 on consistency passes and integrated proof instead of adding new parallel components. On iOS, that means reusing `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and the existing badge patterns already present in capture, people, detail, and sync screens. On web, that means extending the current `BentoShell` / `bento-primitives` usage rather than introducing route-specific one-off presentation patterns.

For milestone proof, treat the shipped product seams as authoritative and produce a closeout artifact set around them: iOS capture/review/recall/sync surfaces, web people/detail/circles surfaces, and the already-proven `scripts/verify-s01-live-continuity.sh`. If a targeted `xcodebuild` selector still reports `Executed 0 tests`, do not use it as proof. Either replace it with a truthful command shape that executes or explicitly record it as a still-non-authoritative selector form.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento styling on iOS | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already defines the palette, spacing, radius, tone, and field-surface vocabulary used by multiple shipped screens. |
| Cross-route Bento shell on web | `web-companion/components/bento-shell.tsx` + `web-companion/components/bento-primitives.tsx` | Already gives a shared frame, hero, panel, pill, section-header, and list/timeline primitives across people and circles routes. |
| Saved-memory truth for merge/source continuity | `PeopleOrganizationViewModel.PersonDetailSnapshot` | S03 moved authoritative saved-detail projection here; S04 should style this surface, not reconstruct it ad hoc from store internals. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | S01 identifies this as the highest-signal and most trustworthy integration diagnostic. |
| Review trust separation | `DraftReviewView` import-trust vs match-trust sections | S03 explicitly established this as a UX/testing contract; S04 should preserve the separation. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento tokens: warm canvas/elevated surfaces, calm ink hierarchy, evergreen/support/warm semantic colors, fixed spacing scale, and tone/confidence abstractions.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — canonical iOS Bento containers. Reuse for all premium refresh work instead of route-specific cards.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero + launcher sections and is a good pattern for entry-point hierarchy and a “resume current draft” focus state.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already embodies the most important S04 mobile trust surface: separate sections for identity, encounter context, import trust, match trust, diagnostics, and finalize readiness. This should remain structurally intact.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already contains Bento hero/recovery/recall/recent/results framing and is the likely mobile recall surface for milestone-close proof.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders identity, memberships, encounter history, merge continuity, and source captures via the S03 snapshot contract. This is the core mobile “assembled milestone proof” detail view.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already turns sync diagnostics into Bento hero/details/failure/retry cards. This is the main mobile failure-visibility surface for R019/R020 support.
- `web-companion/components/bento-shell.tsx` — shared top-level app frame and page hero; use this to keep people/circles/detail visually coherent.
- `web-companion/components/bento-primitives.tsx` — shared web list, metric, status, pill, panel, and timeline primitives. Prefer extending this file over adding bespoke page-only structures.
- `web-companion/app/(app)/people/page.tsx` — already expresses the Bento people overview and continuity panel around existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — already expresses person detail via the existing `getPersonDetail` seam, grouped timeline, and source continuity list.
- `web-companion/app/(app)/circles/page.tsx` — already brings circles into the same Bento frame and proves that S04 likely includes circles as a touched companion surface.
- `web-companion/lib/data/people.ts` — authoritative web read-model seam. S04 visual work should not bypass this seed/live selection boundary.
- `web-companion/lib/data/live-people.ts` — authoritative live continuity adapter and structured error surface for web continuity. Preserve these user-adjacent failures in any refresh.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — authoritative mobile projection for recent people, recall results, detail snapshots, source continuity summaries, and merge outcome summary.

## Constraints

- **Local-first remains non-negotiable.** M002 context explicitly says backend/account availability cannot become a prerequisite for first useful capture.
- **S04 is a touched-surface refresh, not a full-product redesign.** Decision D032 scopes Bento as an M002 requirement for surfaces touched in this milestone.
- **Do not flatten trust surfaces for aesthetics.** S03 established a deliberate separation between import trust and match trust in `DraftReviewView`; merging them into one “pretty summary” would weaken R021’s proven clarity.
- **Do not bypass stable runtime seams.** Web pages should continue reading via `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `getPersonDetail`, `getCircles`, and the seed/live runtime selection in `lib/data/people.ts`.
- **Do not treat false-green targeted selectors as proof.** S01 and S03 both record that some `xcodebuild -only-testing` selectors still return `Executed 0 tests`.
- **S04 proof must stay truthful about what actually executes.** Per S01 forward intelligence, the continuity script is more authoritative than compile-success-only selectors.

## Common Pitfalls

- **Calling the refresh “done” because tokens exist** — The design system is partly implemented already; S04 still needs to prove the assembled flows feel coherent across capture, review, recall, detail, sync, and companion pages.
- **Adding one-off visuals per screen** — This would undercut the Bento requirement. Extend shared Bento primitives instead.
- **Styling over diagnostics** — Sync failure codes, match attention state, source diagnostics, and merge continuity are part of the product promise; they must remain visible and testable.
- **Using hidden or non-authoritative proof commands** — A green `xcodebuild` that executed 0 tests is not milestone evidence.
- **Breaking accessibility/test anchors during visual cleanup** — SwiftUI’s `accessibilityIdentifier(_:)` is the primary stable test hook; preserve or extend identifiers instead of renaming casually.
- **Overreaching the hosted continuity boundary** — S01 only proves a narrow live boundary around contacts/source captures plus matching web reads. S04 should not claim broader live entity coverage than that.

## Verification Implications for S04

### Highest-confidence proof surfaces
- `bash scripts/verify-s01-live-continuity.sh`
  - Best integrated proof for live mobile/backend/web continuity.
  - Should remain part of S04 closeout because it validates the assembled runtime seam.
- Web node tests under `web-companion/src/__tests__/`
  - Truthful executable proof for companion continuity/read-model behavior.
- Targeted mobile tests that are confirmed to actually execute
  - Prefer exact class-name or known-good test command shapes over the fragile class-path shape documented in S01.

### Likely UI surfaces to include in milestone-close proof
Mobile:
- Capture launcher: `CaptureHomeView`
- Draft review: `DraftReviewView`
- Recall/recovery: `PeopleHomeView`
- Saved detail / merged continuity: `PersonDetailView`
- Sync diagnostics: `SyncStatusView`

Web:
- `/people`
- `/people/[id]`
- `/circles`

### Proof guidance
- If possible, use screenshots/artifacts plus explicit test output to show Bento consistency and functional continuity together.
- Final proof should separate:
  1. **Design proof** — Bento system visibly present on touched mobile/web surfaces.
  2. **Continuity proof** — live mobile/backend/web seam still green.
  3. **Truth-surface proof** — review, merge, source, and failure diagnostics remain visible.
  4. **Verification honesty** — list any selector forms still non-authoritative.

## Dependency / Architecture Notes

### iOS design-system state
The iOS Bento system is already substantial enough for S04:
- `BentoTheme.Palette` defines an intentionally warm, premium palette rather than default system colors.
- `BentoCard` supports neutral/active/success/warning/danger tones and emphasized hero gradients.
- `BentoFieldSurface` standardizes inset field/readout surfaces.
- `BentoConfidenceBadge` gives a reusable confidence presentation for extraction/match trust.

Research implication: S04 should likely add only small missing primitives if needed, not a second layer of components.

### Web design-system state
The web companion already has a similar primitive vocabulary:
- `BentoAppFrame` and `BentoShell` provide shared top-level hierarchy.
- `BentoMetricCard`, `BentoStatusCard`, `BentoListCard`, `BentoPanel`, `BentoPill`, and `BentoTimeline` cover the current route needs.

Research implication: if S04 needs more expressive companion UI, add primitives adjacent to these rather than in page files.

### Truth-surface state from S03
S03 explicitly moved durable truth into persisted/projection boundaries:
- Draft-side truth: `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState`
- Saved-detail truth: `PeopleOrganizationViewModel.PersonDetailSnapshot.sourceCaptureSummaries` and `.mergeOutcomeSummary`

Research implication: milestone-close styling and proof should be anchored on these structures, not store internals or temporary debug UI.

## Documentation / Library Notes

### SwiftUI
Relevant doc signal:
- `accessibilityIdentifier(_:)` is the right mechanism for stable UI-test hooks in SwiftUI.
- S04 should preserve or extend identifiers while refactoring styling/layout.

Practical implication:
- When premiumizing layouts, keep identifiers attached to the semantically important interactive/readout views, especially around draft review, sync status, recall, and person detail.

### Next.js App Router
Relevant doc signal:
- Nested layouts are the intended App Router pattern for shared route structure.
- The existing `app/layout.tsx` + shared component shell approach already matches the framework direction.

Practical implication:
- S04 should continue centralizing shared wrapper UI in `app/layout.tsx` and shared components rather than duplicating shell markup per route.

## Open Risks

- **R020 may remain only partially retired if S04 cannot replace the false-green selector shapes with fully truthful mobile UI command contracts.**
- **The unresolved relaunch recovery regression from S01 may still complicate “assembled proof” if milestone-close scenarios depend on scan-draft relaunch recovery.**
- **Visual consistency may still feel uneven between iOS and web if token values are conceptually aligned but not structurally mirrored in hierarchy and density.**
- **Web companion could drift into presentation-only polish if page content starts hardcoding view-specific copy instead of staying grounded in the read-model seam.**

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed project/user skill) | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `vercel-react-best-practices` (installed skill; adjacent and useful for React/Next patterns) | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser verification | `playwright-dev` (installed skill; more about Playwright development/tooling) | installed |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Repo code search for Bento/S04/touched surfaces and test surfaces (source: local codebase search)
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` (source: local codebase)
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` (source: local codebase)
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` (source: local codebase)
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` (source: local codebase)
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` (source: local codebase)
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` (source: local codebase)
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` (source: local codebase)
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` (source: local codebase)
- `web-companion/components/bento-shell.tsx` (source: local codebase)
- `web-companion/components/bento-primitives.tsx` (source: local codebase)
- `web-companion/app/(app)/people/page.tsx` (source: local codebase)
- `web-companion/app/(app)/people/[id]/page.tsx` (source: local codebase)
- `web-companion/app/(app)/circles/page.tsx` (source: local codebase)
- `web-companion/lib/data/people.ts` (source: local codebase)
- `web-companion/lib/data/live-people.ts` (source: local codebase)
- Apple SwiftUI docs on `accessibilityIdentifier(_:)` (source: Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router layout guidance (source: Context7 `/vercel/next.js`)
- `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, and `npx skills find "Playwright"` (source: skills.sh CLI search)
