# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and directly supports **R019 — production-ready backend continuity**, **R020 — stable full-surface verification for capture, recall, and sync**, and **R021 — higher-quality capture review, enrichment, and draft confidence handling**. The codebase is already partially prepared for this slice: both iOS and web have real Bento token/component layers, and the M002-touched mobile surfaces (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`) already consume shared Bento primitives. The web companion also already has a Bento shell and primitives layered over the existing `people` read-model seam. That means S04 should not invent a second design system or perform a broad redesign; it should assemble and normalize the already-started Bento direction across the exact milestone-critical flows, then prove them with truthful integrated verification.

The main execution risk is not “missing styling primitives.” It is **incomplete coherence plus proof debt**. The app and web already use Bento tokens, but the touched flows still need milestone-level consistency: one hierarchy, one tone vocabulary, one premium hero strategy per screen, and matching treatment of trust/continuity states across mobile and web. At the same time, S01 left an unresolved iOS relaunch regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) and the targeted `xcodebuild -only-testing` selector quirk that can return false-green `Executed 0 tests`. S04 therefore needs to treat design refresh and proof assembly together: finish the visual system without breaking the stable accessibility/test anchors, and close the milestone with verification that is explicit about which commands execute real tests.

## Recommendation

Take an **assembly-and-harden** approach rather than a greenfield redesign.

1. **Use the existing Bento primitives as the only styling foundation** on both iOS and web.
2. **Scope visual work to the real M002 proof flows**: capture launcher, draft review, ambiguous match review, saved person detail, People recall, Sync status, and the web people/circles/detail routes.
3. **Normalize hierarchy and tone usage**, especially hero sections, pills, field surfaces, warning/success states, and section eyebrow/title structure.
4. **Do not move business logic out of existing seams**. Keep mobile truth in `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, and `SyncStatusViewModel`; keep web truth in `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles`.
5. **Treat verification as part of the slice deliverable**: preserve accessibility identifiers, add missing stable identifiers where Bento styling hides structure, and use milestone-close proof commands that distinguish real executed tests from selector-success noise.

This approach fits the existing repo state: the design direction is already codified in `DESIGN_DIRECTION.md`, SwiftUI already has `BentoTheme`/`BentoCard`/`BentoSection`, and the web already has `globals.css` tokens plus `bento-shell.tsx` and `bento-primitives.tsx`. S04 should finish consistency and proof, not restart architecture.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS visual language | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | These already encode the milestone palette, spacing, radii, tones, and field surfaces from the design direction. |
| Shared web visual language | `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx` | These already implement the warm-paper / evergreen Bento shell on web routes without bypassing existing page seams. |
| Saved-person truth surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` | S03 explicitly established this as the correct inspection and rendering surface for merge/source continuity. |
| Draft review truth surface | `ContactDraft` + `CaptureFlowViewModel` + `DraftReviewView` | Import trust, match trust, validation state, and finalize state are already separated here; S04 should style and verify them, not recompute them. |
| Sync continuity diagnostics | `SyncStatusViewModel` + `SyncStatusView` + `scripts/verify-s01-live-continuity.sh` | S01 already made this the authoritative continuity proof/diagnostic path. |
| Web continuity reads | `web-companion/lib/data/people.ts` and live adapter seam | S04 should keep web styling on the existing authenticated read-model boundary rather than introducing route-local data fetching. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento visual intent: restrained neutrals, deep evergreen accent, warm support tone, one hero area per screen, quiet hierarchy, and explicit guidance to avoid generic AI styling.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS tokens already mirror the documented palette (`canvas`, `elevated`, `subtle`, `evergreen`, `support`, `warm`, semantic status colors) and define the tone system S04 should standardize on.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — the reusable iOS card/section/field/badge primitives already exist. S04 should compose from these instead of adding one-off screen-local card styles.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already has a Bento hero plus launcher cards. Good base for polishing “premium entry” feel across all M002 capture sources.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already separates identity, encounter, import trust, match trust, diagnostics, and finalize surfaces. This is the most important S04 mobile surface because it assembles S02 + S03 product truth.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already combines recovery, recall, recent people, and result/empty states with stable IDs like `recoveredDraftRow`, `peopleRecallQueryField`, and `peopleRecallResultsHeader`.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — authoritative projection layer for recent people, circles, person detail snapshots, merge summaries, and recall state. Use it; do not create separate styling-only projections.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already presents hero, identity, memberships, encounter history, merge continuity, and source continuity with stable identifiers. This is the key mobile “assembled proof” surface after save.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already styled with Bento primitives and exposes sync diagnostics through existing identifiers. S04 likely needs consistency polish, not structural change.
- `web-companion/components/bento-shell.tsx` — shared app frame and hero shell for web companion routes.
- `web-companion/components/bento-primitives.tsx` — shared web section header, status cards, metric cards, list cards, pills, panels, and timeline primitives.
- `web-companion/app/globals.css` — authoritative web token implementation of the same Bento direction, including light/dark palette, spacing, shadows, halos, shell structure, hero cards, pills, panels, and timeline treatment.
- `web-companion/app/(app)/people/page.tsx` — already renders sync overview, recent people, search results, and continuity surfaces through Bento primitives while staying on `getRecentPeople` / `getSyncPanel` / `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — already renders merged profile, timeline, source continuity, and circle presence using Bento shell/components.
- `web-companion/app/(app)/circles/page.tsx` — already renders circles hierarchy and retry visibility using Bento shell/components.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — authoritative evidence that `recoveredDraftRow`, `draftFinalizeButton`, and `personDetailEvent` anchors must survive any visual refactor.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — authoritative evidence that People recall headers and result rows need stable hooks; note the test currently expects `personDetailEncounterHistorySection`, which is not visibly present in the current `PersonDetailView` file and deserves explicit reconciliation during execution.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — authoritative sync-status UI proof surface that should remain valid while refining the Bento sync screen.

## Constraints

- **S04 must target active requirement coverage honestly.** It primarily owns R024 and supports R019/R020/R021, so the slice must improve touched surfaces and assemble milestone proof without pretending unresolved S01 proof debt vanished.
- **Do not break local-first boundaries.** Mobile continuity still has to work with local state first; styling changes cannot assume backend availability.
- **Do not bypass store/view-model seams.** Use `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, and `SyncStatusViewModel` on iOS; use existing `lib/data/*` functions on web.
- **Preserve durable diagnostics.** S01/S02/S03 intentionally made sync failures, import diagnostics, and match-review states inspectable. Bento polish must not hide or collapse those surfaces into generic copy.
- **Preserve or improve accessibility identifiers.** Existing UI tests depend on concrete identifiers such as `recoveredDraftRow`, `draftMatchCandidateCard_*`, `draftFinalizeButton`, `syncFailureCodeLabel`, `peopleRecallQueryField`, `personDetailEvent`.
- **The class-path `-only-testing` selector issue is still real.** S04 verification cannot rely on path-shaped selectors as sole proof when they may return `Executed 0 tests`.
- **The capture relaunch regression is still open from S01.** S04 must either fix it or explicitly replace the caveated proof surface with stronger truthful proof.
- **Web styling must stay attached to real routes and read-model outputs.** The roadmap explicitly rejects screenshot-only polish detached from product seams.

## Common Pitfalls

- **Restyling screens ad hoc instead of through Bento primitives** — use `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoShell`, and `bento-primitives` so mobile and web stay coherent.
- **Losing test hooks during premium polish** — before renaming or wrapping UI, confirm all current accessibility identifiers and visible text contracts remain present or are replaced with explicit stronger anchors.
- **Using too many colored surfaces** — `DESIGN_DIRECTION.md` is explicit: fewer colored pills, one premium hero per screen, restrained accent usage, and content-first hierarchy.
- **Flattening trust surfaces for aesthetics** — S03 deliberately separated import trust from match trust. Do not merge them into one generic “review card.”
- **Introducing route-local web logic during visual cleanup** — keep web pages on `renderPeoplePage` / `renderPersonDetailPage` / `renderCirclesPage` and shared data accessors.
- **Assuming a green selector command means proof is real** — verify whether tests actually executed, especially for targeted UI commands.

## Open Risks

- The current `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` failure may still block truthful milestone-close proof unless S04 repairs the People recovery / relaunch path.
- `ContextualRecallUITests` expects a `personDetailEncounterHistorySection` anchor that is not obvious in the current `PersonDetailView`; this may already be latent proof drift that S04 should reconcile while touching the detail UI.
- The mobile and web Bento layers are similar but not yet formally unified beyond palette/tone concepts; inconsistent hero density, pill semantics, and copy rhythm could make the milestone feel only partially assembled.
- Web companion pages currently hardcode seeded session/query examples inside route components; S04 should be careful that “assembled proof” remains about real seams, not only canned visual state.
- Because R024 is subjective (“premium, calm, intentional”), S04 needs objective proxy signals: shared tokens, consistent tone mapping, stable hero/section structure, and preserved trust diagnostics across touched surfaces.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `vercel-react-best-practices` | installed (closest project-local fit) |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser verification | `playwright-dev` | installed |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Design systems / styling | `frontend-design` | installed |
| Tailwind / design system patterns | `tailwind-design-system` | installed but only indirectly relevant because web companion uses custom CSS, not Tailwind |

## Active Requirement Targeting

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 must prove the touched mobile and web flows visibly follow the Bento direction.
  - Research implication: focus on shared tokens/components, premium hierarchy, and real touched user flows rather than broad restyling.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 does not own backend wiring, but its assembled proof must use the real S01 continuity seam and not regress continuity surfaces.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must either retire or truthfully replace the remaining caveats at milestone-close, especially around relaunch recovery and selector false-greens.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S03 validated the behavior; S04 should preserve and present it more coherently through Bento review/detail surfaces without weakening trust cues.

## Slice-Specific Research Notes

### Mobile surfaces most likely in scope
- `CaptureHomeView` — make launcher hierarchy feel premium, but keep all S02 source entrypoints equally reachable.
- `DraftReviewView` — highest-value assembly surface; likely needs the most careful polishing because it joins validation, source trust, match trust, diagnostics, and finalize CTA state.
- `PeopleHomeView` — likely milestone-close proof hub for recovery + recall + recent people.
- `PersonDetailView` — final “saved truth” destination; best place to prove merged history and source continuity with premium layout.
- `SyncStatusView` — must preserve diagnosable failure visibility while feeling more intentional.

### Web surfaces most likely in scope
- `/people` overview — mirrors sync health, recent people, search, and continuity context.
- `/people/[id]` detail — mirrors merged profile, timeline, sources, and circles.
- `/circles` — supports the circles visual hierarchy promised in the design direction.

### Verification implications
- S04 should prefer one or more integrated commands that combine:
  - `bash scripts/verify-s01-live-continuity.sh`
  - truthful targeted/broad iOS UI commands that actually execute tests
  - web companion route verification if visual/browser proof is added locally
- If browser-based local verification is used, it should verify the local web app only and finish with explicit assertions rather than visual inference.

## Sources

- Active requirement ownership and support mapping for R019, R020, R021, and R024 (source: preloaded `.gsd/REQUIREMENTS.md`)
- Milestone scope, S04 goal, and assembled-proof obligation (source: preloaded `.gsd/milestones/M002/M002-ROADMAP.md` and `.gsd/milestones/M002/M002-CONTEXT.md`)
- Open S01 proof debt around relaunch recovery and false-green targeted selectors (source: preloaded `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`)
- Imported-source and review-surface forward guidance for S04 (source: preloaded `.gsd/milestones/M002/slices/S02/S02-SUMMARY.md` and `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md`)
- Bento visual direction and palette rules (source: `DESIGN_DIRECTION.md`)
- Existing iOS Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing mobile touched surfaces (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing authoritative mobile projection seam for recent people, recall, detail, merge/source continuity (source: `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`)
- Existing web Bento shell/tokens/routes (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Existing milestone-proof UI anchors and regression surfaces (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
