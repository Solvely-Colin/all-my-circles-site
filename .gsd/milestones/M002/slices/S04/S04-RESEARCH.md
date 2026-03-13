# S04 — Research

**Date:** 2026-03-12

## Summary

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

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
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

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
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
