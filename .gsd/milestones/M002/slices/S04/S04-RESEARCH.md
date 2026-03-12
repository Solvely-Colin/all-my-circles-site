# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns R024 directly and supports milestone-close proof for R019 and R020. The repo already contains most of the touched Bento surfaces on both mobile and web: mobile has a shared `BentoTheme` plus `BentoCard`/`BentoSection`/`BentoFieldSurface` primitives, while the web companion has a parallel `BentoShell`, `bento-primitives`, and a matching CSS token layer in `web-companion/app/globals.css`. The highest-value S04 execution work is therefore not inventing a new design system from scratch; it is tightening consistency across these existing surfaces, extracting any repeated patterns only where they reduce drift, and producing one truthful assembled proof surface that demonstrates the milestone as a coherent system.

The densest and most important mobile surface is `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, because it expresses nearly every M002 trust and workflow concern at once: import provenance, diagnostics, ambiguous matching, explicit review state, and finalize readiness. The mobile companion surfaces that should visually and verification-wise align with it are `CaptureHomeView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`. On the web side, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx` already sit on the correct read-model/session seams and mostly need consistency hardening plus milestone-close proof. The biggest actual gap is proof assembly: S01 has `scripts/verify-s01-live-continuity.sh`, but there is no S04-level command or artifact that truthfully proves the assembled Bento-refresh + live-continuity + UI-proof story together.

## Recommendation

Take an **assembly-and-hardening** approach, not a redesign-from-zero approach.

Concretely:
- Treat the current mobile and web Bento layers as the system of record for S04.
- Focus the visual work on the touched M002 flows only: capture launcher/review, people recall/recovery/detail, sync status, and web people/detail/circles.
- Prefer small reusable extractions only where patterns already repeat across these screens, especially hero stat pills, repeated card headers, and detail/source summary rows.
- Keep all work attached to existing truth seams: `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, `protectAppRoute`, and `lib/data/people.ts`.
- Add a single assembled milestone proof command/script that runs the most truthful existing proof surfaces and reports them phase-by-phase, similar to `scripts/verify-s01-live-continuity.sh`.

That approach best fits S04 because the milestone risk is no longer missing core capability; it is drift, fragmented evidence, and a design refresh that could become cosmetic if it is not anchored to the actual shipped flows and proof surfaces.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Mobile Bento tokens and tone semantics | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | All touched SwiftUI surfaces already use these palette, spacing, radius, and status tokens; new local styling constants would increase drift. |
| Mobile Bento card/section/field composition | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface` already define the milestone’s visual grammar. |
| Mobile capture/review truth | `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` + `DraftReviewView.swift` | Imports, diagnostics, matching, and finalize state are already centralized here; S04 should style and prove this seam, not bypass it. |
| Saved-detail and merge/source projection | `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` | `PersonDetailSnapshot`, `sourceCaptureSummaries`, and `mergeOutcomeSummary` are the correct persisted truth surfaces for the refresh and proof. |
| Web Bento shell and primitives | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | The companion already has a working Bento vocabulary; S04 should consolidate it, not replace it. |
| Hosted continuity proof pattern | `scripts/verify-s01-live-continuity.sh` | It already demonstrates the right milestone-proof shape: one command, separated phases, clear diagnostics. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento/premium direction: warm editorial light theme, graphite/emerald dark theme, restrained accents, structure over loud color.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile design tokens for palette, spacing, radius, field confidence, and status tone; use as the source of truth for any new mobile Bento styling.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — core mobile Bento primitives; follow the existing pattern of one emphasized hero card per screen and quieter `BentoSection`/`BentoFieldSurface` structure below it.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — assembled launcher for all M002 capture inputs; strongest proof surface for “all milestone entrypoints feel coherent.”
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — densest M002 trust surface; import trust, match trust, diagnostics, and finalize readiness are already intentionally separated and should remain separate during styling work.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — ties unfinished draft recovery, recall, recent people, and detail navigation together on one Bento shell; use it as the mobile assembly surface.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-memory proof surface for encounter history, merge continuity, and source captures; any refresh must keep these inspectable and not collapse them into decorative copy.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync diagnostics surface already expressed in Bento terms; supports R019/R020 milestone-close proof.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — strongest capture/review smoke proof, including the still-important relaunch recovery test.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — truthful people/recall/detail navigation proof for touched surfaces.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — seeded sync-state UI proof for the sync surface.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — real UI proof for email signature, LinkedIn URL, phone contact, and ambiguous-match review surfaces added in S02/S03.
- `web-companion/app/globals.css` — web Bento token layer and shell styling; already mirrors the palette and calm surface language from `DESIGN_DIRECTION.md`.
- `web-companion/components/bento-shell.tsx` — app frame, top bar, hero layout; use this instead of route-local shells.
- `web-companion/components/bento-primitives.tsx` — web section, status, metric, list, pill, panel, and timeline primitives; follow this vocabulary for all S04 web routes.
- `web-companion/app/(app)/people/page.tsx` — best web assembly route because it combines sync state, recency, search, and navigation to detail/circles.
- `web-companion/app/(app)/people/[id]/page.tsx` — best web saved-detail proof surface for merged profile, encounter continuity, source continuity, and circle presence.
- `web-companion/app/(app)/circles/page.tsx` — proof that the Bento shell holds up across more than one route and still preserves sync context.
- `web-companion/lib/data/people.ts` — existing seeded/live data seam; all S04 web work should continue to read through this boundary.
- `web-companion/lib/data/live-people.ts` — authoritative live continuity runtime and structured error surface for hosted web reads.
- `scripts/verify-s01-live-continuity.sh` — proof-script precedent to copy structurally when adding S04 assembled verification.

## Constraints

- S04 directly owns **R024** and supports **R019** and **R020**. Research and execution must stay focused on those requirements rather than broad unrelated product polish.
- The product must remain **local-first**; styling or milestone-close proof work must not assume backend availability for baseline capture usefulness.
- S01’s proven hosted boundary is still intentionally narrow: treat contact/source-capture continuity as the actually proven live path, not a fully general hosted entity system.
- The review flow must preserve the S03 separation between **import trust** and **match trust**; `DraftReviewView` intentionally keeps these as separate Bento sections/cards and S04 should not collapse them into one generic review block.
- `PeopleOrganizationViewModel` and `PersonDetailSnapshot` are the saved-memory truth surfaces for merge/source continuity; do not replace them with view-local summary logic.
- Web companion pages must continue to read through `protectAppRoute` and `lib/data/people.ts`; route-local mock data or UI-only duplication would weaken the continuity claim.
- The generated Xcode project still has a known `-only-testing` selector/discovery quirk where some targeted invocations can report `Executed 0 tests`; S04 proof must explicitly prefer truthful proof surfaces over cosmetically green commands.
- The still-red/fragile S01 relaunch recovery path remains a real risk surface: `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is the key truth surface if S04 intends to claim stronger milestone-close proof.

## Common Pitfalls

- **Treating the refresh as purely cosmetic** — Avoid screenshot-driven polish detached from real flows. Work only on the touched M002 surfaces and keep all visual decisions attached to actual persisted state, trust cues, and diagnostics.
- **Bypassing existing Bento primitives** — Avoid local ad hoc cards, pills, or field shells in either SwiftUI or the web companion. Reuse `BentoTheme`/`BentoCard` on mobile and `bento-shell`/`bento-primitives` on web.
- **Collapsing trust surfaces together** — `DraftReviewView` intentionally separates import provenance/diagnostics from ambiguous match review. Preserve that separation so users and future agents can still localize why save is blocked.
- **Assuming web parity means shared code already exists** — Mobile and web both use “Bento” naming, but tokens are implemented separately. Parity must be checked intentionally; do not assume visual changes in one side automatically map to the other.
- **Relying on false-green Xcode selector runs** — Use proven suites and phase-based scripts, and state clearly when a command executed real tests versus returning a 0-executed success.
- **Using web-only route styling to imply continuity proof** — R019 still depends on the real live seam (`live-people.ts`, hosted tests, continuity script), not on route appearance alone.
- **Over-extracting abstractions late in the milestone** — Small obvious primitives are fine, but broad design-system rewrites would increase risk and distract from assembled proof.
- **Breaking accessibility anchors during restyling** — The mobile UI suites depend heavily on stable identifiers like `recoveredDraftRow`, `draftFinalizeButton`, `peopleRecallResultsHeader`, and `syncStatusBadge`; preserve these while refreshing layout/styling.

## Open Risks

- The current milestone evidence is fragmented across mobile unit tests, mobile UI tests, web node tests, and the S01 continuity script. Without one S04 assembled verification command/artifact, milestone closeout could still feel caveated even if the product looks better.
- The relaunch recovery proof surface remains fragile. If S04 claims stronger R020 proof, it may need either a real fix for `testFixtureScanReviewRecoversDraftStateAfterRelaunch` or a more truthful replacement proof boundary.
- Mobile/web Bento consistency is still manual because there is no shared cross-platform token contract; visual drift can slip in during implementation.
- `CaptureFlowViewModel` is a dense orchestration boundary, so seemingly visual changes around review state or entry points can accidentally perturb validation, diagnostics, or matching behavior.
- Web proof is stronger at the seam/data level than at the explicit route-UI level. If S04 wants stronger “assembled milestone proof,” it may need route-level assertions or snapshots in addition to continuity tests.
- Committed transpiled or duplicated web artifacts can drift from source if not kept in sync; changes should stay anchored to the real route/component sources.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed at `~/.gsd/agent/skills/swiftui/SKILL.md`) | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `vercel-react-best-practices` (installed; React/Next.js performance guidance) | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |

## Sources

- S04 owns the Bento refresh directly and supports assembled proof for R019/R020; milestone DoD requires real touched-surface refresh plus end-to-end proof (source: preloaded `.gsd/milestones/M002/M002-ROADMAP.md`).
- The milestone’s entry points, risks, and integration boundaries emphasize real backend continuity, UI-proof hardening, and Bento-guided premium refresh on touched mobile/web surfaces only (source: preloaded `.gsd/milestones/M002/M002-CONTEXT.md`).
- `DESIGN_DIRECTION.md` defines the intended premium direction: warm editorial paper light mode, graphite/emerald dark mode, restrained accents, and structure/material over loud gradients (source: `DESIGN_DIRECTION.md`).
- Mobile Bento tokens already exist and are lightweight: palette, spacing, radius, field confidence, and status tone all live in one file (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`).
- Mobile Bento card/section/field primitives already define the shared composition model and should be reused rather than replaced (source: `AllMyCircles/Features/Shared/Bento/BentoCard.swift`).
- `CaptureHomeView` is the assembled mobile launcher for all M002 inputs and already expresses Bento hierarchy through one hero card and grouped launchers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`).
- `DraftReviewView` is the densest M002 surface and intentionally separates identity, encounter, import trust, match trust, diagnostics, and finalize readiness with stable identifiers (source: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`).
- `PeopleHomeView` already assembles recovery, recall, recent people, and saved-detail navigation into one Bento shell and is a natural milestone-close mobile proof surface (source: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`).
- `PersonDetailView` preserves source continuity and merge outcome visibly in saved detail instead of flattening them away (source: `AllMyCircles/Features/People/Views/PersonDetailView.swift`).
- `SyncStatusView` already gives sync state, failure visibility, and retry action a consistent Bento treatment, supporting R019/R020 proof (source: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`).
- The mobile UI proof surfaces for capture review, recall/detail navigation, sync state, and additional ingestion/match review already exist but remain separate rather than assembled (sources: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`).
- The web companion already has a parallel Bento shell/primitives layer and route styling in `globals.css`, so S04 should consolidate and harden rather than invent a new web visual system (sources: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`).
- The strongest web assembly route is the people overview, which combines sync state, recency, search, and navigation while staying on existing data seams (source: `web-companion/app/(app)/people/page.tsx`).
- Web person detail and circles routes already reflect the same shell and preserve saved read-model truth, source continuity, and sync context (sources: `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`).
- Hosted web continuity still flows through `lib/data/people.ts` and `lib/data/live-people.ts`; these are the correct seams for any assembled milestone proof that claims real live continuity (sources: `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`).
- `scripts/verify-s01-live-continuity.sh` shows the right proof-script pattern—single command, phased reporting, diagnosable failure localization—but there is no equivalent S04 milestone script yet (source: `scripts/verify-s01-live-continuity.sh`).
