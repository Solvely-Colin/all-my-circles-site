# S04 — Research

**Date:** 2026-03-12

## Summary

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

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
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

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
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
