# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and supports **R019 — Production-ready backend continuity** and **R020 — Stable full-surface verification for capture, recall, and sync**. Based on the current codebase, this slice should not invent a new design system or new runtime seams. The repo already has a meaningful Bento foundation on both iOS and web, plus real hosted continuity and review/match truth surfaces from S01–S03. The research conclusion is that S04 should focus on **assembling, tightening, and truthfully proving** the existing milestone flows across the touched surfaces rather than broadening scope.

The highest-leverage implementation path is to standardize around the existing Bento primitives (`BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface` on iOS; `BentoShell`, `Bento*` primitives on web), then audit the touched flow for visual consistency and verification coverage: capture launcher → review → saved person detail → sync status on iOS, plus people overview → person detail → circles on web. The main delivery risk is not absence of UI structure; it is that milestone-close proof could overclaim visual/system coherence while the still-fragile iOS targeted UI selector behavior and one relaunch regression remain unresolved or insufficiently replaced with stronger truthful proof.

## Recommendation

Take a **conservative assembly-first approach**:

1. **Do not hand-roll a second Bento layer.** Reuse and extend the shipped primitives/tokens already present in `AllMyCircles/Features/Shared/Bento/` and `web-companion/components/`.
2. **Treat S04 as a touched-surface coherence pass**, not a global redesign. Prioritize the exact milestone-critical surfaces already carrying M002 behavior:
   - iOS: `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, and likely `PeopleHomeView` recovery/recall surfaces because they are part of milestone proof and contain the unresolved relaunch/recall verification boundary.
   - web: `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, and `app/(app)/circles/page.tsx`.
3. **Close proof truthfully.** Because S04 supports R020 and the targeted `xcodebuild -only-testing` selector quirk still exists, milestone-close verification should rely on explicitly executed proof surfaces and call out what is and is not truly executed. `scripts/verify-s01-live-continuity.sh` remains the most trustworthy integrated proof surface.
4. **Use existing persisted truth surfaces for UI verification.** For review/matching, rely on `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState`, and saved `PersonDetailSnapshot` projections rather than restyling from inferred state.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium styling for iOS M002 screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the milestone palette, spacing, radius, status tones, and reusable card/field surfaces aligned to `DESIGN_DIRECTION.md`. |
| Shared premium styling for web companion routes | `web-companion/components/bento-shell.tsx` + `web-companion/components/bento-primitives.tsx` + `web-companion/app/globals.css` | Already provides a coherent shell, card, metric, panel, pill, and timeline vocabulary across the touched web routes. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the highest-signal executed integration proof and already reports mobile/web/smoke phases separately. |
| Review/match trust surfaces | `DraftReviewView` + persisted `ContactDraft` match state from S03 | Matching authority already lives below the UI; S04 should style/project it, not recreate logic client-side. |
| Web live-vs-seed continuity routing | `web-companion/lib/data/people.ts` + `web-companion/lib/data/live-people.ts` | S04 should preserve this seam and avoid styling changes that bypass or dilute the proven runtime selection contract. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction: warm editorial light theme, graphite dark theme, muted evergreen accent, restrained warm support color, fewer loud pills, one hero area per screen, premium/calm over flashy.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — direct tokenization of the design direction into colors, spacing, radii, confidence tones, and status tones. This should remain the iOS visual source of truth for S04.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS primitives (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`). S04 should extract more reuse from these rather than add bespoke screen-level ornamentation.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero + launcher structure for M002 import and scan entrypoints. Good S04 target for consistency tuning because it is the front door to all milestone capture flows.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — richest M002 mobile surface and best proof anchor for R021→R024 continuity. Already separates identity, encounter context, import trust, match trust, diagnostics, and finalize areas with stable identifiers.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory projection surface for merged outcome, encounter continuity, and source capture truth. S04 should preserve that inspectability while refining hierarchy and density.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already uses Bento hero/detail/retry sections and exposes S01 diagnostics. Important for S04 because R024 must coexist with R010/R019 failure visibility.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — although not called out explicitly in the slice summaries, this screen contains the recovery row and recall surfaces tied to the outstanding S01/S04 proof caveat. It is likely in-scope for milestone-close UX/proof coherence.
- `web-companion/components/bento-shell.tsx` — shared web app frame and hero shell. S04 should keep new routes or proof surfaces inside this shell instead of introducing route-local wrappers.
- `web-companion/components/bento-primitives.tsx` — web card/panel/pill/timeline vocabulary. Reuse as-is unless a gap is repeated across multiple routes.
- `web-companion/app/(app)/people/page.tsx` — current people overview already articulates sync state, recent people, search results, and route links inside Bento hierarchy while staying on `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route already expresses merged identity, grouped encounter continuity, and source captures through stable read-model data.
- `web-companion/app/(app)/circles/page.tsx` — circles route proves the Bento shell can span more than one route while keeping sync context visible.
- `web-companion/lib/data/people.ts` — authoritative seed/live seam for companion data. S04 visual work should not bypass these functions.
- `web-companion/lib/data/live-people.ts` — structured live continuity errors (`sync.live.config_missing`, `sync.live.fetch_failed`, `sync.live.invalid_payload`, `sync.live.continuity_unavailable`) that must remain visible in milestone proof.
- `web-companion/lib/auth/session.ts` — structured auth boundary (`auth.session.missing`) that should remain explicit in any assembled proof.

## Active Requirement Targeting

### R024 — owned by S04
Research implications:
- The core Bento palette/tokens already exist on both mobile and web; the risk is inconsistent application, not missing direction.
- S04 should prove the touched M002 surfaces share a coherent hierarchy, density, tone usage, and information architecture.
- The strongest candidate surfaces are the ones touched by S02 and S03 functionality plus continuity/failure UI from S01.

### R019 — supported by S04
Research implications:
- Milestone-close proof must include live continuity behavior, not just styled seed screens.
- Web routes and mobile sync UI must continue using the explicit live-vs-fake seams from S01.
- Design work must not hide or soften structured error states into visually premium but diagnostically vague copy.

### R020 — supported by S04
Research implications:
- S04 should not assume selector-targeted iOS UI commands are a truthful proof surface; S01 and S03 both record that some invocations return `Executed 0 tests`.
- Final milestone proof should prefer commands and suites known to actually execute, and should explicitly state when a caveat remains or when a stronger substitute proof is used.
- The unresolved `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` failure is still the most important proof gap because it sits on a real user-facing recovery path.

## Constraints

- **Local-first cannot be compromised.** M002 keeps offline/local usefulness intact; S04 styling must not imply account dependency or move primary capture flows behind sync/account affordances.
- **Do not break observability.** R010 is already validated; failure codes, summaries, pending counts, merge outcomes, diagnostics, and import trust cues must remain visible and inspectable.
- **Use the proven hosted boundary as-is.** S01 only proves a narrow live continuity seam around contact/source-capture continuity. S04 should not implicitly claim full live coverage for circles/events/encounters as independent hosted entities.
- **Web proof is node-test based in this repo.** `web-companion/package.json` maps both `test` and `test:e2e` to `node scripts/run-tests.mjs`; do not plan around a nonexistent browser E2E harness.
- **Targeted iOS selector commands remain unreliable.** S01 and S03 both record that some `-only-testing` invocations can report success with `Executed 0 tests`.
- **One real iOS relaunch regression remains open.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` still depends on the People recovery flow exposing a stable relaunch anchor.

## Common Pitfalls

- **Mistaking existing Bento coverage for finished milestone quality** — Many screens already use Bento primitives, but S04 still has to prove coherent cross-surface assembly and premium feel on the exact M002 flows. Audit for consistency, not just presence of `BentoCard`.
- **Over-styling status and trust signals** — `DraftReviewView` deliberately separates import trust and match trust; `SyncStatusView` deliberately surfaces failure details. Avoid visual consolidation that makes important distinctions prettier but less explicit.
- **Adding bespoke components per screen** — The current architecture already has reusable mobile and web primitives. Route/screen-specific styling should be a last resort and only after a shared primitive gap is clear.
- **Treating seeded routes as enough for milestone proof** — S04 supports R019, so final proof must include the real hosted continuity path already established in S01.
- **Relying on false-green targeted test runs** — If a command reports `Executed 0 tests`, it is not adequate milestone proof even if it exits successfully.
- **Ignoring `PeopleHomeView` because it was not highlighted in the prompt** — The unresolved relaunch recovery anchor lives on the People recovery surface, so S04 research/implementation should include that flow in milestone-close verification thinking.

## Open Risks

- The Bento refresh may already be partially present enough that S04 drifts into low-value cosmetic churn unless the slice defines a concrete “assembled milestone flow” standard across mobile and web.
- The unresolved scanned-draft relaunch regression may block any claim that M002 fully retired M001’s proof caveats unless S04 either fixes it or explicitly replaces it with stronger truthful proof.
- The current web routes appear strongly seed-oriented in default page implementations even though the live seam exists. Milestone proof must be careful to distinguish product runtime readiness from seeded route demos.
- There may be hidden global styling dependencies in `web-companion/app/globals.css` that make route-level Bento consistency look correct on desktop but weaker on smaller breakpoints; this should be checked during implementation.
- Because the iOS Bento tokens are custom colors rather than direct semantic system colors, accessibility/contrast regressions are possible if S04 increases tint usage or reduces contrast in secondary surfaces.

## Verification Implications for S04

Recommended proof stack for milestone-close work:

1. **Keep `bash scripts/verify-s01-live-continuity.sh` as required integrated proof** for supported live mobile/backend/web continuity.
2. **Run the existing M002 mobile UI suites that actually exercise touched flows**:
   - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
   - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
   - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
   - plus `CaptureReviewFlowUITests.swift` if the relaunch issue is fixed or truthfully reported.
3. **Use direct, known-good test targets/class names rather than fragile class-path selector shapes** when possible.
4. **For web, continue using the node-based test surfaces** (`src/__tests__/people-live-continuity.test.js`, `people-sync-continuity.contract.tsx`, related mapped runner commands) rather than inventing browser-only proof.
5. **If visual verification is needed, it should be additive**, not a substitute for executed contract/integration proof.

## Skill Discovery

Directly relevant technologies for S04:
- SwiftUI / iOS UI architecture
- Next.js / React companion UI
- Playwright/browser automation only insofar as future visual verification may be helpful

Installed skills already available and relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend UI design | `frontend-design` | installed |
| React / Next.js performance and patterns | `vercel-react-best-practices` | installed |

Promising external skills discovered but **not installed**:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available — `npx skills add microsoft/playwright-cli@playwright-cli` |

## Notes from Relevant Skills

- `frontend-design` reinforces that S04 should commit to a clear aesthetic and avoid generic UI churn. For this repo, the design direction is already explicit: calm, premium, restrained, product-led.
- `vercel-react-best-practices` is relevant on the web companion side mainly as a guardrail: keep data access on current server-side seams, avoid unnecessary client-side complexity, and preserve route simplicity.
- The installed `swiftui` skill is relevant if S04 expands or refactors shared SwiftUI components, especially around accessibility, hierarchy, and production polish.

## Sources

- Existing repo design system and touched iOS/web surfaces were mapped from source files under `AllMyCircles/Features/Shared/Bento/`, `AllMyCircles/Features/Capture/Views/`, `AllMyCircles/Features/People/Views/`, `AllMyCircles/Features/Sync/Views/`, and `web-companion/components/` / `web-companion/app/(app)/`.
- Visual direction and palette constraints came from `DESIGN_DIRECTION.md`.
- Requirement ownership and slice dependencies came from the preloaded milestone roadmap, context, requirements, decisions, and S01–S03 summaries.
- Verification constraints came from `AllMyCirclesUITests/*`, `web-companion/package.json`, and `web-companion/src/__tests__/people-live-continuity.test.js`.
