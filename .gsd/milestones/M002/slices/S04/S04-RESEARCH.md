# M002 / S04 — Research

**Date:** 2026-03-12

## Summary

S04 owns **R024** directly and supports **R019** and **R020** at milestone assembly time, with secondary support for the already-validated **R021** truth surfaces. In practice, that means the slice is not pure styling work. It must prove that the Bento refresh wraps the existing live continuity, imported-source review, conservative matching, and saved-memory detail seams without weakening any of the inspection hooks or accidentally hiding the still-open mobile proof caveats.

The codebase already contains the core Bento system on both platforms. On iOS, `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift` define a warm-paper / graphite / evergreen token set and reusable section, card, field, and confidence surfaces. On web, `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx` implement the same hierarchy with route-level Bento shells and shared card/pill/panel primitives. Most of the S04 execution risk is therefore **not** “how do we invent a design system,” but rather: 1) keeping the touched screens visually coherent across mobile and web, 2) preserving stable accessibility identifiers and semantic content used by tests, and 3) closing the milestone honestly even though the broader R020 proof gap is still partially open.

The strongest recommendation is to treat S04 as an **assembly-and-proof slice with constrained design work**. Reuse the existing Bento primitives, keep one hero/status moment per screen, preserve the S02/S03 trust-surface separation, and anchor verification on the already trustworthy executed surfaces: `scripts/verify-s01-live-continuity.sh`, the additional-ingestion UI suite, the people-detail projection tests, and the web continuity tests. Do not claim R020 is retired unless the relaunch and targeted-selector issues are directly re-executed and actually green.

## Slice Requirement Ownership

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owning slice.
  - Scope includes the touched mobile surfaces and relevant web companion routes.

### Supporting requirements this slice must protect and truthfully report
- **R019 — Production-ready backend continuity**
  - S04 supports this by ensuring the refreshed assembly does not regress the hosted mobile/backend/web continuity seam proven in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports this by using truthful proof surfaces and by explicitly documenting what still fails or remains selector-fragile.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve the visible review/detail truth surfaces rather than flatten them into decorative UI.

## Recommendation

Take a **preserve-and-compose** approach:

1. Reuse the existing Bento token/primitives layer on both platforms instead of inventing a second visual system.
2. Keep the S03 trust architecture intact:
   - import trust separate from match trust in `DraftReviewView`
   - saved merge/source/encounter continuity visible in `PersonDetailView`
   - sync failure visibility preserved in `SyncStatusView`
3. Treat test identifiers and semantic copy as product contract, not implementation detail.
4. Use `bash scripts/verify-s01-live-continuity.sh` as the highest-signal integration check.
5. Continue to state the unresolved mobile caveats plainly:
   - `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`
   - Xcode `-only-testing` selector/discovery false-green behavior

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-screen mobile Bento styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already matches `DESIGN_DIRECTION.md` and is wired into touched screens. |
| Web Bento shell/layout | `web-companion/app/globals.css` + `components/bento-shell.tsx` + `components/bento-primitives.tsx` | Already establishes the premium shell and shared tokens across companion routes. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the most trustworthy multi-phase proof surface from S01 and should remain the top regression signal. |
| Review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 established separate import-trust and match-trust sections with stable identifiers; reusing this is safer than redesigning the information architecture. |
| Saved merge/source continuity projection | `PeopleOrganizationViewModel.PersonDetailSnapshot` rendered in `PersonDetailView.swift` and web detail routes | S03 made these the authoritative user-facing truth surfaces; S04 should style around them rather than re-derive state. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction. Key constraints: premium, calm, restrained, warm-editorial light theme, graphite dark theme, deep evergreen accent, warm support color, no generic AI gradients or neon-green-led brand experience.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS token contract. Mirrors the palette from `DESIGN_DIRECTION.md` almost exactly, including canvas/elevated/subtle surfaces, evergreen/support/warm accents, and semantic status colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI primitives for cards, sections, confidence badges, and field surfaces. Reuse for any new screen composition rather than local ad hoc stacks/backgrounds.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses one emphasized hero plus grouped launcher sections. Best reference for Bento launcher hierarchy and stable entrypoint IDs like `quickAddEntryLink`, `emailSignatureEntryLink`, `linkedInURLImportEntryLink`, and `phoneContactsEntryLink`.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — highest-risk S04 mobile screen because it carries the most truth surfaces. It already preserves:
  - `draftSourceProvenanceTitle`
  - `draftSourceProvenanceValue`
  - `draftMatchSectionTitle`
  - `draftMatchGuidanceText`
  - `draftMatchKeepSeparateAction`
  - `draftFinalizeButton`
  These should be considered test-contract IDs.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — contains the recovery row (`recoveredDraftRow`), recall search field (`peopleRecallQueryField`), recent people IDs, and recall results IDs. This is also the screen implicated in the relaunch recovery caveat from S01.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory truth surface for encounter history, source capture summaries, and merge outcome summaries. Preserve IDs like `personDetailEvent`, `personDetailSource_*`, `personDetailMergeOutcome`.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync proof surface with `syncStatusBadge`, `syncAccountModeLabel`, `syncPendingCountLabel`, `syncFailurePhaseLabel`, `syncFailureCodeLabel`, and `syncRetryButton`.
- `web-companion/app/globals.css` — web token contract. Important observations:
  - uses CSS variables that mirror mobile Bento tokens
  - already supports dark mode with `prefers-color-scheme`
  - includes premium shell effects (halos, subtle gradients, restrained shadows)
  - no obvious over-branding or neon-heavy styling drift
- `web-companion/components/bento-shell.tsx` — shared app frame and route shell; central place to preserve consistent topbar, halo, and hero layout.
- `web-companion/components/bento-primitives.tsx` — primitive library for section headers, status cards, metric cards, list cards, pills, panels, and timelines. Prefer extending here rather than styling route-local one-offs.
- `web-companion/app/(app)/people/page.tsx` — people overview route already reads on the existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams while presenting Bento hierarchy.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route already preserves merged timeline/source continuity through `getPersonDetail`.
- `web-companion/app/(app)/circles/page.tsx` — circles route already keeps the session/read-model seam intact while matching the Bento shell.

## Verification Surfaces To Trust

### High-confidence / authoritative
- `bash scripts/verify-s01-live-continuity.sh`
  - strongest milestone-level integration signal
  - phase-separated mobile/web/smoke output
  - specifically called out as authoritative in S01/S03 forward intelligence
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - best mobile end-to-end proof for new source entrypoints and S03 match review surfaces
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - stable proof for sync status UI semantics and visible failure state
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - stable proof for people recall/search/detail navigation semantics
- `web-companion/src/__tests__/people-live-continuity.test.js`
  - real executable hosted web continuity proof, even if plan naming still refers to `.integration.tsx`
- `cd web-companion && npm run test:e2e -- live-continuity`
  - truthful in this repo because it maps into the existing node test runner rather than a fake browser harness

### Lower-confidence / caveated
- Xcode targeted `-only-testing` commands using class-path forms such as `AllMyCirclesUITests/Capture/...`
  - known to produce `Executed 0 tests`
  - should never be used as sole proof
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`
  - still explicitly red from S01 summary
  - tied to unstable People recovery / relaunch anchor exposure

## Constraints

- **Do not re-derive product truth in the UI layer.** S03 explicitly moved matching authority into `RelationshipMemoryStore` and saved-memory truth into projected person-detail snapshots.
- **Do not collapse trust surfaces.** `DraftReviewView` must keep import trust and match trust separate; this is both a UX decision and a testability contract from D047.
- **Do not replace diagnostics with cosmetics.** Persisted diagnostics, failure codes, confidence summaries, and merge outcome summaries must remain visible after the Bento refresh.
- **Do not overstate milestone proof.** The milestone still carries open R020 caveats unless direct execution proves otherwise.
- **Web pages must stay on existing session/data seams.** `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `getPersonDetail`, and `getCircles` are the boundaries to preserve.
- **Local-first remains non-negotiable.** Nothing in S04 should make premium UI dependent on backend availability or hide local-only/failure states.

## Common Pitfalls

- **Breaking accessibility identifiers during visual cleanup** — Many S04-touched screens are already under UI test. Renaming identifiers like `draftFinalizeButton`, `peopleRecallQueryField`, `recoveredDraftRow`, or `syncStatusBadge` will create false regressions.
- **Blending import trust and match trust into one card** — This would violate S03’s review-separation decision and weaken user trust plus UI-test inspectability.
- **Using selector-green results as proof** — A passing `xcodebuild` line that reports `Executed 0 tests` is not trustworthy and must be called out explicitly.
- **Over-heroing every screen** — `DESIGN_DIRECTION.md` explicitly recommends one premium hero area per screen. The current Bento implementation already follows this reasonably well; adding more hero-like sections would create visual churn and reduce clarity.
- **Web shell drift from mobile tokens** — The CSS variables in `web-companion/app/globals.css` already mirror the SwiftUI tokens closely. Changing one side without the other will weaken the “assembled milestone proof” claim.
- **Treating placeholder UAT as complete evidence** — `.gsd/milestones/M002/slices/S04/S04-UAT.md` is currently a doctor-generated placeholder and is not meaningful proof.

## Open Risks

- **R020 remains partially unresolved at milestone-close.** The S01 relaunch recovery regression is still open, and targeted Xcode discovery remains fragile.
- **People recovery remains a fragile surface.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` still depends on `recoveredDraftRow` appearing after relaunch; this is the known unresolved mobile proof gap.
- **Ambiguous-review paths are brittle.** S03 forward intelligence already flags targeted selection fragility; S04 must be careful not to disrupt `draftMatchKeepSeparateAction`, candidate cards, or ambiguous messaging.
- **Companion proof naming mismatch may mislead future agents.** The plan references `.integration.tsx` while the executable live-continuity proof surface is `web-companion/src/__tests__/people-live-continuity.test.js`, routed through the node runner.
- **UAT artifact quality is currently weak.** `S04-UAT.md` is a placeholder and should not be mistaken for completed human validation.

## Skill Discovery

### Installed skills directly relevant
- **frontend-design** — available / installed
  - Relevant because S04 is a premium UI refresh across mobile/web surfaces.
- **design-motion-principles** — available / installed
  - Relevant if motion or interaction refinement becomes part of Bento finishing work; especially useful for auditing whether any new motion is too loud for a calm productivity tool.
- **swiftui** — available / installed
  - Directly relevant for the iOS SwiftUI screens and component system.
- **vercel-react-best-practices** — available / installed
  - Relevant to the Next.js/React companion routes, though this slice is more visual-system than performance-focused.

### Additional promising skills found (not installed)

| Technology | Skill | Status | Install command |
|------------|-------|--------|-----------------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | promising | `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | promising | `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | promising | `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | promising | `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Design systems | `refoundai/lenny-skills@design-systems` | promising | `npx skills add refoundai/lenny-skills@design-systems` |

## Professional Skill Guidance For This Slice

If skills are used during execution, the best fit is:
- **Primary:** `frontend-design` for premium cross-surface composition choices
- **Platform-specific:** `swiftui` for iOS implementation details
- **Optional audit pass:** `design-motion-principles` only if S04 introduces or refines motion; current code appears more layout/token focused than animation-heavy

## Implementation Constraints From Research

1. **The Bento design system is already materially implemented.** S04 should refine and preserve it, not restart it.
2. **The unresolved S01 caveat is still real.** `recoveredDraftRow` relaunch visibility remains the main known failing anchor.
3. **The strongest web contract is semantic, not pixel-baseline based.** Keep route titles, panels, badges, and continuity content semantic and testable.
4. **The strongest mobile contract is identifier-based and persisted-state based.** Preserve IDs and persisted trust surfaces; avoid view-local inference.
5. **Human/UAT evidence is currently under-specified in-repo.** A real UAT script/checklist is needed if S04 completion is to be treated as rigorous.

## Suggested Execution Focus

1. Audit touched screens for any Bento inconsistencies rather than broad restyling.
2. Preserve all stable IDs on mobile review/detail/sync/people screens.
3. Preserve web route semantics and data seams while tightening shared shell consistency.
4. Run `bash scripts/verify-s01-live-continuity.sh` before and after any risky assembly changes.
5. If milestone-close artifacts are updated, explicitly separate:
   - what remains proven for **R019**
   - what is visually/materially achieved for **R024**
   - what remains unresolved for **R020**

## Sources

- Design direction and token constraints from local project docs (source: `DESIGN_DIRECTION.md`)
- iOS Bento token/primitives and touched screen implementations (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`, `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/People/Views/CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web Bento shell/primitives and touched routes (source: `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Verification caveats and authoritative proof surfaces (source: preloaded S01, S02, S03 summaries; `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`; `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`; `AllMyCirclesUITests/People/ContextualRecallUITests.swift`; `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`; `scripts/verify-s01-live-continuity.sh`)
- Research template and installed-skill guidance (source: `~/.gsd/agent/extensions/gsd/templates/research.md`, installed skill files, and `npx skills find` results for SwiftUI, Next.js, and design systems)
