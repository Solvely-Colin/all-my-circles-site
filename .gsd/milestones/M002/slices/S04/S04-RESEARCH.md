# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The slice is not just “make it prettier.” It has to prove that the already-shipped M002 continuity, ingestion, review, matching, and detail flows now present as one coherent Bento-guided product across both iOS and web surfaces, while also closing the milestone with truthful proof that relies on real executed verification surfaces rather than selector-shaped false greens.

The codebase is already partially prepared for this slice. On iOS, the core Bento tokens and primitives already exist in `AllMyCircles/Features/Shared/Bento/`, and major touched M002 screens (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`) are already using those primitives. On web, the Bento shell, primitives, and tokenized CSS are also already present, and `people`, `people/[id]`, and `circles` routes already render through that design language. That means S04 should focus on **finishing consistency, tightening gaps, and proving assembled experience quality**, not inventing a new design system from scratch.

The main risk is proof quality, not raw UI implementation. S01 and S03 both record that targeted `xcodebuild -only-testing` commands can still report success with `Executed 0 tests`, while one broad iOS relaunch test remains genuinely red: `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`. So S04 research strongly suggests treating `scripts/verify-s01-live-continuity.sh` plus explicitly executed iOS/web UI checks as the authoritative milestone-close proof surface, and documenting any remaining Xcode selector-discovery caveat truthfully instead of using class-path selectors as if they were trustworthy.

## Recommendation

Take S04 as an **assembly-and-proof slice** with two parallel tracks:

1. **Design convergence track**
   - Audit all touched M002 surfaces against the existing Bento tokens and direction.
   - Normalize hero treatment, pills, field surfaces, section headers, spacing, and tone semantics across iOS and web.
   - Prefer tightening existing primitives over introducing one-off styling inside individual screens.
   - Ensure the touched flows feel calm, premium, and intentional per `DESIGN_DIRECTION.md`, especially around review trust, sync attention, and saved detail continuity.

2. **Truthful proof track**
   - Use existing real seams and identifiers rather than adding screenshot-only polish.
   - Assemble milestone proof around the surfaces that actually execute: `scripts/verify-s01-live-continuity.sh`, node-based web continuity tests, and iOS UI tests that are known to genuinely run.
   - Treat the relaunch recovery regression and selector-discovery false green risk as first-class research constraints.

In short: **reuse the existing Bento system, avoid ad hoc restyling, and build final proof on the repo’s truthful executable surfaces.**

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared iOS visual language for M002 screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` primitives | Tokens, spacing, radius, tones, and field surfaces already encode the intended Bento direction and are used across capture, people, and sync flows. |
| Shared web Bento shell and card/pill/list patterns | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | The web companion already has a tokenized, reusable Bento frame; extending it is lower risk than page-local CSS. |
| Milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | S01/S03 both identify this as the most trustworthy executed integration proof because it runs real mobile and web continuity checks by phase. |
| Existing truthful web proof | `web-companion/src/__tests__/people-sync-continuity.test.js` and `people-live-continuity.test.js` | The repo’s actual web proof surface is node tests on existing data seams, not browser E2E. |
| Stable iOS hooks for touched flows | Current accessibility identifiers in `PeopleHomeView`, `DraftReviewView`, `SyncStatusView`, `PersonDetailView` and UITests | Reusing existing identifiers avoids fragile selector churn and keeps proof attached to shipped behavior. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative product-level Bento direction: warm editorial light theme, graphite/emerald dark theme, restrained accents, one hero area per screen, fewer loud pills, premium calm hierarchy.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token source for palette, spacing, radii, confidence tones, and status tones; already mirrors the design-direction palette closely.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS primitives for hero cards, sections, confidence badges, and field surfaces; S04 should extend these before adding screen-local styling.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses a Bento hero plus launcher cards; important S04 opportunity is consistency of hierarchy and calmness across import/scan/quick-add entry surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — core M002 trust surface; already separates identity, encounter context, import trust, match trust, diagnostics, and finalize sections. This is the highest-value iOS visual surface to polish without collapsing trust boundaries.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already has Bento recovery, recall, results, and recent-people surfaces. Also contains the `recoveredDraftRow` anchor that the red relaunch regression depends on.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already expresses encounter history, merge continuity, and source-capture truth with shared Bento cards; S04 should keep merge/source evidence visible, not reduce it to decorative copy.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already aligns sync attention and retry surfaces with Bento tones; important for R010 support and milestone proof of continuity trust.
- `web-companion/components/bento-shell.tsx` — top-level web app frame and hero shell; primary reuse point for all touched web routes.
- `web-companion/components/bento-primitives.tsx` — reusable web section headers, status cards, metric cards, list cards, pills, panels, and timeline.
- `web-companion/app/globals.css` — tokenized web palette and layout system; already reflects the design doc’s warm paper / evergreen / support / warm palette.
- `web-companion/app/(app)/people/page.tsx` — assembled people overview tying sync state, recent people, search results, and companion surfaces into one Bento shell.
- `web-companion/app/(app)/people/[id]/page.tsx` — assembled person detail using the read-model seam, timeline grouping, source continuity, and circle presence.
- `web-companion/app/(app)/circles/page.tsx` — already uses the shared Bento shell and proves that circles are within the touched web refresh scope.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains both a genuinely passing quick-add flow and the still-failing relaunch recovery test.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — authoritative recall surface for recent/results/detail navigation using real accessibility identifiers.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — authoritative sync-state UI surface across local-only, healthy, and attention-needed seeded scenarios.
- `web-companion/src/__tests__/people-sync-continuity.test.js` — authoritative seeded web continuity proof around sync badge, failure diagnostics, recent people, circles, search, and person detail.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative live-runtime seam proof ensuring hosted-path reads stay explicit and structured on failure.

## Constraints

- **S04 directly owns R024 and supports R019/R020/R021.** Research and implementation should stay centered on premium Bento assembly and milestone-close proof, not drift into unrelated capability work.
- **Do not replace proven data seams with presentation-local logic.** S03 explicitly moved trust surfaces into persisted draft state and person-detail snapshots; S04 should style those surfaces, not bypass them.
- **Do not pretend targeted Xcode selectors are trustworthy.** S01 and S03 both document the `Executed 0 tests` selector/discovery quirk.
- **The relaunch recovery issue is real.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` still depends on `recoveredDraftRow` being discoverable after relaunch.
- **Hosted continuity proof boundary is still intentionally narrow.** S01 only proves the contact/source-capture boundary through the live adapter; milestone assembly should not claim broader live-entity coverage than exists.
- **The product must remain local-first.** Any polish to sync/account surfaces must not imply account-backed operation is required for useful capture.
- **Import trust and match trust must stay separate.** S03 made this an explicit UI and architecture decision; S04 should reinforce it visually rather than merging them into one generic “confidence” card.
- **Web proof is node-test-based.** The repo’s truthful executable web contract is not browser E2E, even if route UI is rendered through React/Next-style pages.

## Common Pitfalls

- **Treating S04 as mostly cosmetic** — The slice must also assemble milestone proof for continuity, review, matching, and refreshed UI quality. Keep verification strategy central.
- **Restyling screens with one-off local colors and spacing** — Reuse `BentoTheme` and web CSS tokens/primitives instead; otherwise cross-surface Bento coherence will degrade quickly.
- **Collapsing trust surfaces in Draft Review** — `DraftReviewView` intentionally separates import trust, match trust, diagnostics, and finalize readiness. Preserve that information architecture.
- **Using false-green targeted `xcodebuild` commands as proof** — Prefer commands known to execute real tests and explicitly mention selector risk in artifacts.
- **Over-coloring pills and badges** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and flashy AI aesthetics.
- **Adding web-only companion semantics** — M001/S04 and S01 decisions preserve shared read-model semantics between mobile and web. The web Bento refresh should stay attached to those seams.
- **Hiding failure visibility in the pursuit of premium feel** — R010 remains a validated contract. Sync attention, sparse import diagnostics, and merge ambiguity must remain visible and inspectable.

## Open Risks

- The unresolved `recoveredDraftRow` relaunch issue may block a fully green milestone-close iOS UI proof if S04 chooses to include that regression in its final verification set.
- Continued reliance on `-only-testing` selectors may produce misleading success output unless execution counts are checked carefully.
- Because many touched screens already partially use Bento primitives, the biggest remaining risk is **inconsistency**, not absence: different hero tones, different field densities, or different secondary-text treatments could make the milestone feel half-refreshed.
- Web and iOS tokens are aligned conceptually but not generated from a shared source of truth; future divergence is possible unless S04 treats parity as an explicit audit concern.
- If S04 proof overclaims “end-to-end” beyond the supported hosted contact/source-capture seam, it could regress milestone truthfulness.

## Active Requirement Targeting

### R024 — Bento-guided premium UI refresh for M002 surfaces (primary owner)

Research target surfaces already touched by M002 and clearly in scope for Bento convergence:
- iOS capture launcher: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- iOS draft review / trust flow: `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- iOS people overview and recovery/recall: `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- iOS person detail and merge/source continuity: `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- iOS sync status: `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- web people overview: `web-companion/app/(app)/people/page.tsx`
- web person detail: `web-companion/app/(app)/people/[id]/page.tsx`
- web circles page: `web-companion/app/(app)/circles/page.tsx`

Key implementation constraint: all refresh work should reuse existing Bento primitives and preserve stable identifiers used by tests.

### R019 — Production-ready backend continuity (supporting)

S04 should not re-implement backend continuity. It should use the already-proven live continuity seam and reflect that truth in milestone proof. The main research takeaway is that the authoritative continuity command is still:
- `scripts/verify-s01-live-continuity.sh`

### R020 — Stable full-surface verification for capture, recall, and sync (supporting)

S04 must plan around the known verification reality:
- `CaptureReviewFlowUITests.testQuickAddReviewBlocksFinalizeUntilRequirementsPass` is a real executed green path.
- `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still genuinely red.
- `ContextualRecallUITests` and `AccountSyncStatusUITests` provide real surface coverage for recall and sync.
- Class-path selector-based `xcodebuild -only-testing` shapes can still report `Executed 0 tests`.

So the slice should either retire the relaunch regression or explicitly replace/augment broad proof with stronger truthful proof rather than hiding the caveat.

### R021 — Higher-quality capture review, enrichment, and draft confidence handling (supporting)

S03 already validated the behavior contract. S04’s role is presentation-level reinforcement:
- make import trust vs match trust visually coherent and readable
- preserve diagnostics and confidence surfaces as premium but inspectable UI
- ensure saved detail and merge continuity remain legible on both iOS and web

## Skill Discovery

Installed/project-available skills directly relevant to S04:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend / UI polish | `frontend-design` | installed |
| Motion / interaction review | `design-motion-principles` | installed |
| React / Next.js performance & patterns | `vercel-react-best-practices` | installed |
| Playwright/tooling | `playwright-dev` | installed |

Promising non-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Supabase / Postgres-style backend patterns | `supabase/agent-skills@supabase-postgres-best-practices` | available — install with `npx skills add supabase/agent-skills@supabase-postgres-best-practices` |

Notes:
- The installed `swiftui`, `frontend-design`, and `vercel-react-best-practices` skills are already directly relevant to the iOS/web Bento work.
- Supabase is only indirectly relevant here because S04 is not primarily a backend slice, but the discovered skill could help if milestone proof needs stronger hosted continuity reasoning later.

## Implementation Notes for S04 Execution

- Start by auditing token parity between `DESIGN_DIRECTION.md`, `BentoTheme.swift`, and `web-companion/app/globals.css`.
- Prefer changes in:
  - `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
  - `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
  - `web-companion/components/bento-shell.tsx`
  - `web-companion/components/bento-primitives.tsx`
  - `web-companion/app/globals.css`
  before making repeated per-screen styling edits.
- Preserve all existing accessibility identifiers on iOS touched screens; S04 likely needs them for milestone proof.
- If doing browser-based local verification for web polish, use it only as visual confirmation of local routes; keep node tests as the proof contract.
- When writing slice-close artifacts, distinguish clearly between:
  - design refresh evidence
  - real continuity proof
  - UI proof that truly executed
  - any remaining truthful caveats

## Sources

- Design language and palette constraints (source: `DESIGN_DIRECTION.md`)
- iOS Bento tokens and shared primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Touched iOS M002 surfaces and identifiers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- iOS proof and known regression reality (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Web Bento shell, primitives, and tokenized CSS (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web touched M002 routes (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Truthful web continuity proof surfaces (source: `web-companion/src/__tests__/people-sync-continuity.test.js`, `web-companion/src/__tests__/people-live-continuity.test.js`)
- Milestone proof boundary and verification caveats (source: preloaded M002 roadmap/context/requirements and S01/S02/S03 summaries)
