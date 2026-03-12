# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The codebase is already partially shifted into a Bento system on both iOS and web, but the implementation is uneven: shared tokens and card primitives exist, several touched mobile surfaces already use them, and the web companion has a coherent Bento shell plus primitives. That means S04 should **finish and prove** an existing design-system direction rather than invent a second refresh layer.

The biggest slice risk is not styling mechanics; it is **truthful assembled proof**. S01/S03 both record that the highest-confidence integration proof is still `scripts/verify-s01-live-continuity.sh`, while targeted iOS `xcodebuild -only-testing` selectors remain capable of false-green `Executed 0 tests` output. S04 research should therefore treat milestone proof as a composition problem: combine the real hosted continuity script with broader iOS UI commands and visible Bento-touched surfaces, and explicitly avoid claiming selector-based proof unless test execution is confirmed.

On implementation shape, the safest path is to extend the existing Bento tokens/components across the actual M002 surfaces already touched by S02/S03: mobile capture launcher, draft review, sync status, person detail, and recall-adjacent People surfaces; plus web people overview, person detail, and circles pages. The existing files already encode durable trust surfaces and stable accessibility identifiers from S03. S04 should preserve those identifiers and data seams while improving hierarchy, spacing, hero treatment, and consistency.

## Active Requirement Targeting

### Owned by S04
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary slice owner.
  - Must be proven on real user-facing mobile and web surfaces, not just token files or screenshots.

### Supported by S04
- **R019 — Production-ready backend continuity**
  - S04 should use the already-real hosted continuity seam during final assembled proof and avoid regressing it while styling touched surfaces.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must retire or truthfully replace the remaining caveated milestone proof story, especially the selector/discovery quirk and the unresolved relaunch regression if still present.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should preserve and visually strengthen the S03 trust surfaces rather than compress them into simpler styling that hides ambiguity, diagnostics, or merge state.

## Recommendation

Take a **finish-the-system, don’t-replatform** approach:

1. **Reuse the existing Bento primitives and tokens** on both platforms rather than creating new one-off styling abstractions.
2. **Style only the real M002 touched flows**: capture home, draft review, person detail, sync status, recall/people, and the equivalent web companion pages.
3. **Keep observability visible**: import trust, match trust, sync attention, merge outcome, and source continuity must remain explicit, because R010/R021/R019 proof depends on them.
4. **Treat verification as a first-class deliverable**: final proof should pair the live continuity script with explicit UI verification that actually executes, and should call out any remaining non-executing selectors instead of hiding them.

This matches the established codebase patterns and avoids the main failure modes of S04: cosmetic churn, duplicated design systems, and fake-green milestone proof.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS Bento visual language | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` | Already aligned to `DESIGN_DIRECTION.md`, already used in touched M002 screens, and keeps S04 from fragmenting the token system. |
| Shared web Bento frame and primitives | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | The web companion already has a coherent shell, tone model, and tokenized CSS vars; extending this is safer than per-page styling. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | S01/S03 both identify this as the most trustworthy executed integration proof surface. |
| Saved-memory truth surfaces | `PeopleOrganizationViewModel.PersonDetailSnapshot`, merge/source summaries | S03 already moved durable truth here; S04 should style and verify these surfaces instead of reading store internals directly. |
| Match-trust review behavior | `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState`, `DraftReviewView` stable identifiers | These are the authoritative, persisted review surfaces from S03 and should not be re-derived in UI-only code. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: restrained neutral foundation, deep evergreen accent, warm support tone, calm hierarchy, semantic restraint, and “one hero area per screen.”
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token source already mirroring the design direction palette, spacing, radius, confidence, and status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS primitives for hero cards, sections, field surfaces, and confidence badges. S04 should deepen these rather than bypass them.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled and a clear M002-touched launcher surface. Good candidate for premium hierarchy polish, but the entrypoint identifiers must remain stable.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already structured around distinct trust zones: identity, encounter context, import trust, match trust, diagnostics, finalize. S04 should preserve this separation per D047.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already Bento-composed and includes the People recovery row that matters for the lingering relaunch-proof caveat.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merged-history, source continuity, and encounter timeline with Bento surfaces and stable identifiers. Ideal for final premium pass and assembled proof.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled and explicitly exposes retry/failure visibility. S04 should make it feel premium without reducing diagnosability.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — authoritative mobile read-model projection for recent people, recall results, detail snapshots, circle summaries, and merge/source continuity. S04 should consume this view-model, not create alternative presentation truth.
- `web-companion/components/bento-shell.tsx` — shared app frame and top bar. A strong web foundation already exists; page-level churn should be minimized.
- `web-companion/components/bento-primitives.tsx` — shared web card/pill/panel/timeline primitives. Follow these instead of ad hoc page markup.
- `web-companion/app/globals.css` — CSS tokens and layout primitives already map closely to `DESIGN_DIRECTION.md`; the design work is mostly extension/refinement rather than fresh invention.
- `web-companion/app/(app)/people/page.tsx` — current overview page already expresses sync, recent people, search results, and companion-surface navigation in Bento language.
- `web-companion/app/(app)/people/[id]/page.tsx` — current detail page already preserves timeline and source continuity on the existing read-model seam.
- `web-companion/app/(app)/circles/page.tsx` — current circles page already shares shell/tokens; useful for milestone-level “assembled” consistency proof.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still contains the unresolved relaunch recovery regression from S01; this is central to S04 proof planning.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — authoritative recall UI proof surface for People tab and result navigation.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — authoritative sync UI proof surface for healthy vs attention states.

## Constraints

- **Do not invent a second design system.** The repo already has Bento tokens/primitives on iOS and web; S04 should consolidate them.
- **Do not collapse trust surfaces.** S03 explicitly separated import trust and match trust in `DraftReviewView`; S04 styling must preserve that distinction.
- **Do not bypass read-model seams.** Web pages still need to read via `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles`.
- **Do not bypass local-first behavior.** Mobile UI work must not make backend availability a prerequisite for core capture/review paths.
- **Do not treat `-only-testing` green output as proof unless execution is confirmed.** S01/S03 explicitly document false-green `Executed 0 tests` behavior.
- **One hero per screen remains the intended design direction.** `DESIGN_DIRECTION.md` warns against many competing highlights, loud gradients, or over-colored pills.
- **Failure visibility is non-negotiable.** Sync failure codes, match ambiguity, and import diagnostics are part of validated trust requirements and must stay inspectable.

## Common Pitfalls

- **Cosmetic restyling without user-facing assembly proof** — Avoid by pairing design work with explicit verification across mobile capture/recall/sync and web companion routes.
- **Over-coloring the Bento system** — The design doc explicitly rejects neon/gradient-heavy AI styling. Keep color for emphasis, not wallpaper.
- **Flattening all pills/cards into the same visual weight** — The system depends on hierarchy: hero vs section vs field surface vs warning/attention states.
- **Breaking UI tests by renaming identifiers during polish** — Existing identifiers in capture, sync, person detail, and recall tests are part of the verification contract.
- **Styling over authoritative state** — S03 moved truth into persisted draft match state and projected person detail snapshots; S04 should not re-derive behavior in views.
- **Assuming web `test:e2e` is browser-based** — S01 established that the truthful executable web proof surfaces are node tests routed through `scripts/run-tests.mjs`.

## Verification and Proof Implications

### Most trustworthy existing proof surface
- `bash scripts/verify-s01-live-continuity.sh`
  - Runs mobile hosted contract coverage, web live continuity integration, and smoke checks.
  - Best available milestone integration proof for R019.

### Mobile UI proof surfaces S04 should rely on carefully
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - One test passes (`testQuickAddReviewBlocksFinalizeUntilRequirementsPass`), one relaunch recovery test is still recorded as failing in S01 summary.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - Good surface for recall flow and navigation proof.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - Good surface for sync attention-state proof.

### Milestone-proof research conclusion
S04 should likely close with a proof package that distinguishes:
- **real executed hosted continuity proof** via `scripts/verify-s01-live-continuity.sh`
- **real executed mobile UI proof** via broad or class-name commands that actually execute tests
- **explicit caveat retirement or truthful replacement** for any remaining selector-discovery quirks

A likely milestone-close wording risk is claiming “full-surface green” while relying on targeted selectors that report `Executed 0 tests`. S04 should either repair this completely or define a stronger truthful replacement command contract.

## Web Implementation Notes

- The web companion already uses a **tokenized CSS-variable architecture** in `web-companion/app/globals.css`, which aligns with the Bento design requirement.
- The shell and route pages are server-rendered async functions with data fetching parallelized using `Promise.all` in the overview pages — this already aligns with the installed `vercel-react-best-practices` guidance around parallel data fetching.
- `package.json` shows `test` and `test:e2e` both route through `node scripts/run-tests.mjs`; S04 should preserve this truthful contract.
- The current web surfaces already cover `/people`, `/people/[id]`, and `/circles`, which is enough for milestone assembly proof without inventing broader workspace scope.

## iOS Implementation Notes

- The iOS Bento system currently uses `SwiftUI` + shared theme enums and view primitives rather than environment-driven design tokens. That is acceptable for S04 if changes stay incremental.
- `CaptureHomeView`, `DraftReviewView`, `SyncStatusView`, `PersonDetailView`, `PeopleHomeView`, and `CirclesHomeView` already reference `BentoTheme`; S04 should use these as the primary “touched surfaces” cluster.
- `DraftReviewView` is the most sensitive screen because it carries both M002 intelligence trust and finalization blockers. Any visual refactor there must preserve:
  - `draftFinalizeButton`
  - import diagnostics card identifiers
  - match candidate card/action identifiers
  - ambiguous review identifiers
  - processing/finalize state labels
- `PeopleHomeView` includes `recoveredDraftRow`, which is still relevant to the open relaunch recovery caveat and must remain inspectable.
- `PersonDetailView` already exposes source continuity and merge outcome. That makes it a strong milestone proof surface because it demonstrates assembled post-save truth rather than just capture-time styling.

## Skill Discovery

Installed skills directly relevant to this slice:
- **frontend-design** — installed; use for premium UI direction and anti-generic styling decisions.
- **swiftui** — installed; relevant to the iOS SwiftUI surfaces in this slice.
- **vercel-react-best-practices** — installed; relevant to `web-companion` Next/React route and component work.
- **playwright-dev** — installed, but only indirectly relevant here because the repo’s truthful web proof is currently node-test-based, not browser-E2E-based.

Promising external skills discovered (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |

## Open Risks

- The unresolved capture relaunch regression from S01 may still block clean milestone-close R020 proof if S04 does not fix or truthfully replace it.
- The generated-project/Xcode selector quirk may still cause non-executing targeted commands to look green; S04 proof can fail honestly even if code changes are correct.
- Because many M002 surfaces are already partially Bento-styled, S04 risks becoming subjective “design churn” unless it ties changes to shared tokens, hierarchy consistency, and assembled proof artifacts.
- Web/mobile Bento parity can drift if tokens evolve independently; both currently use the same palette conceptually, but there is no enforced shared source of truth.
- If S04 introduces too much visual emphasis, more colored hero blocks, more pills, or stronger halos, it will violate the root direction’s restraint and premium goal.

## Sources

- Slice ownership, milestone goals, and proof responsibilities (source: preloaded `M002-ROADMAP.md`, `M002-CONTEXT.md`, `REQUIREMENTS.md`)
- Live continuity proof boundaries, unresolved relaunch regression, and selector false-green risk (source: preloaded `S01-SUMMARY.md`)
- Imported-source review and saved-source continuity surfaces to carry into S04 (source: preloaded `S02-SUMMARY.md`)
- Persisted match-trust and saved-detail truth surfaces to preserve in S04 (source: preloaded `S03-SUMMARY.md`)
- Premium Bento design direction, palette, hierarchy, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Existing iOS token/primitives and touched mobile surfaces (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing mobile UI test surfaces for capture, recall, and sync (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Existing web Bento shell/primitives/pages and route-test contract (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/package.json`)
- Research template structure (source: `~/.gsd/agent/extensions/gsd/templates/research.md`)
- Installed design skill guidance (source: `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`)
- External skill discovery for SwiftUI and Next.js (source query: `SwiftUI`, `Next.js` via `npx skills find ...`)
