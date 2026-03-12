# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024** and supports closeout truth for **R019**, **R020**, and **R021**. The repo already has a meaningful Bento foundation on both iOS and web: mobile shared tokens/primitives live in `AllMyCircles/Features/Shared/Bento/`, and the web companion already uses parallel Bento shell/primitives in `web-companion/components/`. This means S04 should not invent a second design system or do screenshot-only polish. The real opportunity is to finish the refresh on the actual M002 proof surfaces — capture entry, draft review, people recall/recovery/detail, sync status, and companion people/detail/circles — while preserving the existing data seams, diagnostics, and test identifiers.

The biggest execution risk is not visual design quality; it is **proof truthfulness**. S01 and S03 explicitly leave behind a milestone caveat: mobile targeted `xcodebuild -only-testing` can still return success with `Executed 0 tests`, and at least one relaunch regression around recovered scanned drafts remains historically fragile. S04 research therefore points toward a two-part closeout strategy: (1) complete the Bento refresh only through the already-proven store/sync/read-model boundaries, and (2) assemble milestone proof around commands that are known to execute real tests, especially `scripts/verify-s01-live-continuity.sh`, plus carefully chosen mobile UI runs whose identifiers still match shipped views.

## Recommendation

Take a **surface-first, seam-preserving** S04 approach:

1. **Use the shared Bento primitives as the required styling seam** instead of ad hoc per-screen restyling.
   - iOS: `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge`
   - Web: `BentoAppFrame`, `BentoShell`, `BentoSectionHeader`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline`
2. **Finish the refresh on the real milestone surfaces only**:
   - mobile capture launcher/import entrypoints
   - mobile draft review
   - mobile people home/recovery/recall/detail
   - mobile sync status
   - web people overview, person detail, circles
3. **Do not flatten trust surfaces** in `DraftReviewView.swift` or saved detail screens. The current structure deliberately separates import trust, match trust, diagnostics, and finalize readiness; S04 should amplify that hierarchy visually, not collapse it.
4. **Treat assembled milestone proof as evidence assembly, not wishful greenwashing.** Prefer proof surfaces known to run real tests and explicitly document remaining selector/discovery quirks if they still exist.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium styling on iOS | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already encodes the milestone palette, spacing, tone, and card/field structure from `DESIGN_DIRECTION.md`. |
| Shared premium styling on web | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` | Keeps web refresh attached to the existing read-model routes without page-local duplication. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | This is still the most trustworthy integrated proof surface because it reports mobile, web, and smoke phases separately and executes real tests. |
| Mobile saved-memory truth surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` | Already projects merge outcome, source continuity, and encounter history for styling and verification without raw store spelunking. |
| Match/review truth surface | `ContactDraft` persisted matching state + `DraftReviewView` identifiers | The review contract is already explicit and testable; S04 should style it, not replace it. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual guidance. The implemented Bento palette in code already matches this document closely; follow its restraint and “one premium hero per screen” guidance instead of adding more color noise.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile token seam. Encodes light/dark palette, spacing, radius, field confidence tone, and status tone mapping.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — mobile primitive seam. Provides the standardized hero/section/field surface contract used across refreshed screens.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — mobile M002 launcher surface. Already partially Bento-styled and includes the new S02 import entrypoints plus current-draft recovery.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — highest-value mobile S04 surface. It already separates identity, encounter context, import trust, match trust, diagnostics, and finalize state.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — mobile assembled overview for recovery + recall + recent/results; contains important stable identifiers for milestone proof.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — mobile saved-memory proof surface for encounter continuity, merge outcome, and imported-source continuity.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — sync visibility seam. S04 must preserve the diagnostics hierarchy and failure-summary language rather than reducing it to decorative status copy.
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift` — functional but visually plain `Form`-based import entrypoint; likely a refresh candidate if S04 wants tighter Bento consistency with `CaptureHomeView` and `DraftReviewView`.
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` — same pattern as above, with inline deterministic validation surfaces that must stay visible.
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` — functional `Form`-based contact import with deterministic UI-test fixtures and permission messaging; styling changes must preserve test-mode fixture behavior.
- `web-companion/components/bento-shell.tsx` — shared web app frame and page hero shell.
- `web-companion/components/bento-primitives.tsx` — shared web primitive layer for status cards, pills, metrics, panels, and timelines.
- `web-companion/app/(app)/people/page.tsx` — companion overview surface; must keep using `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, and `searchPeople`.
- `web-companion/app/(app)/people/[id]/page.tsx` — companion detail surface for merged profile, timeline, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — companion circles surface; already uses shared Bento shell and primitives.
- `web-companion/lib/data/people.ts` — authoritative runtime seam for seed vs live continuity selection.
- `web-companion/lib/data/live-people.ts` — authoritative structured live continuity error seam; keep this behavior visible in UI and proof rather than bypassing it.
- `web-companion/lib/auth/session.ts` — session protection seam for companion routes.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — currently the strongest executed mobile proof for imported-source entrypoints and ambiguous match review.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — critical for broad capture proof, but still historically tied to the relaunch fragility described in S01.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — primary mobile recall surface with stable identifiers on `PeopleHomeView` and `PersonDetailView`.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — primary mobile sync-status proof surface.
- `web-companion/src/__tests__/people-live-continuity.test.js` — strongest web proof for live continuity runtime behavior and structured failures.
- `web-companion/src/__tests__/people-sync-continuity.test.js` and `people-sync-continuity.contract.tsx` — contract/smoke proof for companion overview/detail/circles and continuity messaging.
- `web-companion/server.mjs` — likely proof-drift risk. It mirrors route content for local server/browser use; S04 should beware divergence from TSX route implementations.

## Slice Requirement Targeting

### Primary slice ownership
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - The codebase already contains the beginnings of the required design system, so the remaining work is mostly completion, consistency, and proof on touched surfaces.

### Supporting requirements this slice must respect and help close
- **R019 — Production-ready backend continuity**
  - S04 does not own the live adapter, but its assembled proof must continue to demonstrate real hosted continuity on the supported S01 boundary.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must be careful not to overclaim this. The slice should research which proof commands execute real tests today and where the selector/discovery caveat still remains.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S03 validated the underlying behavior; S04 should preserve and elevate its visual hierarchy, especially in `DraftReviewView` and saved detail surfaces.

## Constraints

- The product must remain **local-first**. Styling or proof work cannot imply that account connectivity is required for first-use capture.
- The S01 hosted continuity boundary is **intentionally narrow**: contact/source-capture continuity is supported; broader entity claims should not be introduced casually in S04 proof.
- `DraftReviewView` and saved detail surfaces carry real product trust semantics. Design changes must preserve separate surfaces for:
  - import/source trust
  - match/merge trust
  - diagnostics/workflow trace
  - finalize readiness
- Mobile UI proof still depends heavily on **accessibility identifiers**. Apple’s SwiftUI guidance supports using `.accessibilityIdentifier(...)` as the stable UI-test hook; S04 should preserve or extend identifiers rather than replacing them with visually driven selectors.
- Companion web routes must stay behind the existing data seams:
  - `protectAppRoute`
  - `getRecentPeople`
  - `getSyncPanel`
  - `searchPeople`
  - `getPersonDetail`
  - `getCircles`
- The web companion’s real executable proof is currently **Node test runner based**, not full browser E2E in the Playwright sense. S04 proof should honor this repo reality.
- `server.mjs` duplicates route rendering concerns; any visual/content refresh on web may require synchronized changes there if browser smoke proof relies on it.

## Common Pitfalls

- **Flattening trust surfaces into one pretty hero card** — Avoid combining import confidence, match ambiguity, and finalize status into a single blended status block. S03 explicitly separated these for product trust and deterministic UI proof.
- **Restyling form entry screens without preserving deterministic validation hooks** — `LinkedInImportView`, `PhoneContactImportView`, and `EmailSignatureImportView` each expose important error/fixture/permission states used in tests.
- **Breaking accessibility identifiers during polish** — Many milestone proofs depend on identifiers such as `draftFinalizeButton`, `draftMatchKeepSeparateAction`, `peopleRecallQueryField`, `recoveredDraftRow`, `personDetail...`, and sync status labels.
- **Claiming mobile UI proof is fully retired because a command returned green** — S01/S03 already documented that some targeted `-only-testing` invocations can report `Executed 0 tests`. For S04, proof language must distinguish “green command” from “truthfully executed tests.”
- **Treating the web companion as a fresh redesign sandbox** — The route pages already preserve the existing data seams; bypassing those seams would weaken R019 proof rather than strengthen R024.
- **Letting `server.mjs` drift from TSX routes** — Browser/local smoke verification can become misleading if the server-rendered HTML diverges from route implementations.
- **Using too many colored pills** — `DESIGN_DIRECTION.md` explicitly warns against excessive colorful pills and loud, candy-like cards. Some current screens already lean pill-heavy; S04 should likely reduce rather than increase that tendency.

## Open Risks

- **R020 may still remain only partially retired at milestone close** if the selector/discovery quirk and/or relaunch recovery regression are not truthfully replaced by stronger executed proof.
- **`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains a known fragile edge** from S01. Any S04 changes touching recovery, navigation, or review loading need to account for this historical failure mode.
- **`server.mjs` duplication can create false confidence** if web route styling/content is updated in TSX but not in the local server mirror.
- **Visual polish can accidentally reduce inspectability** if diagnostics become hidden behind collapsible or decorative treatments.
- **Web/mobile Bento parity is conceptual, not mechanically shared**. Tokens and primitives align by hand, so small divergence is easy unless S04 explicitly audits both sides.
- **Current import entry views are still `Form`-based while other refreshed mobile screens are custom `ScrollView` + Bento sections**. If S04 leaves them untouched, the milestone may still feel partially assembled rather than materially unified.

## Likely S04 Implementation/Proof Scope From Research

### Highest-value mobile surfaces to finish or verify
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift`
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift`
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` (not yet read here, but the UI test and view model make it an assembled-proof surface)

### Highest-value web surfaces to finish or verify
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`

### Highest-signal proof surfaces
- `bash scripts/verify-s01-live-continuity.sh`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `web-companion/src/__tests__/people-live-continuity.test.js`
- `web-companion/src/__tests__/people-sync-continuity.test.js`

## Skill Discovery

Directly relevant core technologies for this slice:
- SwiftUI
- Next.js App Router / React server-rendered companion pages
- Playwright/browser-style UI verification patterns (only as a possible supporting proof aid; note the repo’s primary web proof is Node-test based)

Installed skills already available in this environment:
- `frontend-design` — installed; highly relevant for Bento refresh work.
- `swiftui` — installed; directly relevant for mobile SwiftUI surface work.
- `playwright-dev` — installed; relevant if browser verification or Playwright-facing tooling changes become necessary.
- `design-motion-principles` — installed; potentially useful if S04 adds or audits motion, but secondary to the core slice.

Promising external skills found but **not installed**:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` — install via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` — install via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` | available |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` — install via `npx skills add wshobson/agents@nextjs-app-router-patterns` | available |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` — install via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` | available |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` — install via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` | available |
| Playwright | `microsoft/playwright-cli@playwright-cli` — install via `npx skills add microsoft/playwright-cli@playwright-cli` | available |

## Relevant Documentation Notes

- SwiftUI docs confirm `.accessibilityIdentifier(_:)` is the correct stable hook for UI testing; that reinforces the current project pattern of preserving explicit identifiers on milestone-proof surfaces.
- Next.js App Router docs reinforce that pages/layouts are server-rendered by default and that testing with render-level assertions/snapshots is a normal pattern. This matches the repo’s current web proof style more closely than introducing speculative browser-E2E-only proof.

## Sources

- Bento visual direction, palette, restraint rules, and premium/quiet design goals (source: `DESIGN_DIRECTION.md`)
- Current mobile Bento token and primitive seams (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Current mobile M002 surfaces and identifiers for capture/review/people/detail (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`)
- Current import entry surfaces and deterministic validation/fixture behaviors (source: `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift`, `LinkedInImportView.swift`, `PhoneContactImportView.swift`)
- Current mobile saved-memory projection seam (source: `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`)
- Current sync-state observability seam (source: `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`)
- Current mobile UI proof surfaces and identifiers (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `CaptureReviewFlowUITests.swift`, `ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Current web Bento shell/primitives and route composition (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Current web runtime seam for live continuity and structured failures (source: `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, `web-companion/lib/auth/session.ts`)
- Current executable proof entrypoints and test-runner reality (source: `web-companion/package.json`, S01/S02/S03 slice summaries, `scripts/verify-s01-live-continuity.sh` as referenced in prior slice summaries)
- Skill-discovery results from `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, and `npx skills find "Playwright"`
- SwiftUI accessibility identifier guidance (source: Apple SwiftUI docs via Context7 `/websites/developer_apple_swiftui`)
- Next.js App Router testing/rendering guidance (source: Next.js docs via Context7 `/vercel/next.js`)
