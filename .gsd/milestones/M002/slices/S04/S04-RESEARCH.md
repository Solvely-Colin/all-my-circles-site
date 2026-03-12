# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for the Bento refresh and must also support the final proof story for the remaining active M002 requirements that are not fully retired yet. Based on the preloaded roadmap/context plus current code exploration, the slice is directly accountable for **R024** and supports **R019**, **R020**, and **R021**. In practice that means S04 is not just a visual polish pass. It must unify the already-shipped M002 capture, review, person-detail, sync, and web-companion surfaces behind a coherent Bento system **and** produce truthful integrated evidence that the real hosted continuity path, enriched review flow, and conservative matching work together as one product.

The good news is that the codebase already has a meaningful Bento foundation instead of a blank slate. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and multiple touched screens (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, `CirclesHomeView`) are already using the same palette, spacing, tone model, and card language. On web, `BentoShell` and `bento-primitives` already wrap the companion circles route, and the people data seam still cleanly flows through `protectAppRoute` plus `lib/data/people.ts`. That means S04 should focus on **closing gaps, consolidating tokens/components, and proving assembled flow consistency**, not inventing a second design system.

The main risk is proof truthfulness. S01 and S03 both explicitly record that some targeted `xcodebuild -only-testing` commands can still return false-green `Executed 0 tests`, and S01 still carries the unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` regression. So S04 research strongly recommends that milestone-close proof rely on **explicitly named truthful commands and integrated surface coverage**, with the continuity script (`scripts/verify-s01-live-continuity.sh`) as a mandatory backbone, rather than overclaiming that all historic selector issues are solved if they are not.

## Recommendation

Take a **token-and-surface consolidation** approach rather than a screen-by-screen decorative rewrite.

1. **Treat existing Bento primitives as the system of record** on iOS (`AllMyCircles/Features/Shared/Bento/*`) and web (`web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`). Extend them only when a repeated need appears across multiple S04 surfaces.
2. **Limit S04 UI work to milestone-touched surfaces** already advanced by S01–S03: capture launcher/import entry, draft review, people/recall, person detail, sync status, and corresponding web companion people/circles continuity surfaces.
3. **Close R024 with proof tied to actual flows**: the refreshed UI must visibly reinforce import trust, match trust, saved-memory continuity, and sync attention state—not just apply nicer colors.
4. **Close the assembled proof with truthful commands**: combine the live continuity script, web continuity/read-model tests, and mobile UI tests that genuinely execute. If the selector/discovery quirk remains, document the replacement proof boundary explicitly instead of implying R020 is fully retired by targeted selectors.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS visual language | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already defines palette, spacing, radius, confidence, and tone semantics used across touched M002 screens. |
| Shared web shell and section primitives | `web-companion/components/bento-shell.tsx` + `web-companion/components/bento-primitives.tsx` | Preserves a single companion chrome and card/pill hierarchy instead of route-local styling drift. |
| Live continuity proof backbone | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy already-established integrated proof surface across mobile contract + web continuity phases. |
| Review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust vs match trust vs finalize readiness; S04 should style and verify that structure, not collapse it. |
| Saved merged-history inspection | `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` + `PersonDetailView.swift` | Person-detail snapshot surfaces already expose merge/source continuity without raw store introspection. |
| Web continuity data seam | `web-companion/lib/data/people.ts` + `web-companion/lib/data/live-people.ts` | Keeps live-vs-seed selection and structured errors centralized; S04 should not bypass these with per-page fetch logic. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative iOS token layer: palette, spacing, radius, confidence colors, and status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS primitives for emphasized hero cards, sections, confidence badges, and field surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher for Quick Add, email signature, LinkedIn URL, phone contact, card, and badge entrypoints.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — strongest M002 trust-surface composition; keeps identity, encounter context, import trust, match trust, diagnostics, and finalize state visually distinct.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Bento-styled recall and recovery hub with stable accessibility identifiers used by recall UI tests.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory detail surface for merge outcome, encounter history, source capture summaries, and circle memberships.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Bento-styled sync attention surface with explicit failure phase/code/summary and retry UI.
- `web-companion/components/bento-shell.tsx` — web shell with persistent app frame/topbar/navigation and hero structure.
- `web-companion/components/bento-primitives.tsx` — shared web section header, status card, metric card, list card, pill, panel, and timeline primitives.
- `web-companion/app/(app)/circles/page.tsx` — evidence that the web companion already has one Bento route; S04 should expand consistency from here to people/continuity surfaces rather than starting over.
- `web-companion/lib/data/people.ts` — stable web read-model seam; seed/live switching, recent people, circles, person detail, search, and sync panel all pass through here.
- `web-companion/lib/data/live-people.ts` — structured live runtime errors (`sync.live.*`) and payload validation. Any S04 live-proof UI should preserve these errors as first-class user-adjacent diagnostics.
- `scripts/verify-s01-live-continuity.sh` — phase-separated proof command for mobile hosted contract, web live continuity integration, and continuity smoke flow.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest current mobile M002 UI-proof surface for imported-source and ambiguous-match review.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — current recall proof surface anchored on People tab identifiers and navigation into person detail.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — current sync attention/healthy/local-only proof surface.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the owning slice and must prove the refresh is materially present on both mobile and relevant web surfaces touched during M002.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must not re-implement continuity, but milestone-close proof should demonstrate the refreshed surfaces still ride the real hosted boundary established in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must help retire or truthfully replace remaining proof caveats with an assembled verification story across capture/review, recall/detail, and sync.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 should preserve and visually strengthen those trust surfaces rather than flatten them during design cleanup.

## Constraints

- The product remains **local-first**; visual refinement cannot imply backend dependence for starting capture or resuming unfinished drafts.
- S01’s hosted continuity proof boundary is intentionally **narrow**: it is proven for the contact/source-capture continuity seam, not a universal all-entity backend guarantee.
- Matching remains **conservative and reversible**; S04 must not visually bias users toward aggressive merge behavior or hide ambiguity messaging.
- Failure visibility is a standing contract from R010; any premium refresh must keep sync failures, import diagnostics, and ambiguous-match attention visible.
- The user asked for Bento on **actual product surfaces**, not a screenshot-only style exercise.
- Web companion routes should continue to read through `protectAppRoute` and `lib/data/people.ts`; avoid page-local data fetching that bypasses the established runtime seam.
- On iOS, stable accessibility identifiers already power proof surfaces. Visual changes should preserve those IDs or update tests in lockstep.

## Common Pitfalls

- **Treating S04 as cosmetic polish only** — avoid by tying every UI change to a real milestone flow: import review, match decision, saved detail continuity, sync attention, or web continuity visibility.
- **Collapsing import trust and match trust into one generic status card** — S03 intentionally separated them in `DraftReviewView`; preserve that distinction.
- **Creating new one-off cards instead of extending primitives** — if multiple screens need the same pattern, add or refine a Bento primitive rather than copy/pasting view-specific markup.
- **Overclaiming proof closure from targeted `-only-testing` commands** — S01/S03 already recorded false-green `Executed 0 tests`; verify execution truthfully and document replacements where needed.
- **Breaking UI tests by renaming/removing accessibility identifiers during styling** — the recall, sync, and ingestion test suites rely on stable identifiers such as `draftFinalizeButton`, `peopleRecallQueryField`, `syncStatusBadge`, and `personDetail*` anchors.
- **Bypassing the web continuity seam during design work** — route data should still come from `web-companion/lib/data/people.ts` and `live-people.ts`, not ad hoc fetches inside components.

## Open Risks

- **R020 may still be partially open at milestone close** if the relaunch recovery regression and selector discovery quirk are not genuinely retired or replaced with stronger truthful proof.
- **Visual inconsistency across mobile and web** is still possible because iOS tokens and web primitives exist separately; S04 should align tone semantics even if literal token files remain platform-specific.
- **The web companion may lag the mobile Bento refresh**; current exploration showed an explicitly Bento-styled circles route, but people/detail routes still need confirmation and likely alignment work.
- **Hero-card overuse** could make all screens feel samey; the current system is strongest when emphasis is reserved for state summary or action guidance, not every container.
- **Dark-mode parity** exists in iOS tokens (`Color(light:dark:)`) but needs careful validation across touched surfaces; web token parity was not yet demonstrated in explored files.

## Implementation Constraints and Slice-Shaping Insights

### 1) iOS already has a real Bento token system
`BentoTheme` and `BentoCard` are not placeholders. They already define semantic tones (`neutral`, `active`, `success`, `warning`, `danger`) and confidence mapping. S04 should prefer extending semantic use of these tones over introducing screen-specific colors.

### 2) Draft review is the design anchor for M002
`DraftReviewView.swift` is the most complete representation of M002’s product truth. It already stages:
- identity editing
- encounter requirement gating
- imported-source provenance/confidence/diagnostics
- separate candidate match review
- explicit ambiguous attention messaging
- finalize messaging that reflects merge-vs-new behavior

S04 should likely use this as the aesthetic benchmark for adjacent screens instead of redesigning it from scratch.

### 3) Person detail and sync status are the milestone-close trust surfaces
`PersonDetailView.swift` and `SyncStatusView.swift` carry the “after save / after sync” product truth. They are the right places to prove that Bento is not just for entry flows; it also supports inspectable continuity and attention-state review.

### 4) Proof should be assembled around truthful surfaces, not historical plan commands
The most reliable integrated command remains:
- `bash scripts/verify-s01-live-continuity.sh`

The strongest mobile UI tests currently explored are:
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`

S04 should use real-executing commands against those surfaces and explicitly record whether any broader relaunch proof is still red or has been replaced.

### 5) Web already has reusable Bento primitives
The companion route architecture already supports a shared shell (`BentoAppFrame`, `BentoShell`) and reusable content cards (`BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPanel`, `BentoPill`, `BentoTimeline`). S04 should reuse these to align people/continuity views rather than adding route-specific class soups.

## Skill Discovery

Directly relevant technologies for this slice are SwiftUI, Next.js/App Router, and design tokens/component systems.

### Installed / available from system prompt
- **Installed:** `frontend-design` — highly relevant for premium Bento direction on touched product surfaces.
- **Installed:** `building-components` — relevant for reusable component/token extraction and accessibility-safe primitives.
- **Installed:** `swiftui` — relevant because S04 touches SwiftUI screens directly.
- **Installed:** `vercel-react-best-practices` — relevant if web companion routes/components are materially updated.

### Additional promising skills found (not installed)
- **SwiftUI:** `avdlee/swiftui-agent-skill@swiftui-expert-skill` — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` (8.1K installs)
- **SwiftUI:** `twostraws/swiftui-agent-skill@swiftui-pro` — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` (2.9K installs)
- **Next.js/App Router:** `wshobson/agents@nextjs-app-router-patterns` — `npx skills add wshobson/agents@nextjs-app-router-patterns` (7.9K installs)
- **Next.js/App Router:** `sickn33/antigravity-awesome-skills@nextjs-best-practices` — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` (2.9K installs)
- **Design tokens:** `dylanfeltus/skills@design-tokens` — `npx skills add dylanfeltus/skills@design-tokens` (78 installs)

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | built-in `swiftui` | installed |
| UI/visual design | built-in `frontend-design` | installed |
| Component systems / tokens | built-in `building-components` | installed |
| React / Next.js performance | built-in `vercel-react-best-practices` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available |
| Design tokens | `dylanfeltus/skills@design-tokens` | available |

## No Current Need for Context7 Docs

No unfamiliar third-party library surfaced during this research pass that required `resolve_library` / `get_library_docs`. The slice mainly depends on first-party SwiftUI code, internal Bento primitives, and a straightforward Next.js/App Router-style companion structure already legible from source.

## Research Targets for Execution

When implementing S04, prioritize investigation and verification in this order:

1. **Mobile touched surfaces**
   - `CaptureHomeView.swift`
   - `DraftReviewView.swift`
   - `PeopleHomeView.swift`
   - `PersonDetailView.swift`
   - `SyncStatusView.swift`
   - `CirclesHomeView.swift`

2. **Web touched surfaces**
   - people overview / person detail / sync-adjacent companion routes using the same seam as `circles/page.tsx`
   - `web-companion/components/bento-shell.tsx`
   - `web-companion/components/bento-primitives.tsx`
   - `web-companion/lib/data/people.ts`
   - `web-companion/lib/data/live-people.ts`

3. **Proof surfaces**
   - `scripts/verify-s01-live-continuity.sh`
   - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
   - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
   - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`

## Sources

- M002 roadmap, context, requirements, and decisions (preloaded project context)
- `~/.gsd/agent/extensions/gsd/templates/research.md`
- `~/.gsd/agent/skills/frontend-design/SKILL.md`
- `~/.agents/skills/building-components/SKILL.md`
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `scripts/verify-s01-live-continuity.sh`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/lib/data/people.ts`
- `web-companion/lib/data/live-people.ts`
- `web-companion/lib/auth/session.ts`
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
