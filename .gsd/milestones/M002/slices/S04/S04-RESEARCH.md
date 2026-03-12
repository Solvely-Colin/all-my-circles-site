# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019**, **R020**, and **R021**. The slice is not just “make things prettier.” It needs to assemble the already-shipped M002 runtime work into a coherent, premium Bento experience across the touched mobile and web surfaces, while also producing truthful milestone proof that the assembled product works end-to-end. The current codebase is in a good position for this: both iOS and web already have a Bento token/component layer, the major M002 surfaces are already partially migrated, and the live continuity seam plus imported-source and matching truth surfaces are already in place.

The highest-leverage approach is to treat S04 as **assembly, consistency, and proof hardening** rather than another round of feature invention. On iOS, the key touched surfaces are already Bento-based (`CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, `CirclesHomeView`), but the milestone still carries an unresolved red proof caveat around scanned-draft recovery after relaunch and the broader targeted UI selector quirk. On web, the Bento shell and primitives are already established and applied to people/circles/detail routes, which means S04 should focus on consistency checks, surface completeness, and milestone proof artifacts rather than re-platforming.

## Recommendation

Take S04 as a two-part slice:

1. **Finish the Bento refresh as a system pass** across the actual M002-touched flows, reusing the shared token/component layers already present on iOS and web.
2. **Close the assembled proof story truthfully** by centering verification on the real executed surfaces that already exist (`scripts/verify-s01-live-continuity.sh`, targeted import/matching UI tests, web node tests), while either repairing or explicitly replacing the remaining shaky mobile UI proof boundary for relaunch recovery.

Concretely, this means:
- do not invent a second design system; extend the existing `BentoTheme` / `BentoCard` / `BentoSection` primitives on iOS and `bento-shell.tsx` / `bento-primitives.tsx` / `app/globals.css` on web
- style and verify only the real milestone surfaces: capture launcher, draft review, people home/recovery, person detail, sync status, and companion people/circles/detail pages
- treat persisted draft state, sync diagnostics, and saved person-detail projections as the authoritative truth surfaces for both UI styling and final proof
- avoid relying on the fragile class-path `-only-testing` selector shape as a primary milestone proof surface

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared Bento visual language on iOS | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Tokens, spacing, tone, card, section, badge, and field surfaces already match the design direction and are reused across shipped screens. |
| Shared Bento visual language on web | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | The shell, primitives, and CSS tokens already implement the warm editorial + evergreen Bento direction from `DESIGN_DIRECTION.md`. |
| Milestone continuity proof | `scripts/verify-s01-live-continuity.sh` | This is the highest-signal truthful integration command because it executes real mobile hosted contract tests and real web live continuity tests in separate phases. |
| Saved-memory truth for enrichment and merge continuity | `PeopleOrganizationViewModel.PersonDetailSnapshot` projected into `AllMyCircles/Features/People/Views/PersonDetailView.swift` | S03 explicitly established this as the inspection surface; S04 should not fall back to raw store internals or styling-only summaries. |
| Draft review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Import trust and match trust are already separated with stable identifiers and persisted state, so the refresh should refine these surfaces rather than redesigning the workflow contract. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial light mode, graphite dark mode, restrained accent usage, premium calm hierarchy, and explicit anti-patterns to avoid.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token source already mirrors the design doc palette closely; use this instead of one-off colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable card/section/field/badge primitives for iOS; S04 should expand with these, not bypass them.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-shaped launcher with hero + entry grid; this is a key S04 mobile touchpoint.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important M002 mobile proof surface because it combines imported-source trust, match trust, diagnostics, and finalize readiness.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already carries recovery, recall, and recent-people surfaces with stable identifiers used by UI tests.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merge continuity, encounter history, and source captures; strong S04 target for premium refinement without changing truth semantics.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already uses Bento hierarchy and exposes failure diagnostics cleanly; good anchor for requirement R010 support during the refresh.
- `web-companion/app/(app)/people/page.tsx` — Bento companion overview already assembled around existing `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — web detail page already respects the read-model seam and groups timeline/source continuity clearly.
- `web-companion/app/(app)/circles/page.tsx` — circles route already participates in the Bento shell and sync context.
- `web-companion/lib/data/people.ts` — authoritative web seam; supports seeded and live continuity runtime, so design work must not bypass these data functions.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still contains the unresolved relaunch regression that matters for milestone-close truth.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest current real mobile UI proof for imported-source review and ambiguous matching.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — current proof surface for recall/recent/detail navigation on People.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — current proof surface for sync health and attention states.

## Active Requirements This Slice Owns or Supports

### Directly owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owner: `M002/S04`
  - S04 must prove the touched mobile and web surfaces visibly follow the Bento direction already documented and partially implemented.

### Supported by S04
- **R019 — Production-ready backend continuity**
  - S04 does not own the live backend seam, but final milestone proof must show the refreshed product still runs on the real continuity boundary established in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must either retire the remaining proof caveat or close with a stronger truthful proof strategy that does not pretend the fragile selector behavior is solved.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve and clearly present those trust surfaces through the Bento refresh.

## Constraints

- **Do not re-platform the runtime seams.** Web pages must continue to read through `getRecentPeople`, `getCircles`, `searchPeople`, `getPersonDetail`, and `getSyncPanel` in `web-companion/lib/data/people.ts`; iOS must continue to project persisted draft/store/view-model truth rather than introducing view-local state.
- **Local-first behavior remains non-negotiable.** The UI can look more premium, but capture/recovery/sync surfaces cannot imply backend dependence for first-use capture.
- **Use systemized Bento tokens, not ad hoc one-off styling.** `BentoTheme` and web CSS variables already encode the design direction.
- **Do not collapse trust surfaces.** S03 decision D047 established separate import-trust and match-trust review cards; S04 should not merge these into one ambiguous “confidence” blob.
- **Proof must stay truthful.** S01 and S03 both document that some targeted `xcodebuild -only-testing` invocations can report success with `Executed 0 tests`. Milestone-close proof cannot rely on that as the main evidence.
- **The unresolved relaunch gap is real.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` is still failing because the recovery anchor is unstable after restart, not because of a trivial stale selector.

## Common Pitfalls

- **Mistaking partial Bento adoption for completed R024** — Several key surfaces already look Bento-ish, but S04 still needs a coherent system pass and milestone proof across both mobile and web touched flows.
- **Using styling-only proof for a product requirement** — Screenshots or subjective polish notes alone are insufficient; S04 needs executable evidence tied to continuity, recall, review, and sync flows.
- **Relying on false-green targeted UI commands** — The class-path selector quirk documented in S01/S03 can hide non-executed tests. Prefer commands and scripts known to execute real tests.
- **Bypassing shared components to “finish faster”** — One-off SwiftUI styling or route-local web CSS would create drift exactly where S04 needs coherence.
- **Flattening saved-memory continuity into generic cards** — `PersonDetailView` and the web detail route already expose merge/source/timeline continuity. Refresh the hierarchy, but preserve this inspectable richness.
- **Overusing accent color** — `DESIGN_DIRECTION.md` is explicit: premium feel should come from spacing, hierarchy, restraint, and material quality more than loud color or many colored pills.

## Open Risks

- The milestone may look visually refreshed while still carrying the unresolved relaunch recovery failure, which would weaken the “assembled proof” claim.
- Because many touched surfaces are already partially Bento-styled, the remaining risk is inconsistency: different emphasis levels, badge semantics, spacing density, or trust-card tone usage across screens could make the milestone feel assembled rather than truly unified.
- Web proof is truthful today because node tests back the companion seam, but a future S04 implementation could accidentally shift pages away from the tested seam if route code starts inlining data or UI-only assumptions.
- iOS full-surface proof remains vulnerable to test discovery quirks in the generated project (`project.yml` + XcodeGen structure), especially if S04 adds more targeted UI commands without verifying execution counts.

## What Needs Investigation During Execution

1. **Relaunch recovery root cause**
   - `PeopleHomeView` already contains `recoveredDraftRow`, but S01 says the unfinished scanned draft is not stably exposed after restart.
   - Investigate whether the issue is persistence refresh timing, People tab refresh timing, or scan-draft state not being represented consistently after relaunch.

2. **Mobile Bento completeness across touched flows**
   - Audit `QuickAddView`, `ScanImportView`, `EmailSignatureImportView`, `LinkedInImportView`, and `PhoneContactImportView` for consistency with the stronger Bento surfaces already present in `CaptureHomeView` and `DraftReviewView`.
   - `rg` surfaced these as likely touched paths; they were not yet read in this research pass.

3. **Web Bento completeness beyond page shells**
   - Current people/circles/detail pages already use Bento primitives, but verify whether any route-local elements still escape the shared system.
   - Ensure any final S04 proof references the already-tested companion seam, not visual-only changes.

4. **Truthful milestone-close verification contract**
   - Build the final verification around:
     - `bash scripts/verify-s01-live-continuity.sh`
     - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
     - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
     - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
     - a repaired or explicitly replaced proof for `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`

## Skill Discovery

Relevant core technologies for S04:
- SwiftUI
- Next.js App Router / React server components patterns in the web companion
- Playwright/browser-style verification is not the repo’s current main proof surface for S04, but testing discipline around browser/UI workflows is still relevant

### Installed / already available skills
- **`frontend-design`** — installed and directly relevant for Bento refresh work across web UI.
- **`swiftui`** — installed and directly relevant for iOS UI system work.
- **`vercel-react-best-practices`** — installed and relevant for refining React/Next.js route/component structure.

### Additional promising external skills (not installed)

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | Found via `npx skills find "SwiftUI"` — promising, not installed |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | Found via `npx skills find "SwiftUI"` — promising, not installed |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | Found via `npx skills find "Next.js"` — promising, not installed |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | Found via `npx skills find "Next.js"` — promising, not installed |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | Found via `npx skills find "Playwright"` — promising, not installed |
| Playwright | `microsoft/playwright-cli@playwright-cli` | Found via `npx skills find "Playwright"` — promising, not installed |

Install commands if the user wants them later:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`
- `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`
- `npx skills add microsoft/playwright-cli@playwright-cli`

## Libraries / Framework Notes

No additional Context7 lookup was necessary for this research pass because the repo already contains first-party Bento implementation layers and the slice is primarily about reuse, consistency, and truthful proof rather than adopting unfamiliar libraries.

## Suggested Execution Shape for S04

1. **Audit all touched mobile entry screens for Bento consistency**
   - especially the import/scan entry forms that feed `DraftReviewView`
2. **Complete any missing web shell consistency on people/circles/detail pages**
   - while staying on the tested data seams
3. **Repair or truthfully replace the relaunch recovery proof gap**
   - likely centered on `PeopleHomeView` + `CaptureReviewFlowUITests`
4. **Close with one milestone proof bundle**
   - live continuity script
   - targeted mobile UI suites that actually execute
   - web node proof suites
   - concise statement of what still remains caveated, if anything

## Sources

- Bento visual direction, palette, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Existing iOS Bento token/component system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Current mobile touched surfaces for capture/review/people/sync (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Current web Bento shell and pages (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Web continuity/runtime seam (source: `web-companion/lib/data/people.ts`)
- Highest-signal integration proof command (source: `scripts/verify-s01-live-continuity.sh`)
- Current milestone-relevant mobile UI proof surfaces and known relaunch gap (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Test target generation structure and likely selector fragility context (source: `project.yml`)
