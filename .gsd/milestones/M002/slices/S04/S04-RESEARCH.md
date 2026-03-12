# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports the still-open execution story around **R019** and **R020**, plus the preserved review-quality surfaces from **R021**. The slice is not greenfield. Most of the Bento system and much of the touched UI already exist in both SwiftUI and the web companion, but the milestone still depends on *truthful assembled proof* rather than visual polish alone. Research therefore needs to focus less on inventing a new design language and more on confirming which shared primitives, runtime seams, and verification surfaces are authoritative enough to carry milestone-close evidence.

The codebase already reflects the intended direction: SwiftUI uses a shared `BentoTheme` plus `BentoCard`/`BentoSection`/`BentoFieldSurface`, while the Next.js companion mirrors that with `app/globals.css`, `bento-shell.tsx`, and `bento-primitives.tsx`. The main implementation risk is not whether Bento can be drawn, but whether refreshed screens accidentally weaken stable IDs, semantic structure, or persisted trust/diagnostic seams established in S01-S03. The main proof risk is also unchanged from prior slices: the most trustworthy executed proof remains `scripts/verify-s01-live-continuity.sh`, while targeted iOS `xcodebuild -only-testing` continues to be a caveat-prone surface and older mobile ambiguous-review / relaunch paths remain fragile.

## Recommendation

Take S04 as a **system assembly and proof-hardening slice**, not a pure styling slice.

Recommended approach:
1. Reuse the existing Bento token layers on both platforms instead of creating any second design abstraction.
2. Keep refreshed work attached to the already-touched M002 screens only: capture home, draft review, people home/detail, circles, sync, plus web people/detail/circles shell.
3. Treat the persisted draft match state, saved person detail projection, sync metadata, and live web continuity errors as the source of truth; style around them, do not replace them.
4. Anchor milestone-close evidence on the already trustworthy proof surfaces:
   - `bash scripts/verify-s01-live-continuity.sh`
   - executing imported-source / detail mobile tests
   - web node-runner continuity/contract tests
   - browser/UAT checks for the local companion
5. Keep milestone-close language explicit that **R020 is still vulnerable** unless direct execution proves the relaunch and targeted-selection caveats are gone.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium styling across iOS screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the approved warm-paper / graphite / evergreen Bento palette and spacing contract from `DESIGN_DIRECTION.md`. |
| Shared premium styling across web routes | `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx` | Already mirrors the same shell, tokens, and hierarchy used by the touched companion routes. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal executable proof surface from S01; separates mobile, web, and smoke phases truthfully. |
| Saved merge/source/detail inspection | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `PersonDetailView.swift` | S03 established this as the authoritative saved-memory truth surface; avoids re-deriving merge/source state in the view. |
| Draft trust/match inspection | `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState` rendered in `DraftReviewView.swift` | S03 already separated import trust vs match trust; S04 should preserve that distinction. |
| Web companion continuity data seam | `web-companion/lib/data/people.ts` and `web-companion/lib/data/live-people.ts` | Keeps seed/live runtime selection explicit and avoids creating a style-only fake data boundary. |

## Active Requirements This Slice Owns or Supports

### Direct owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: `M002/S04`
  - Research target: whether the touched mobile + web surfaces actually share one coherent Bento system, and what constraints preserve that without breaking proof.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Supporting slice: `M002/S04`
  - Research target: what proof surfaces remain authoritative after the UI refresh, and how not to regress the live mobile/backend/web seam.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Supporting slice: `M002/S04`
  - Research target: what remains unresolved from S01/S03, what commands are trustworthy, and what caveats must remain explicit.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Supporting slice: `M002/S04`
  - Research target: how the refreshed review/detail surfaces preserve source confidence, diagnostics, and match trust without flattening them into cosmetic UI.

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical SwiftUI token layer. It directly matches `DESIGN_DIRECTION.md`: warm paper canvas, elevated/subtle surfaces, evergreen accent, support blue, warm ochre, restrained success/warning/danger tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI primitives for cards, sections, confidence pills, and field surfaces. Reuse this instead of per-screen backgrounds or borders.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-composed. Important pattern: one hero/status area, then grouped launcher content, while preserving entry accessibility IDs like `quickAddEntryLink`, `emailSignatureEntryLink`, `phoneContactsEntryLink`.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — key S03 truth surface. It is already structured into separate sections for identity, encounter context, import trust, match trust, diagnostics, and finalize. This separation is a product requirement, not just layout.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — shows the intended mobile hierarchy: hero, optional recovery, recall, then recent/results/empty sections. It preserves recovery and recall identifiers used by UI tests.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory surface for encounter history, merge continuity, and source capture summaries. Important because S03 explicitly moved proof away from raw store internals toward this projection.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already uses Bento hero/details/failure/retry composition and surfaces failure metadata from `SyncStatusViewModel` without adding a parallel debug layer.
- `web-companion/app/globals.css` — shared web token layer. Mirrors the same palette and hierarchy as SwiftUI; includes the warm shell background, halo treatment, topbar, card, pill, panel, timeline, and responsive grid primitives.
- `web-companion/components/bento-shell.tsx` — shared route frame for App Router pages. Use this instead of route-local hero wrappers.
- `web-companion/components/bento-primitives.tsx` — shared web card/metric/list/status/pill/timeline primitives for people/detail/circles routes.
- `web-companion/app/(app)/people/page.tsx` — already assembled around `renderPeoplePage()` using existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams. Design work must not alter those seams or the semantic content the contract tests inspect.
- `web-companion/app/(app)/people/[id]/page.tsx` — assembled person detail route. Important pattern: it keeps merged profile, timeline continuity, and source continuity clearly separate.
- `web-companion/lib/data/people.ts` — authoritative seed/live routing layer for companion data. Important constraint: `live-continuity` seed and `AMC_WEB_CONTINUITY_RUNTIME=live` still select real hosted reads.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — contract-level web proof that checks sync badge, failure metadata, recent people, circles, search hits, and person detail continuity. Any S04 route changes must preserve these truths.
- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — already defines the truthful S04 proof boundary and explicitly states that screenshot-only or selector-only replacements are not acceptable proof.
- `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md` — indicates the slice was closed as **partial**, not fully green, due to still-red mobile ambiguous-review paths even after the Bento refresh.

## Constraints

- **Do not weaken the authoritative runtime seams.** S04 consumes S01 live mobile/backend/web continuity, S02 imported-source provenance, and S03 persisted match/detail truth surfaces. It should style and compose around them, not replace them.
- **R020 remains partially open.** S01 recorded the unresolved relaunch recovery regression and the `-only-testing` 0-executed false-green risk. S03 confirmed targeted selector discovery is still fragile. S04 must preserve honest caveat language unless direct execution retires it.
- **Only the touched M002 surfaces are in scope.** The design refresh is intentionally attached to real product screens, not a project-wide visual rewrite.
- **Local-first remains a hard product constraint.** Backend availability cannot become a prerequisite for first-use capture; design work cannot imply live backend dependence for core capture use.
- **Import trust and match trust must stay separate.** This is a real UX and verification decision from D047, not a cosmetic preference.
- **Use existing accessibility identifiers.** SwiftUI `accessibilityIdentifier(_:)` is the canonical test hook for automated UI tests; changing or collapsing IDs will damage proof surfaces. Apple docs confirm identifiers are intended specifically for testing.
- **Keep web shell structure in App Router root layout/global CSS.** Next.js App Router docs confirm global CSS belongs in the root layout and the root layout must define the top-level `html`/`body` structure. The current companion already follows this correctly.

## Common Pitfalls

- **Flattening trust surfaces into one summary card** — Avoid merging import confidence, duplicate-match uncertainty, and finalize readiness into one “smart” panel. S03 intentionally separated them, and tests rely on stable hooks in those regions.
- **Treating the Bento refresh as proof** — A nicer UI does not retire R020. Keep using executed tests and the continuity script as proof, and call out red mobile paths explicitly.
- **Breaking accessibility/test hooks during restyling** — Preserve IDs like `reviewCurrentDraftLink`, `draftReviewTitle`, `recoveredDraftRow`, `peopleRecallQueryField`, and detail/source IDs in `PersonDetailView`.
- **Adding route-local web styling instead of shared primitives** — Reuse `BentoShell` and `bento-primitives` so the companion remains one system instead of three bespoke pages.
- **Over-coloring the interface** — `DESIGN_DIRECTION.md` explicitly warns against neon-heavy, gradient-heavy, or too-many-pills aesthetics. The current tokens intentionally restrain accent usage.
- **Assuming `npm run test:e2e` is browser E2E** — S01 established that in this repo, the truthful executable web proof is still node-runner based. Do not design research or closeout language as if a Playwright-style browser harness exists by default.

## Open Risks

- The biggest unresolved proof risk is still **mobile verification reliability**, not design implementation. S04 summary shows targeted mobile verification remained red due to ambiguous imported-draft finalize and seeded ambiguous-review entry failures.
- The remaining S01 relaunch recovery regression may still undermine milestone-close confidence if someone overstates R020 as retired.
- There is a risk of drifting into cosmetic churn because so much Bento work already exists. Remaining work must stay attached to visible, user-meaningful flows and milestone-close proof.
- Web shell consistency is relatively strong; mobile capture/review/recovery states are more fragile because they are closely tied to persisted draft and UI-test seed behavior.

## Technology / Framework Research Notes

### SwiftUI
- Apple documents `accessibilityIdentifier(_:)` as a testing-only identifier and the correct mechanism for UI test targeting.
- SwiftUI `onChange(of:)` is the right pattern for persisting edits from form state back into the model/view model, which matches the existing `DraftReviewView` implementation.
- `ScrollView` supports `scrollDismissesKeyboard(_:)`; this is a relevant enhancement opportunity for dense review forms, though not required for S04 proof.

### Next.js App Router
- Root layouts must define `<html>` and `<body>`.
- Global CSS should be imported in the root layout to apply across all routes.
- The current web companion architecture already matches the recommended App Router pattern for a shared shell and route composition.

## Skills Discovered

Installed or already available in system context:

| Technology | Skill | Status |
|------------|-------|--------|
| UI/frontend design | `frontend-design` | installed / available |
| SwiftUI | `swiftui` | installed / available |

Promising additional skills found via `npx skills find` (do not install yet):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | found — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | found — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | found — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | found — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| iOS design system | `pproenca/dot-skills@ios-design-system` | found — install with `npx skills add pproenca/dot-skills@ios-design-system` |

## Slice-Specific Research Conclusions

1. **R024 is structurally ready.** The shared Bento system is already present on both platforms, and the palette/tokens faithfully implement `DESIGN_DIRECTION.md`.
2. **S04 should not create new proof surfaces unless they are lightweight and semantic.** Existing plan guidance is correct: preserve shell/layout assertions, contract checks, and stable IDs; avoid screenshot baselines or fake preview harnesses.
3. **The authoritative saved-memory truth surface for design work is `PersonDetailSnapshot` + `PersonDetailView`, not raw persistence.** This was a deliberate S03 shift and should continue.
4. **The authoritative review truth surface is persisted draft state projected through `DraftReviewView`.** Any styling changes must preserve this projection model.
5. **Milestone-close language must continue separating validated continuity (R019) from still-open UI-proof reliability (R020).** The preexisting S04 summary already models the right honesty standard.

## Sources

- Existing Bento token and composition system across touched mobile/web surfaces (source: repository code in `AllMyCircles/Features/Shared/Bento/*`, `web-companion/app/globals.css`, `web-companion/components/*`)
- Slice proof boundary, must-haves, and explicit R020 caveat language (source: `.gsd/milestones/M002/slices/S04/S04-PLAN.md`)
- Actual partial closeout state and remaining mobile failures (source: `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`)
- Bento palette and restraint guidance (source: `DESIGN_DIRECTION.md`)
- SwiftUI testing identifiers and view change patterns (source: Apple SwiftUI docs via Context7, `/websites/developer_apple_swiftui`)
- Next.js App Router root layout and global CSS patterns (source: Next.js docs via Context7, `/vercel/next.js`)
