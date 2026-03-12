# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close proof and the visible Bento refresh across the M002 surfaces that were materially touched in S01–S03. From the active requirements set, this slice **owns R024** and **supports R019 and R020**. That means the research target is not just “make it prettier”; it is to prove that the refreshed mobile and web surfaces still tell the truth about continuity, review quality, matching, and sync state while presenting those flows through one coherent visual system.

The good news is that the codebase already contains a substantial Bento foundation on both iOS and web. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoConfidenceBadge` are already real shared primitives, and the major M002 touchpoints (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`) are already using them. On web, the app frame, hero shell, primitives, and tokenized CSS already exist and are applied to the People, Person Detail, and Circles routes. So S04 should not start by inventing a new design system. It should consolidate, tighten, and extend the existing Bento pattern language, then close the milestone with assembled proof that these surfaces work together across mobile + hosted continuity + web.

The main delivery risk is verification truthfulness, not component availability. S01 and S03 both recorded that targeted `xcodebuild -only-testing` remains capable of false-green `Executed 0 tests` output, and S01 still carries a real failing relaunch test (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`). S04 therefore needs a milestone-close proof strategy that explicitly distinguishes **real executed proof surfaces** from selector-only outputs. The highest-signal executable proof remains `scripts/verify-s01-live-continuity.sh`, while mobile UI proof should prefer class-name or broader suite commands that actually execute tests, plus artifact-backed inspection for the Bento surfaces.

## Recommendation

Take S04 as a **design-system consolidation + milestone assembly** slice, not a net-new UI rewrite.

Recommended execution shape:

1. **Consolidate the existing Bento language** across the touched iOS screens:
   - capture launcher
   - draft review
   - people home / recovery / recall
   - person detail
   - sync status
2. **Close visual gaps via shared primitives or styling rules**, not per-screen ad hoc restyling.
3. **Keep all existing observability and accessibility hooks stable** so the slice does not regress proof surfaces while polishing.
4. **Use the existing web Bento frame and primitives as the cross-surface anchor** and tighten parity with the iOS tone hierarchy instead of creating separate visual dialects.
5. **Assemble milestone proof around real runtime seams**:
   - hosted continuity script for R019 support
   - truthful mobile UI execution for touched screens
   - web route/test verification for refreshed companion surfaces
   - explicit note if any selector-based Xcode command still reports 0 executed tests

This approach fits the roadmap, honors D032, and avoids the biggest S04 failure mode: cosmetic churn that weakens trust surfaces or hides remaining proof caveats.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium card/surface styling on iOS | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Already defines the milestone’s card radius, gradients, borders, and section hierarchy. Reuse instead of adding new one-off containers. |
| Cross-screen iOS color/spacing semantics | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already encodes the design-direction palette and spacing/radius tokens for light/dark themes. |
| Web shell and page hero framing | `web-companion/components/bento-shell.tsx` | Already establishes the app frame, topbar, hero layout, and page-level hierarchy. |
| Web pills / status panels / list cards / timeline | `web-companion/components/bento-primitives.tsx` | Already gives reusable components for companion surfaces without inventing route-local markup patterns. |
| Hosted continuity milestone proof | `scripts/verify-s01-live-continuity.sh` | Still the most truthful executed integration surface for the live mobile/backend/web seam. |
| Match/review truth surfaces | `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState`, and `DraftValidationFailure.ambiguousMatchDecisionRequired` | S03 made persisted draft matching the authority. Do not re-derive match state in the UI for styling convenience. |
| Saved continuity truth surfaces | `PeopleOrganizationViewModel.PersonDetailSnapshot.sourceCaptureSummaries` and `.mergeOutcomeSummary` | These are already the durable surfaces for merged history and source continuity. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — canonical Bento direction: warm editorial paper in light mode, graphite/emerald in dark mode, restrained color, one premium hero per screen, calm hierarchy, limited pills.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — token source for palette, spacing, radius, confidence badges, and status tones. This is the primary iOS styling seam S04 should extend if needed.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS primitives for cards, sections, badges, and inset field surfaces. Prefer extending here over duplicating styling in individual views.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero + entry launcher composition. Good pattern for premium-but-calm navigation framing.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already separates Identity, Encounter context, Import trust, Match trust, Diagnostics, and Finalize into distinct Bento sections. This is the core S04 mobile trust surface.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already uses Bento structure for hero, recovery, recall, and results. Important because it includes the relaunch recovery anchor `recoveredDraftRow`.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects saved continuity via encounter history, merge continuity, and source captures. This is the milestone-close truth surface for S03 outcomes.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already renders sync state and retry/failure visibility using Bento hierarchy. Important support surface for R019/R020 proof.
- `web-companion/app/globals.css` — tokenized Bento CSS using the same palette direction as iOS, including halos, hero cards, panels, pills, and timeline styling.
- `web-companion/components/bento-shell.tsx` — shared app frame + shell. Use this as the route-level design consistency anchor.
- `web-companion/components/bento-primitives.tsx` — route-neutral web primitives for metrics, list cards, pills, panels, and timelines.
- `web-companion/app/(app)/people/page.tsx` — already shows the intended companion hierarchy: sync state hero, metrics, recent people, search results, companion surfaces.
- `web-companion/app/(app)/people/[id]/page.tsx` — already proves saved-detail continuity on web through identity, timeline, source continuity, and circle presence.
- `web-companion/app/(app)/circles/page.tsx` — already extends the Bento shell to circles with the same continuity-aware framing.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — critical because it contains the still-red relaunch recovery proof and the quick-add review/save path.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — real People-tab proof surface for recall and detail navigation.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — real sync-status proof surface for healthy/attention states.

## Active Requirements This Slice Owns or Supports

### Owns
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owning slice.
  - Scope should include the mobile and web surfaces materially touched by S01–S03, not unrelated global restyling.

### Supports
- **R019 — Production-ready backend continuity**
  - S04 does not own live continuity wiring, but it must preserve and visibly present truthful continuity state on refreshed screens.
  - The milestone-close proof should include hosted mobile/backend/web continuity on the supported S01 boundary.

- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 does not own the original harness fixes, but it must close with truthful proof and avoid claiming selector-based false greens as verification.
  - Remaining gaps from S01/S03 must be either fixed or explicitly replaced by stronger milestone proof.

## Constraints

- **Do not break the local-first truth boundary.** M002 still requires offline usefulness and visible attention states; S04 cannot restyle screens in ways that hide failure, ambiguity, or unfinished-draft recovery.
- **Do not invent a second design system.** The Bento tokens/primitives already exist on iOS and web; S04 should consolidate them.
- **Do not flatten trust surfaces.** S03 deliberately separated import trust and match trust in `DraftReviewView`; styling must preserve that distinction.
- **Do not bypass persisted truth surfaces for convenience.** Saved detail should keep reading from `PersonDetailSnapshot` and live/read-model seams, not duplicated view-local summaries.
- **Do not treat targeted `-only-testing` output as truthful proof when it reports `Executed 0 tests`.** This remains a known milestone risk.
- **The supported live hosted boundary is still intentionally narrow.** S01 proved contact/source-capture continuity, not a blanket live-write guarantee for all relationship entities.
- **Web styling should stay attached to existing route/data seams.** The People, Person Detail, and Circles routes already read via `getRecentPeople`, `searchPeople`, `getPersonDetail`, `getCircles`, and `getSyncPanel`.

## Common Pitfalls

- **Ad hoc restyling per screen** — Avoid adding bespoke padding, colors, or containers in individual views when the shared Bento primitives should be extended instead.
- **Making the refresh louder instead of more premium** — `DESIGN_DIRECTION.md` explicitly rejects neon/gradient-heavy AI aesthetics. The visual goal is calm, restrained, and expensive-feeling.
- **Collapsing all state into one hero card** — The design direction prefers one premium hero area per screen, with the rest of the page relying on structure, not saturation.
- **Overusing pills** — The direction explicitly warns against too many colored pills. Existing screens already use many; S04 should consider reducing visual competition, not increasing it.
- **Breaking UI tests by changing accessibility identifiers** — `quickAddEntryLink`, `recoveredDraftRow`, `draftFinalizeButton`, `peopleRecallQueryField`, `syncStatusBadge`, etc. are already test anchors and should be preserved.
- **Confusing design polish with proof completion** — S04 must close with executed milestone proof, not just screenshots or subjective styling notes.
- **Using selector-scoped Xcode commands as final evidence** — S01/S03 both documented false-green behavior here.

## Open Risks

- **Relaunch recovery remains a real blocker.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still explicitly red in S01 summary. If unchanged, S04 must either fix it or treat broader milestone proof as incomplete/caveated.
- **Targeted mobile UI verification remains fragile.** Even green targeted commands may report `Executed 0 tests`, which weakens R020 closeout if not handled honestly.
- **Cross-surface parity may still be more structural than perceptual.** iOS and web both use Bento primitives, but the hierarchy may still feel inconsistent unless S04 aligns hero emphasis, metrics, support panels, and density.
- **The web companion may still skew too “documentation dashboard.”** It uses strong primitives already, but some routes may need more editorial restraint and stronger information rhythm to feel truly premium.
- **Pill density and tone competition may undermine calmness.** Mobile and web both rely heavily on pills/badges. This is one of the clearest style-direction mismatch risks.

## Implementation Constraints / Slice Guidance

### iOS focus areas most worth tightening
- `DraftReviewView.swift`
  - This is the highest-value touched surface because it assembles S02 import trust + S03 match trust + finalize state.
  - Likely S04 wins: density reduction, clearer emphasis ordering, calmer diagnostics presentation, stronger finalize section hierarchy.
- `PeopleHomeView.swift`
  - Important because it combines recall, recovery, and saved/recent navigation.
  - S04 should preserve `recoveredDraftRow` and recall test anchors while improving hierarchy.
- `PersonDetailView.swift`
  - This is the best saved-truth inspection surface for merge outcome and source continuity.
  - Likely S04 wins: better scan rhythm in encounter/source sections; preserve identifiers.
- `SyncStatusView.swift`
  - Important support surface for continuity trust and failure visibility.
  - Avoid making failure details visually secondary or too collapsed.
- `CaptureHomeView.swift`
  - Already close to the target structure; likely needs refinement rather than redesign.

### Web focus areas most worth tightening
- `web-companion/app/(app)/people/page.tsx`
  - Best milestone landing page for assembled proof because it shows sync state, recent people, search, and navigation to detail/circles.
- `web-companion/app/(app)/people/[id]/page.tsx`
  - Best proof surface for saved merge/source/timeline continuity.
- `web-companion/app/(app)/circles/page.tsx`
  - Important for cross-route Bento coherence, though likely secondary to people/detail.
- `web-companion/app/globals.css`
  - Best shared seam for S04 polish. Avoid route-local styling drift.

## Verification Implications for S04

Milestone-close proof should prefer surfaces that actually execute and actually cover touched flows.

### Highest-trust proof surface
- `bash scripts/verify-s01-live-continuity.sh`
  - Still the most trustworthy executed integration proof for hosted continuity.
  - Best support evidence for R019 inside S04.

### Mobile UI proof surfaces to keep/use
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - Covers quick add review/save and relaunch recovery.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - Covers people home, recall, filters, and detail navigation.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - Covers sync visibility states.

### Important truthfulness rule
If any `xcodebuild -only-testing` command still reports `Executed 0 tests`, the slice-close evidence should not present it as proof. Use broader class-name or suite-level commands that actually execute, and record the distinction explicitly.

### Likely assembled S04 proof bundle
- real hosted continuity script pass
- executed mobile UI run(s) for capture / recall / sync on touched screens
- web route/test verification for people + person detail + circles
- artifact-backed evidence (screenshots or browser assertions) showing the Bento refresh on touched surfaces

## Skills Discovered

Installed/available in current environment:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend design | `frontend-design` | installed |
| Next.js / React performance patterns | `vercel-react-best-practices` | installed in system prompt list, but local skill file path not present at the probed path |
| Web quality audit | `web-quality-audit` | installed |
| Motion review | `design-motion-principles` | installed |

Promising not-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

These are relevant to S04 because the slice spans SwiftUI surfaces, Next.js App Router companion routes, and likely browser-based verification/artifact capture.

## Source Notes / What Research Changed

- The Bento refresh is **not greenfield**. The repo already has a meaningful shared Bento component/token system on both iOS and web.
- The main S04 implementation challenge is therefore **consolidation and proof**, not initial design-system creation.
- The biggest milestone-close risk remains **truthful verification**, especially around the known false-green targeted Xcode selector behavior and the still-red capture relaunch test.
- The best S04 design work will preserve and highlight the trust surfaces created in S02/S03 rather than smoothing them into generic cards.

## Sources

- Preloaded milestone roadmap/context/decisions/requirements and S01–S03 summaries (inlined by user)
- `DESIGN_DIRECTION.md`
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/globals.css`
- `scripts/verify-s01-live-continuity.sh`
- `~/.gsd/agent/extensions/gsd/templates/research.md`
- Installed skill file: `frontend-design`
- Skill discovery via `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, `npx skills find "Playwright"`
