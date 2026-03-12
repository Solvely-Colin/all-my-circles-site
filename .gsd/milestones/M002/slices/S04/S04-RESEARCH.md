# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 directly owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and supports the milestone-close proof burden for **R019 — production-ready backend continuity**, **R020 — stable full-surface verification for capture/recall/sync**, and the already-validated-but-still-relevant review quality in **R021**. The good news is that the codebase already contains the beginnings of the intended answer on both platforms: iOS touched surfaces are already partially migrated onto a shared `BentoTheme` / `BentoCard` system, and the web companion already has a real Bento shell with tokenized CSS and route-level composition over the existing authenticated read-model seam.

The main S04 risk is therefore **not** “invent a design system from scratch.” The real risk is **assembled consistency and truthful proof**. The mobile and web surfaces are only partially harmonized, some import entry screens still use plain `Form` styling rather than the new Bento primitives, and the milestone still carries the known proof caveat from S01/S03: targeted `xcodebuild -only-testing` can report success with `Executed 0 tests`, while the broad iOS suite still has the unresolved capture relaunch regression. S04 should focus on: (1) finishing the Bento pass only on actually touched M002 flows, (2) tightening cross-surface token/component consistency instead of ad hoc restyling, and (3) closing with a proof package that is explicit about which commands execute real tests versus which selectors remain untrustworthy.

## Recommendation

Take a **finish-and-harden** approach, not a broad redesign. Reuse the existing Bento primitives on both iOS and web, then bring the remaining M002-touched surfaces into that shared system:

1. **iOS**: complete the Bento migration for the remaining capture entry subflows (`EmailSignatureImportView`, `LinkedInImportView`, `PhoneContactImportView`) and verify that `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, and `SyncStatusView` all read as one coherent family.
2. **Web**: preserve the current `BentoShell` / `bento-primitives.tsx` / `globals.css` architecture and only refine the routes already touched by M001/S01 and now relevant for assembled M002 proof (`/people`, `/people/[id]`, `/circles`).
3. **Proof**: treat `bash scripts/verify-s01-live-continuity.sh` as the most trustworthy executed integration boundary for R019. For R020, be honest: either repair the remaining relaunch UI proof surface or explicitly replace it with stronger, truthful milestone-close evidence instead of relying on false-green targeted selectors.

The slice should avoid any new parallel UI abstraction. The right move is to consolidate around the shared Bento system that already exists and use existing read-model/view-model seams as the truth surface.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared premium styling for touched iOS screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already implements the palette, spacing, radius, confidence/status tones, and reusable card/field patterns aligned to `DESIGN_DIRECTION.md`. |
| Shared premium styling for touched web routes | `web-companion/components/bento-shell.tsx` + `bento-primitives.tsx` + `app/globals.css` | Already provides the web equivalent of the Bento shell, pills, panels, cards, and tokenized palette. |
| Saved person/detail truth | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView` | S03 already made this the authoritative saved-memory projection surface for merge outcome and source continuity. |
| Review trust presentation | `DraftReviewView` | Already separates import trust and match trust, which S04 should style and preserve rather than collapsing into a generic summary. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | Already runs real mobile/web continuity checks against the supported hosted boundary with phase-level visibility. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento tokens. The palette exactly matches the warm-paper / evergreen / graphite direction from `DESIGN_DIRECTION.md`; extend this file rather than introducing screen-local colors.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS card, section, confidence badge, and field surface primitives. This is the core composition layer for S04 mobile refresh work.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already presents a high-quality Bento launcher with hero section, grouped entrypoints, and tone-aware resume state. This is the strongest current mobile reference surface.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already models the intended M002 review structure well: hero, validation, identity, encounter, import trust, match trust, diagnostics, and finalize sections. S04 should preserve this structure and improve consistency/detail, not flatten it.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders a Bento-style saved-memory detail view with merge continuity and source continuity sections. This is the authoritative mobile detail surface for milestone proof.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-styled, with explicit attention-state rendering and retry affordance. Important because S04 supports R019/R020 proof and must keep failure visibility legible.
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift` — still plain `Form`-based. Functional, but visually behind the Bento launcher/review surfaces; likely S04 mobile refresh target.
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` — also plain `Form`-based with inline error text. Good logic/truth surface, but styling is not yet consistent with the rest of the touched M002 flow.
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` — plain `Form` plus permission handling. Needs careful Bento refresh without making permission/error states harder to inspect.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — stable read-model seam for recent people, circles, detail snapshots, source capture summaries, and merge outcome summaries. S04 should consume this truth, not invent screen-local derived models.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — stable sync truth surface for local-only / syncing / healthy / needs-attention states. Use this as the mobile sync proof surface.
- `web-companion/components/bento-shell.tsx` — web app frame + hero shell. This is the correct wrapper for S04 web consistency.
- `web-companion/components/bento-primitives.tsx` — shared web section headers, status cards, metric cards, list cards, pills, panels, and timeline primitives. Extend here first if web S04 needs new shared pieces.
- `web-companion/app/globals.css` — tokenized web Bento styling. Important signal: the web palette and typographic choices already track `DESIGN_DIRECTION.md`, so S04 should refine this file rather than introducing ad hoc per-route CSS.
- `web-companion/app/(app)/people/page.tsx` — strong Bento overview route that already combines continuity, recency, search, and retry context.
- `web-companion/app/(app)/people/[id]/page.tsx` — strong Bento detail route that continues the saved-memory truth surface on web.
- `web-companion/app/(app)/circles/page.tsx` — Bento circles route that keeps sync/retry context and circle hierarchy in the same shell.

## Constraints

- **Local-first remains non-negotiable.** S04 cannot make premium UI depend on live backend availability; the design layer must still work coherently when the app is local-only or in a retry-needed sync state.
- **Use existing truth seams.** Mobile detail must continue to read from `PersonDetailSnapshot`, review must continue to read from persisted draft/match state, and sync UI must continue to read from `SyncStatusViewModel`.
- **Do not dilute failure visibility.** Any Bento polish must preserve visible diagnostics, import blockers, retry context, and ambiguous-match messaging in line with R010.
- **R019 proof boundary is still intentionally narrow.** Hosted continuity is proven on the contact/source-capture seam, not a broader all-entity hosted write/read surface. S04 proof should not overclaim.
- **R020 proof is still partially unresolved.** S01 documented that `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains red and class-path `-only-testing` can still return `Executed 0 tests`. Milestone-close proof must acknowledge this unless fixed.
- **Web routes must stay on the authenticated read-model seam.** Current routes correctly use `protectAppRoute` plus `getRecentPeople` / `getPersonDetail` / `getCircles` / `getSyncPanel`; S04 should not bypass these boundaries for presentation convenience.

## Common Pitfalls

- **Restyling only the obvious hero cards** — This can leave the flow feeling half-migrated when the entry screens still use default `Form` chrome. Finish the user path, not just the highest-visibility screen.
- **Creating screen-local colors or spacing constants** — This will drift away from `BentoTheme` and `globals.css`. Add missing shared tokens/primitives instead.
- **Collapsing trust cues into one generic status surface** — S03 explicitly separated import trust from match trust in `DraftReviewView`. Keep that separation; it is part of the product trust model, not just a UI preference.
- **Polishing away attention states** — Warning/danger cards, failure summaries, import diagnostics, and ambiguous match blockers must remain obvious. Bento here means calmer hierarchy, not hidden problems.
- **Claiming UI-proof closure from selector-green output** — The repo still has the `Executed 0 tests` selector issue. S04 proof should name which commands actually executed tests.
- **Introducing a second web design system** — The web companion already has a Bento shell and primitives. Extend them instead of shipping route-local bespoke UI.

## Open Risks

- The unresolved iOS relaunch regression from S01 may still block a clean “R020 fully retired” milestone proof unless S04 either fixes it or truthfully substitutes a stronger executed verification story.
- The remaining plain `Form` import views may make the M002 flow feel inconsistent even if the home/review/detail screens are premium.
- Cross-platform Bento drift is possible because iOS and web currently share direction, not a literal token source of truth. S04 should audit naming/meaning parity between `BentoTheme` and web CSS tokens.
- Web proof may look visually strong while silently bypassing real data/auth seams if future edits are careless; the current route pattern must remain intact.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Web UI / design polish | `frontend-design` | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |

## Slice-Focused Requirement Research

### R024 — Bento-guided premium UI refresh for M002 surfaces (primary owner)

What S04 actually needs to refresh is now clear from shipped code:

- **Mobile touched surfaces already partly aligned:** `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, and `SyncStatusView` already use the Bento system.
- **Mobile touched surfaces still lagging:** `EmailSignatureImportView`, `LinkedInImportView`, and `PhoneContactImportView` remain on default `Form` styling and visually read like pre-refresh utility screens.
- **Web touched surfaces already aligned:** `/people`, `/people/[id]`, and `/circles` already use Bento shell/primitives and tokenized CSS.

Implication: S04 should define completion as **path coherence**, not “more Bento.” A user should be able to move through entry → review → save/detail → sync/workspace and feel one visual language across mobile and web.

### R019 — Production-ready backend continuity (supporting slice)

S04 does not own the live adapter wiring, but it does own assembled proof and product polish around it. The authoritative integration boundary remains:

- `scripts/verify-s01-live-continuity.sh`
- mobile hosted contract tests around `LiveSyncBackendClient`
- web live continuity tests through `web-companion/lib/data/live-people.ts`

Constraint for S04: do not broaden claims past the supported contact/source-capture boundary. Use the existing continuity seam as proof of live behavior and ensure the refreshed surfaces still make sync state and live-read failures legible.

### R020 — Stable full-surface verification for capture, recall, and sync (supporting slice)

S04 inherits the remaining proof problem. Preloaded summaries established:

- targeted `xcodebuild -only-testing` can still report success with `Executed 0 tests`
- broad iOS UI still fails at `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`
- the most trustworthy currently executed integration proof is still `scripts/verify-s01-live-continuity.sh`

Implication: S04 research should assume milestone-close proof needs a **truth table** documenting:

- which mobile tests actually execute and pass
- which commands are known false-green selectors
- whether the relaunch regression is fixed or remains an explicit limitation
- which web tests and continuity checks are authoritative

### R021 — Higher-quality capture review, enrichment, and draft confidence handling (supporting already-validated requirement)

S03 already validated the behavior, but S04 must preserve its trust surfaces during the visual refresh:

- separate import-trust and match-trust cards in `DraftReviewView`
- persisted ambiguous-match decision state and blocking message
- saved-memory merge/source continuity in `PersonDetailView`

Constraint: S04 can refine hierarchy and visual tone, but it should not combine or simplify these into a single generic “confidence” card.

## Practical Execution Order for S04

1. Audit `BentoTheme.swift` and web CSS token parity; add only missing shared tokens.
2. Finish mobile Bento migration for the three import entry views.
3. Verify `CaptureHomeView` → import view → `DraftReviewView` feels coherent and still exposes diagnostics clearly.
4. Audit `PersonDetailView` and `SyncStatusView` for any remaining copy/layout inconsistencies versus the design direction.
5. Keep web work bounded to route/primitives refinement only if needed; the architecture is already correct.
6. Build milestone proof around truthful executed commands, with `scripts/verify-s01-live-continuity.sh` as the highest-signal integrated check.
7. Explicitly record any remaining R020 limitation instead of burying it in green selector output.

## Sources

- M002 milestone scope, risks, and proof strategy (source: preloaded `.gsd/milestones/M002/M002-ROADMAP.md` and `.gsd/milestones/M002/M002-CONTEXT.md`)
- Requirement ownership and active requirements (source: preloaded `.gsd/REQUIREMENTS.md`)
- Append-only decision constraints, especially D032–D047 (source: preloaded `.gsd/DECISIONS.md`)
- S01 continuity/proof caveats and authoritative diagnostics (source: preloaded `.gsd/milestones/M002/slices/S01/S01-SUMMARY.md`)
- S02 forward guidance on styling touched import/review/detail surfaces with the Bento system (source: preloaded `.gsd/milestones/M002/slices/S02/S02-SUMMARY.md`)
- S03 forward guidance on using persisted draft match state plus projected detail snapshots as the S04 truth surface (source: preloaded `.gsd/milestones/M002/slices/S03/S03-SUMMARY.md`)
- iOS Bento token and primitive implementation (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Current mobile touched surfaces and remaining plain-form import screens (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `EmailSignatureImportView.swift`, `LinkedInImportView.swift`, `PhoneContactImportView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Current mobile truth surfaces for saved detail and sync state (source: `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`)
- Web Bento shell, primitives, routes, and CSS tokens (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Visual direction and palette rules (source: `DESIGN_DIRECTION.md`)
- Installed and discoverable skill inventory for directly relevant technologies (source: installed skills list in system prompt; `npx skills find "SwiftUI"`; `npx skills find "Next.js"`)
