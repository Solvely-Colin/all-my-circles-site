# S04 — Research

**Date:** 2026-03-12

## Summary

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
S04 owns **R024** directly and supports milestone-close proof for **R019** and the already-validated-but-still-fragile proof surfaces around **R021**. This slice should not invent new product behavior. Its job is to assemble the milestone into one coherent premium system across the touched iOS and web surfaces while preserving the truthful runtime seams, trust-state separation, and diagnostics established in S01-S03.

The strongest approach is to treat S04 as a **composition and proof-hardening slice**, not a visual rewrite. The design direction is already explicit: warm editorial paper in light mode, graphite/emerald restraint in dark mode, one dominant hero/status moment per screen, and premium feel coming from hierarchy, spacing, materials, and restraint rather than gradients or color noise. The implementation should therefore centralize shared Bento tokens/primitives first, then recompose the touched mobile and web screens around those primitives while keeping existing accessibility IDs, persisted truth surfaces, and continuity contracts intact.

The main execution risk is not visual implementation; it is **verification honesty**. S04 inherits two real caveats from prior slices: the unresolved relaunch regression and the `xcodebuild -only-testing` selector quirk that can report green with `Executed 0 tests`. Slice closeout must therefore stay anchored to the already-executing proof surfaces: `scripts/verify-s01-live-continuity.sh`, the executing imported-source UI/detail tests, and the web continuity contract/live tests. If mobile targeted verification stays red or ambiguous, S04 must still ship the refresh honestly and record the exact boundary instead of pretending R020 is retired.

## Recommendation

Take a **shared-system-first Bento refresh** approach:

1. Build or extend shared Bento tokens/primitives on both platforms from the existing design-direction palette.
2. Refresh only the **M002-touched** mobile and web screens named in the plan.
3. Preserve all existing truth surfaces from S01-S03:
   - imported-source diagnostics
   - match-trust vs import-trust separation
   - saved source/merge continuity projections
   - sync attention/failure/retry state
4. Keep browser/web continuity on the existing `people.ts` / `live-people.ts` seam and keep mobile views as projections of persisted/store-owned state rather than creating view-local interpretation layers.
5. Close the slice with **truthful assembled proof**, explicitly separating what is proven for R024 and continuity support from what remains open under R020.

This is the right approach because the repo already has the right architectural seams. S04 does not need a new design framework or a parallel verification harness; it needs disciplined reuse of the existing boundaries with a higher-quality visual composition layer.
=======
=======
>>>>>>> gsd/M002/S04
S04 is the primary owner of **R024 (Bento-guided premium UI refresh for M002 surfaces)** and a supporting slice for the still-active milestone-close requirements **R019 (production-ready backend continuity)**, **R020 (stable full-surface verification for capture, recall, and sync)**, and **R021 (higher-quality capture review, enrichment, and draft confidence handling)**. After inspecting the repo and running the current proof scripts, this slice is not a greenfield design/proof effort anymore. The codebase already contains a real Bento theme layer on iOS, refreshed mobile capture/review/people/detail/sync surfaces, refreshed web companion pages, and milestone-close proof wrappers that now pass on this machine with real executed tests.

The actual research finding is that S04’s biggest remaining risk is **truthfulness and closure hygiene**, not missing core implementation. The decision log and task summaries for S04 are current and coherent, but the slice-level summary and UAT files are still doctor placeholders, and `.gsd/STATE.md` / `.gsd/PROJECT.md` are stale relative to the observed repo state. There is also a smaller but real product-quality gap: several entry screens (`QuickAddView`, `ScanImportView`, `EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`) and `CirclesHomeView` still use stock `Form`/`List` styling, and `RootView` still wraps the refreshed capture surface in a plain diagnostic shell. So the Bento system exists, but the premium feel is not fully end-to-end.

## Recommendation

Treat S04 as **research-confirmed assembly work that is mostly implemented but not truthfully closed**.

If the next execution pass is meant to finish S04, the best path is:
1. preserve the existing proof boundaries rather than replacing them,
2. document them truthfully at slice/project level,
3. finish the last visually inconsistent mobile surfaces if the user wants the “premium” requirement to feel complete in actual navigation,
4. avoid over-claiming what the web and live-continuity tests prove.

Concretely: keep `scripts/verify-m002-mobile-surfaces.sh`, `scripts/verify-m002-assembled.sh`, and `scripts/verify-s01-live-continuity.sh` as the authoritative proof surface; replace placeholder `S04-SUMMARY.md` and `S04-UAT.md`; update `.gsd/STATE.md` and `.gsd/PROJECT.md`; and, if additional polish is warranted before close, extend the existing Bento primitives into the remaining stock import/scan/quick-add/circles/root-shell views instead of inventing another styling path. Do **not** rewrite the proof harness or pretend the web coverage is browser E2E or a full production-hosted round-trip when it is actually a truthful render/data-contract surface plus local-server preview.
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
S04 is the **primary owner of R024 (Bento-guided premium UI refresh for M002 surfaces)** and a **supporting slice for R019, R020, and R021**. After inspecting the current repo, this slice is **not greenfield**: there is already a real SwiftUI Bento theme layer, refreshed mobile capture/review/people/detail/sync surfaces, refreshed web companion pages, explicit M002 verification scripts, and S04 task summaries that describe completed implementation work. The biggest research surprise was not “what is missing,” but **how much S04 already exists in code while slice-close artifacts are still inconsistent**.

The second major surprise is that the current proof story is **partially implemented but not currently stable on this machine**. `bash scripts/verify-m002-assembled.sh` no longer fails because of missing S04 UI hooks or missing web shell contracts; the **web contract passes**, and the first mobile UI phase (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) also passes with real execution. The current blocker is simulator orchestration: subsequent iOS phases and the S01 mobile live-backend contract fail with `FBSOpenApplicationServiceErrorDomain` / `Application failed preflight checks` / `Busy` while launching the simulator test runner. That means S04’s current risk is less about missing design system code and more about **truthful milestone-close proof remaining vulnerable to simulator-state instability**.

## Recommendation

Treat S04 as **assembly-hardening and closure-hygiene work**, not as a blank-slate design slice.

Recommended execution order:
1. **Preserve the existing seams**: keep `AllMyCircles/Design/BentoTheme.swift`, `renderPeopleSyncCompanion`, `scripts/verify-m002-mobile-surfaces.sh`, and `scripts/verify-m002-assembled.sh` as the base instead of rewriting them.
2. **Fix proof stability before re-planning UI work**: the strongest current evidence is that the remaining blocker is simulator runner launch reliability, not absent UI identifiers or missing Bento surfaces.
3. **Close artifact drift truthfully**: replace placeholder `S04-SUMMARY.md` and `S04-UAT.md`, then sync `.gsd/STATE.md` and `.gsd/PROJECT.md` to the actual repo state.
4. **Only then decide if more visual polish is required**: if the user wants a more fully premium feel, extend the existing Bento primitives into the remaining stock views (`QuickAddView`, `ScanImportView`, `EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`, `CirclesHomeView`, and possibly the diagnostic wrapper in `RootView`) instead of inventing a second styling path.

In short: **don’t hand-roll a new design system and don’t over-claim proof that is currently simulator-brittle**. The right next move is to stabilize or route around the simulator launch issue, then finish the artifact/story cleanup around work that is already mostly present.

## Key Surprises

- **S04 is already materially implemented** in both app and web code, despite M002 roadmap context still presenting it as incomplete.
- **The web S04 proof is green right now**; the current failures are concentrated in iOS simulator launch behavior, not the Next/web contract.
- **The first mobile relaunch-recovery phase passes with executed tests**, which means the old “missing premium hook” story in earlier task summaries is no longer the live issue.
- **Slice-close artifacts are inconsistent**: `S04-SUMMARY.md` and `S04-UAT.md` are still doctor placeholders even though task summaries are detailed and current.
- **Several entry views are still stock Form/List UIs**, so the Bento refresh is real but not fully end-to-end across every touched navigation step.
>>>>>>> gsd/M002/S04

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
| Cross-surface premium styling | Existing Bento direction in `DESIGN_DIRECTION.md` plus shared Bento token files/primitives | Keeps iOS and web visually aligned without ad hoc per-screen styling drift |
| Mobile truth-state rendering | `CaptureFlowViewModel`, `PeopleOrganizationViewModel.PersonDetailSnapshot`, `SyncStatusViewModel`, and store-owned diagnostics | Avoids re-deriving trust or merge state in views and preserves prior proof surfaces |
| Web continuity rendering | `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` through existing route composition | Prevents the refresh from bypassing the proven continuity seam |
| Final milestone proof | `scripts/verify-s01-live-continuity.sh` plus existing targeted mobile/web tests | Already the highest-signal truthful proof boundary in the repo |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm paper light theme, graphite/dark theme, evergreen accent, restrained support/warm tones, one premium hero area per screen, and premium feel via spacing/hierarchy rather than loud color.
- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — explicit slice boundary, touched files, proof commands, and honesty rules around the relaunch regression and selector quirk.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — codifies the design-direction palette for SwiftUI with mirrored light/dark tokens and semantic confidence/status tones.
- `web-companion/app/globals.css` — mirrored CSS token contract for the same Bento palette, shell treatment, card hierarchy, typography, and status tones on the companion web app.
- `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md` — establishes the truthful S04 proof boundary: hosted continuity script, executing imported-source UI surface, people-detail projection tests, and existing web continuity tests only.
- `.gsd/milestones/M002/slices/S04/tasks/T02-SUMMARY.md` — confirms the correct visual-system pattern: build low-level shared primitives first and migrate existing status/field components onto them without changing semantics or IDs.
- `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md` — warns that mobile Bento work can compile and still leave verification red because the real blocker is the ambiguous-match/review path, not the visual layer itself.
- `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md` — confirms the correct web pattern: preserve App Router/data seams and layer premium composition around them; local `server.mjs` may mirror the shell for truthful browser verification but must not become a new source of truth.
- `.gsd/milestones/M002/slices/S04/tasks/T05-SUMMARY.md` — defines the milestone-close truth boundary: hosted continuity and assembled web proof green; mobile ambiguous-review and historical relaunch/selector caveats still open.

## Constraints

- S04 directly owns **R024** and supports **R019** and **R021**, but it does **not** get to claim R020 closed unless the known mobile relaunch/selector issues are actually retired by execution.
- The refresh must stay attached to real product surfaces and reusable components, per M002 context and D032; no screenshot-only polish or one-off preview scaffolding.
- Mobile views must continue projecting persisted/store-owned truth from `RelationshipMemoryStore`, `CaptureFlowViewModel`, and `PeopleOrganizationViewModel` rather than introducing view-local matching, source, or continuity logic.
- Web routes must remain on the established continuity seam via `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts`; the Bento refresh cannot bypass those contracts.
- Existing accessibility identifiers and semantic hooks used by UI proof surfaces must be preserved through the visual refresh.
- The repo’s truthful proof surface for hosted continuity remains `bash scripts/verify-s01-live-continuity.sh`; S04 should treat that as authoritative before relying on noisy targeted selector output.

## Common Pitfalls

- **Confusing visual completeness with proof completeness** — A Bento refresh can look finished while the mobile proof boundary is still red. Keep the closeout language tied to executed verification, not to appearance.
- **Breaking stable UI hooks during layout recomposition** — Replacing `List` with `ScrollView`/cards is fine, but only if IDs and semantic anchors like draft trust/match/finalize hooks remain intact.
- **Collapsing trust surfaces into one “pretty” summary** — Import trust, match trust, merge continuity, and sync attention must remain separate inspectable surfaces because that separation is part of S03’s validated behavior.
- **Creating page-local web data logic during refresh** — Route modules should keep composing around the existing read-model/session seam instead of re-fetching or reshaping continuity data ad hoc.
- **Using selector-only green output as proof** — `Executed 0 tests` is not real verification in this repo. Always check whether tests actually ran.

## Open Risks

- The ambiguous-match mobile path can keep S04’s targeted mobile regression red even when the Bento implementation is correct.
- The historical `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` regression remains an open milestone caveat and can still complicate milestone-close proof language.
- Web/browser verification can drift from route truth if `server.mjs` falls behind the App Router composition, so any local verification mirror must stay deliberately aligned.
- If new Bento wrappers introduce subtle semantic or hierarchy drift, the UI may feel more premium while actually weakening inspectability or accessibility.
=======
=======
>>>>>>> gsd/M002/S04
| Mobile Bento styling primitives | `AllMyCircles/Design/BentoTheme.swift` | Already defines the shared palette, card, pill, button, and field seams used across refreshed screens. |
| Milestone-close executed-test enforcement | `scripts/verify-m002-mobile-surfaces.sh` | Already rejects `Executed 0 tests` and names failing phases directly. |
| Assembled mobile + web + continuity proof | `scripts/verify-m002-assembled.sh` | Already composes mobile premium surface proof, web companion contract proof, and S01 continuity regression. |
| Web presentation proof contract | `web-companion/src/support/renderPeopleSyncCompanion.ts` | Keeps shell/section/detail semantics out of the underlying data adapters while giving tests a stable UI-facing contract. |
| Draft trust and match inspection surfaces | `DraftReviewView` + persisted `ContactDraft` match/import fields | S03 already separated import trust from match trust; S04 should reuse that instead of collapsing cues into one card. |

## Existing Code and Patterns

- `AllMyCircles/Design/BentoTheme.swift` — authoritative SwiftUI Bento seam. Reuse this instead of per-screen tint/background overrides.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled and shows the intended hero/card/pill hierarchy for capture entry.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already embodies the S03/S04 trust surface separation and stable proof identifiers (`draftReviewHeroCard`, `draftReviewTrustStack`, `draftFinalizeCard`).
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — refreshed recall surface with hero, recovery, recall, results, and empty-state cards; a good pattern for remaining mobile list screens.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — refreshed identity hero and card-based memberships/history/source continuity; the saved-memory truth surface S03 said S04 should use.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — refreshed continuity hero plus explicit attention/recovery cards; preserves R010-style failure visibility.
- `AllMyCircles/Features/Capture/Views/QuickAddView.swift` — still stock `Form` UI and visually outside the Bento system.
- `AllMyCircles/Features/Capture/Views/ScanImportView.swift` — still stock `Form` UI and a likely weak point if S04 is judged on whole-flow feel.
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift` — still stock `Form` UI; functional but not premium.
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` — same issue; retains good diagnostics but not shared styling.
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` — same issue; deterministic permissions seam is good, but presentation is still default.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — still stock `List` UI even though web circles and people/detail are refreshed.
- `AllMyCircles/App/RootView.swift` — tab structure is stable, but the Capture tab still wraps the Bento screen in a plain debug/diagnostic `VStack`, which weakens the assembled premium impression.
- `web-companion/app/globals.css` — authoritative web token/layout/card styling seam for the Bento-like workspace shell.
- `web-companion/app/(app)/people/page.tsx` — refreshed people workspace shell with sync and recall sections.
- `web-companion/app/(app)/circles/page.tsx` — refreshed circles shell.
- `web-companion/app/(app)/people/[id]/page.tsx` — refreshed person detail shell.
- `web-companion/server.mjs` — local preview server that injects the same global CSS as the route components; useful when visually checking the web companion locally.
- `scripts/verify-m002-mobile-surfaces.sh` — authoritative mobile proof wrapper using direct suite/test selectors.
- `scripts/verify-m002-assembled.sh` — authoritative milestone-close wrapper.
- `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md` through `T04-SUMMARY.md` — the most trustworthy artifact trail for what S04 actually implemented and verified.

## Constraints

- **Requirement ownership:** S04 primarily owns **R024** and supports **R019**, **R020**, and **R021**. Research and any follow-on execution should stay inside those boundaries.
- **Local-first must remain intact:** M001/M002 decisions still prohibit making backend availability a prerequisite for first-use capture.
- **Truthful proof matters more than broad proof:** the direct suite selectors used by `verify-m002-mobile-surfaces.sh` are the trustworthy path; older subgroup `-only-testing` selector shapes were known to produce false-green `Executed 0 tests` runs.
- **The Xcode project is generated:** `project.yml` is authoritative. New Swift files require `xcodegen generate`; patching the pbxproj directly is the wrong workflow.
- **Web proof is not browser E2E by default:** the executable web verification surface is Node render/data-contract tests (`renderPeopleSyncCompanion`, `people-live-continuity`, `people-sync-continuity`) plus optional local-server/browser spot checks.
- **Live continuity proof is still bounded:** the hosted continuity seam is real and verified, but it is intentionally narrow and explicit, not a blanket proof of every relationship-memory entity in a live production environment.
- **Current Bento implementation is light-theme-only:** `BentoTheme.swift` hardcodes fixed colors and does not yet follow the design doc’s semantic/dark-mode guidance.

## Common Pitfalls

- **Treating checked S04 plan tasks as automatically truthful completion** — `S04-PLAN.md` and task summaries look real, but `S04-SUMMARY.md` and `S04-UAT.md` are still placeholders. Closeout artifacts are not coherent yet.
- **Claiming “full premium refresh” too broadly** — core capture/review/people/detail/sync screens are refreshed, but Quick Add, Scan Import, all three additional import entry screens, Circles Home, and the Capture tab shell are still visually stock.
- **Breaking stable proof identifiers while polishing** — S01–S04 proof relies on identifiers like `draftReviewHeroCard`, `peopleRecallHeroCard`, `syncStatusHeroCard`, `personDetailIdentityHeroCard`, and `recoveredDraftRow`.
- **Collapsing import trust and match trust back together** — S03 deliberately separated those cues in `DraftReviewView`; keep that separation when refining design.
- **Overstating the web proof level** — the current passing tests prove the shared read-model/presentation contract, not browser automation across a deployed authenticated workspace.
- **Overstating the live backend proof level** — the passing continuity scripts prove the live adapter seams and structured failure behavior, not an all-entity production backend certification.
- **Ignoring generated-project behavior** — adding a new Swift file without regenerating the project can make a correct implementation look missing or broken.

## Open Risks

- The biggest near-term risk is **artifact drift**: future planning can easily misread S04 because the task summaries and decisions say “done” while slice/project/state artifacts still say “not closed” or “placeholder.”
- The remaining unstyled mobile entry screens can still undercut **R024** in human judgment even though the proof scripts are green.
- The hardcoded light Bento palette may create later friction if M003+ expects dark mode, semantic Apple colors, or accessibility contrast behavior from the design system.
- The authoritative mobile proof boundary intentionally excludes the flaky quick-add finalize gate. That is a valid truthful choice, but future agents could misread it as full coverage of every capture path unless it is written down clearly.
- The web companion’s current “premium” shell is real, but still relatively thin. If later workspace work expands rapidly, the current helper-based `shell` / `sections` / `detailPanels` contract may need a stronger shared view-model or server-component seam.
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
| Shared iOS Bento tokens and components | `AllMyCircles/Design/BentoTheme.swift` | Already defines the palette, tone system, cards, pills, button styles, and field styling used across refreshed screens. |
| Draft review trust-surface structure | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Already preserves the S03 separation between import trust and match trust with stable identifiers used by proof. |
| Web premium-shell proof contract | `web-companion/src/support/renderPeopleSyncCompanion.ts` | Already exposes `shell`, `sections`, and `detailPanels` without polluting lower-level data adapters. |
| Executed-test enforcement | `scripts/verify-m002-mobile-surfaces.sh` | Already rejects `Executed 0 tests` and reports named failing phases. |
| Milestone-close assembly proof | `scripts/verify-m002-assembled.sh` | Already composes mobile proof, web contract proof, and S01 continuity regression into one command surface. |
| Generated-project source registration | `project.yml` + `xcodegen generate` | The project is generated; adding Swift files any other way will drift or fail silently. |

## Existing Code and Patterns

- `AllMyCircles/Design/BentoTheme.swift` — authoritative SwiftUI Bento seam. Reuse it; do not add a parallel per-screen styling approach.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses the intended hero/card/pill hierarchy for capture entry.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already expresses the core S04 review structure and preserves stable proof identifiers like `draftReviewHeroCard`, `draftReviewTrustStack`, and `draftFinalizeCard`.
- `AllMyCircles/Features/Capture/Views/Components/ConfidenceFieldRow.swift` — reusable field-row pattern tied into Bento tone semantics.
- `AllMyCircles/Features/Capture/Views/Components/ValidationStatusCard.swift` — status/failure surface that keeps R010-style diagnostics visible inside the refreshed UI.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — good pattern for recall hero, recovery, empty states, and result cards.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — good pattern for saved-memory hero, encounter history, source continuity, and merge-outcome presentation.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — authoritative sync/attention surface and good example of keeping failure visibility premium but explicit.
- `web-companion/app/globals.css` — authoritative web Bento token/layout layer for the current workspace shell.
- `web-companion/app/(app)/people/page.tsx` — refreshed people workspace shell.
- `web-companion/app/(app)/people/[id]/page.tsx` — refreshed person detail shell.
- `web-companion/app/(app)/circles/page.tsx` — refreshed circles shell.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — stable presentation contract for tests (`shell`, `sections`, `detailPanels`).
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` and `web-companion/src/__tests__/people-live-continuity.test.js` — the truthful current web proof surfaces.
- `scripts/verify-m002-mobile-surfaces.sh` — currently the most important mobile verification seam, but it is vulnerable to simulator-launch instability between phases.
- `scripts/verify-m002-assembled.sh` — milestone-close orchestrator; currently fails because of mobile simulator launch behavior, not web contract regressions.
- `scripts/verify-s01-live-continuity.sh` — still the authoritative hosted continuity regression surface, but its mobile phase currently suffers from the same simulator launch issue.

### Still visually inconsistent / likely follow-up surfaces

- `AllMyCircles/Features/Capture/Views/QuickAddView.swift` — still stock `Form` UI.
- `AllMyCircles/Features/Capture/Views/ScanImportView.swift` — still stock `Form` UI.
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift` — still stock `Form` UI.
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` — still stock `Form` UI.
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` — still stock `Form` UI.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — still stock `List` UI.
- `AllMyCircles/App/RootView.swift` — Capture tab still sits inside a plain diagnostic wrapper showing bootstrap state.

### Artifact drift to fix before calling the slice closed

- `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md` — still a doctor placeholder.
- `.gsd/milestones/M002/slices/S04/S04-UAT.md` — still a doctor placeholder.
- `.gsd/STATE.md` — says M002 is complete at the slice level, but does not reflect current S04 proof instability.
- `.gsd/PROJECT.md` — still describes S04 as remaining work even though substantial S04 code exists.

## Constraints

- **Requirement boundary:** S04 primarily owns **R024** and supports **R019**, **R020**, and **R021**. Research and any follow-on execution should stay inside those requirements.
- **Local-first is still non-negotiable:** backend continuity cannot become a prerequisite for first-use capture.
- **Truthful proof beats broad proof:** the repo already established that older subgroup `-only-testing` selector shapes can false-green; direct executed-test proof remains the correct direction.
- **The Xcode project is generated:** `project.yml` is authoritative, and new Swift files require regeneration with `xcodegen generate`.
- **Current web proof is node/render-contract based:** do not describe it as broad browser E2E unless that is explicitly added later.
- **Current hosted continuity proof is bounded:** it is real, but still intentionally scoped to the supported mobile/web continuity seam.
- **The current Bento system is light-theme-first:** `BentoTheme.swift` hardcodes the warm paper / evergreen palette and does not yet implement the design doc’s dark-mode guidance.
- **Stable accessibility identifiers are part of the contract:** design polish must preserve IDs like `draftReviewHeroCard`, `draftReviewTrustStack`, `draftFinalizeCard`, `peopleRecallHeroCard`, `personDetailIdentityHeroCard`, `syncStatusHeroCard`, `syncAttentionCard`, and `recoveredDraftRow`.
- **Simulator launch stability is now the gating operational constraint:** current proof can fail before test logic runs because the simulator refuses to launch the test runner with `Busy` / preflight-check errors.

## Common Pitfalls

- **Assuming S04 is still mostly missing** — much of it is already present in code; the live problem is proof stability and artifact coherence.
- **Assuming S04 is already safely closed** — slice-level summary/UAT artifacts are still placeholders, and current simulator behavior makes the proof story non-green.
- **Breaking proof IDs while polishing** — the current UI tests depend on existing identifiers and surfaced copy.
- **Rewriting the proof harness instead of stabilizing it** — the current scripts already encode the right boundaries; they mainly need reliable simulator execution.
- **Over-claiming the web proof level** — current web proof is contract/render-level plus optional local preview, not a full authenticated browser regression suite.
- **Over-claiming live continuity** — current hosted continuity proof is real but bounded; it is not blanket certification of all relationship-memory entities.
- **Ignoring the remaining stock screens** — human judgment on R024 may still suffer if those flows remain visually default.

## Open Risks

- **Primary risk: simulator-state instability blocks truthful closure.** Right now `scripts/verify-m002-assembled.sh` fails because later iOS phases and S01 mobile live-backend tests cannot reliably launch the simulator runner after or alongside other phases.
- **Artifact drift risk:** future planning can easily misread the repo because task summaries say S04 work was done while slice summary/UAT remain placeholders.
- **Human-judgment risk on R024:** remaining stock import/entry/circles/root-shell views can still make the milestone feel partially refreshed instead of fully assembled.
- **Future design-system risk:** the current Bento implementation is not yet semantic/dark-mode aware, which may become a problem in later milestones.
- **Proof-boundary misunderstanding risk:** the authoritative mobile wrapper does not cover every capture path equally; future agents could mistake “assembled proof” for broader UI coverage than currently exists.
>>>>>>> gsd/M002/S04

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
| Web/mobile UI refresh | `frontend-design` | installed |
| Shared component/system work | `building-components` | installed |
| SwiftUI app surfaces | `swiftui` | installed |
| React/Next performance/layout discipline | `vercel-react-best-practices` | installed |
| SwiftUI design system | `wshobson/agents@mobile-ios-design` | available |
| SwiftUI UI patterns | `dimillian/skills@swiftui-ui-patterns` | available |
| iOS HIG design | `wondelai/skills@ios-hig-design` | available |

## Sources

- Bento palette, restraint rules, typography, hero/card guidance, and “one premium hero area per screen” rule (source: `DESIGN_DIRECTION.md`)
- Slice ownership, touched files, verification list, and proof-boundary caveats (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- SwiftUI Bento token implementation already mirrors the design-direction palette and semantic tones (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`)
- Web global CSS already mirrors the same Bento token hierarchy and shell/card primitives (source: `web-companion/app/globals.css`)
- Truthful S04 verification boundary and caveat policy (source: `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md`)
- Shared-primitives-first implementation pattern for the refresh (source: `.gsd/milestones/M002/slices/S04/tasks/T02-SUMMARY.md`)
- Mobile refresh risk is primarily verification-path fragility, not Bento compilation/layout correctness (source: `.gsd/milestones/M002/slices/S04/tasks/T03-SUMMARY.md`)
- Web refresh must preserve route/data seams and may mirror the shell in `server.mjs` only for local verification (source: `.gsd/milestones/M002/slices/S04/tasks/T04-SUMMARY.md`)
- Final assembled milestone proof boundary: hosted continuity/web green, mobile ambiguous-review + relaunch/selector caveats still open (source: `.gsd/milestones/M002/slices/S04/tasks/T05-SUMMARY.md`)
=======
=======
>>>>>>> gsd/M002/S04
| SwiftUI / iOS app + XCTest | `swiftui` | installed |
| React / Next-style web workspace UI | `frontend-design` | installed |
| React / Next performance/review guidance | `vercel-react-best-practices` | installed |
| Design system / component primitives | `building-components` | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — promising external skill (`npx skills add wshobson/agents@nextjs-app-router-patterns`) |
| Design system patterns | `wshobson/agents@design-system-patterns` | available — promising external skill (`npx skills add wshobson/agents@design-system-patterns`) |

## Sources

- S04 owns **R024** and supports **R019/R020/R021** (source: preloaded `.gsd/REQUIREMENTS.md`)
- M002’s design direction expects a calm, premium Bento language with semantic Apple guidance and light/dark palettes (source: `DESIGN_DIRECTION.md`)
- The current iOS Bento implementation already exists through shared primitives and refreshed core screens (source: `AllMyCircles/Design/BentoTheme.swift`, `CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`)
- Several entry screens still remain stock `Form`/`List` UI and are the clearest remaining visual inconsistency (source: `QuickAddView.swift`, `ScanImportView.swift`, `EmailSignatureImportView.swift`, `LinkedInImportView.swift`, `PhoneContactImportView.swift`, `CirclesHomeView.swift`, `RootView.swift`)
- The authoritative S04 proof surfaces already exist and passed truthfully on this machine (source: `scripts/verify-m002-mobile-surfaces.sh`, `scripts/verify-m002-assembled.sh`, `scripts/verify-s01-live-continuity.sh`; commands run on 2026-03-12 and passed with executed tests)
- The web verification surface is a render/data-contract test layer plus optional local browser preview, not broad browser E2E (source: `web-companion/src/support/renderPeopleSyncCompanion.ts`, `people-sync-continuity.contract.tsx`, `people-live-continuity.test.js`, `server.mjs`)
- S04 decisions are current through D048–D054 and already encode the right proof and design boundaries (source: `.gsd/DECISIONS.md`)
- Slice/project/state artifacts are stale relative to the observed repo state (source: `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`, `.gsd/milestones/M002/slices/S04/S04-UAT.md`, `.gsd/STATE.md`, `.gsd/PROJECT.md`)
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
| SwiftUI / iOS app + XCTest | `swiftui` | installed |
| Frontend UI direction / premium design | `frontend-design` | installed |
| React / Next performance and review guidance | `vercel-react-best-practices` | installed |
| Reusable component and design-system patterns | `building-components` | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — found via `npx skills find "next.js app router"`; install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |

## Sources

- Requirement ownership and support mapping (source: preloaded `.gsd/REQUIREMENTS.md`)
- M002 Bento direction, palette, and design constraints (source: `DESIGN_DIRECTION.md`)
- S04 plan scope and intended proof contract (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- S04 task-level implementation and proof story (source: `.gsd/milestones/M002/slices/S04/tasks/T01-SUMMARY.md`, `T02-SUMMARY.md`, `T03-SUMMARY.md`, `T04-SUMMARY.md`)
- Shared iOS Bento design seam (source: `AllMyCircles/Design/BentoTheme.swift`)
- Refreshed mobile surfaces (source: `CaptureHomeView.swift`, `DraftReviewView.swift`, `ConfidenceFieldRow.swift`, `ValidationStatusCard.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `SyncStatusView.swift`)
- Remaining stock entry/circles/root-shell surfaces (source: `QuickAddView.swift`, `ScanImportView.swift`, `EmailSignatureImportView.swift`, `LinkedInImportView.swift`, `PhoneContactImportView.swift`, `CirclesHomeView.swift`, `RootView.swift`)
- Web shell and contract layer (source: `web-companion/app/globals.css`, `web-companion/app/layout.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/src/support/renderPeopleSyncCompanion.ts`)
- Current verification evidence:
  - `bash scripts/verify-m002-assembled.sh` — **failed on this run** because mobile phases after the first hit simulator `Busy` / preflight-check launch errors; web contract phase passed
  - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/ContextualRecallUITests` — **failed on this run** with simulator test-runner preflight-check / `Busy` launch failure
  - `bash scripts/verify-s01-live-continuity.sh` — **failed on this run** because the mobile live-backend contract phase hit the same simulator launch issue while both web phases passed
- External skill discovery for Next.js App Router (source: command output from `npx skills find "next.js app router"`)
>>>>>>> gsd/M002/S04
