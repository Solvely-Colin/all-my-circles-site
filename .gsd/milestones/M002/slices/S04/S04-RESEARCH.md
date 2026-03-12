# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for the M002 surfaces that users actually touch: the iPhone capture/review/detail/sync flows and the web companion people/circles/detail routes. The active requirements this slice directly owns or materially supports are **R024** (primary owner: Bento-guided premium UI refresh for M002 surfaces), plus **R019** and **R020** as supporting proof owners because milestone closeout must show the refreshed product still works across the real hosted continuity seam and uses truthful verification instead of hiding M001/S01 caveats. S04 also supports the already-validated **R021** by making the improved review-quality surfaces feel coherent rather than bolted on.

The codebase is already partway through the Bento transition. On iOS, the key touched surfaces already use a shared `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` layer. On web, the companion already has a parallel Bento shell and primitives in `web-companion/components/` with CSS tokens in `app/globals.css`. That means S04 should **not** invent a new design system. The real work is to tighten the premium hierarchy, close consistency gaps on the remaining touched screens, and assemble truthful end-to-end milestone proof that explicitly leans on the real executed surfaces: `scripts/verify-s01-live-continuity.sh`, the actually-running mobile UI tests, and web read-model tests.

The biggest delivery risk is not raw styling effort. It is letting the slice drift into cosmetic polish while leaving proof ambiguous. S01 and S03 both recorded that some targeted `xcodebuild -only-testing` invocations can still false-green with `Executed 0 tests`, and the old scan-draft relaunch regression remains called out as fragile. So S04 research points to a dual mandate: ship the Bento refresh on the real M002 flows, and define milestone-close proof around commands that truthfully execute, even if that means preferring broader or alternative commands over stale selector contracts.

## Recommendation

Take a **design-system-tightening + proof-assembly** approach rather than a broad redesign. Reuse the existing Bento tokens/components on both platforms, then update the exact M002 touchpoints that now carry real value: `CaptureHomeView`, import entry screens, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, and the web `people`, `people/[id]`, and `circles` routes. Aim for one coherent visual grammar across mobile and web: warm paper/graphite canvas, restrained accent usage, one emphasized hero per screen, quieter secondary surfaces, and clearer separation between import trust, match trust, continuity state, and action areas.

At the same time, define milestone proof around the repo’s **truthful executable surfaces**. Use `scripts/verify-s01-live-continuity.sh` as the primary continuity regression; keep mobile UI proof focused on screens whose accessibility identifiers already exist and whose tests are known to execute; and avoid claiming closure through class-path selector commands that may still report `Executed 0 tests`. If S04 changes any identifiers or hierarchy, preserve current test hooks or update them surgically so proof remains durable.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-platform Bento styling | `AllMyCircles/Features/Shared/Bento/*` and `web-companion/components/bento-*.tsx` + `web-companion/app/globals.css` | The tokens, spacing, tones, and shell vocabulary already exist on both platforms; replacing them would create visual drift and churn. |
| Mobile design tokens | `BentoTheme.Palette`, `Spacing`, `Radius`, `StatusTone`, `FieldConfidence` | S04 needs refinement and extension, not a new theme layer. These tokens already encode the approved DESIGN_DIRECTION palette. |
| Web companion shell | `BentoAppFrame`, `BentoShell`, `BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline` | The web routes already render through these primitives, so premium refresh should come from tightening composition and token usage rather than route-local ad hoc markup. |
| Milestone continuity verification | `scripts/verify-s01-live-continuity.sh` | S01 explicitly established this as the highest-signal continuity diagnostic because it reports mobile, web, and smoke phases separately. |
| Import/match/detail truth surfaces | `DraftReviewView` identifiers and `PeopleOrganizationViewModel.PersonDetailSnapshot` projections | S03 made these the durable observability surfaces for enriched review and merged history. Styling should project them, not bypass them. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento visual direction: warm editorial light theme, graphite dark theme, restrained evergreen accent, premium hierarchy, and explicit anti-patterns to avoid.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token source already aligned to `DESIGN_DIRECTION.md`; reuse for all S04 mobile work.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — core iOS structural primitives (`BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge`); preferred seam for shared refinements.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already Bento-styled launcher with hero + entry surfaces; likely needs premium hierarchy refinement, not structural replacement.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — central M002 review surface with separate import-trust and match-trust sections plus stable identifiers; highest-value mobile screen for S04.
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift` — still plain `Form`-based and visually behind the newer Bento screens; clear S04 candidate.
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` — also plain `Form`-based with inline error labels; likely needs Bento treatment while preserving existing identifiers.
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` — plain `Form`-based permission and fixture picker flow; needs visual alignment with the rest of capture/import flows.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already Bento-styled and includes the unresolved relaunch-sensitive recovery row surface from S01; changes here must preserve `recoveredDraftRow` behavior.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects merge continuity and imported truth through Bento sections; strongest mobile proof surface for R021 + R024 assembly.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already Bento-based and exposes sync attention diagnostics; good candidate for subtle premium refinement without changing semantics.
- `web-companion/components/bento-shell.tsx` — shared app frame, top bar, and hero shell for web routes.
- `web-companion/components/bento-primitives.tsx` — reusable web status/metric/list/timeline primitives; central place to adjust shared web visual language.
- `web-companion/app/globals.css` — tokenized palette, halo treatment, radii, shadows, spacing, and Bento shell CSS; already mirrors `DESIGN_DIRECTION.md` closely.
- `web-companion/app/(app)/people/page.tsx` — overview page already composed from Bento primitives and sync/read-model seams; likely refinement target, not rewrite.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail page already uses read-model detail/timeline/source continuity and is a direct milestone-close proof surface.
- `web-companion/app/(app)/circles/page.tsx` — circles route already follows the shared shell and preserves `getCircles`/`getSyncPanel` seams.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — authoritative UI proof for new import entrypoints, review diagnostics, and ambiguous matching behavior; protect these identifiers.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — authoritative People/Recall/detail flow proof, but currently references some identifiers that must remain valid if S04 reshapes sections.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — stable sync diagnostic proof surface for attention and healthy states.

## Constraints

- S04 primarily owns **R024**, but milestone closeout also has to support **R019** and **R020** truthfully; visual refresh cannot break the real hosted continuity seam or the proven UI surfaces.
- The product must remain local-first. Premium polish cannot make account-backed sync look like a prerequisite for useful capture or recall.
- The design direction explicitly forbids generic AI styling: no purple/cyan gradient clichés, no neon green brand wash, no noisy pills everywhere, no toy-like over-rounding, no decorative color overload.
- Use semantic Apple/SwiftUI-friendly styling on iOS where possible. `DESIGN_DIRECTION.md` explicitly prefers semantic behavior with brand tokens layered on top rather than fighting platform conventions.
- Preserve stable accessibility identifiers already used by UI tests unless the tests are updated in the same slice. The import entrypoints, review controls, recovery row, sync labels, and detail identifiers are part of the proof contract now.
- Do not build a second observability path just for design work. Existing status, diagnostics, match, and continuity surfaces are the intended inspection boundary.
- Web work must stay on the existing session/data seams (`protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `getPersonDetail`, `getCircles`, live/seed continuity routing). Styling should not bypass these contracts.

## Common Pitfalls

- **Treating S04 as screenshot polish only** — Avoid by tying every refresh decision to a real touched screen and a reusable token/component seam on iOS or web.
- **Breaking truthful proof through identifier churn** — Avoid by preserving existing accessibility/test IDs or updating tests immediately with the same change.
- **Over-styling plain import forms without migrating them into Bento primitives** — Avoid by converting `EmailSignatureImportView`, `LinkedInImportView`, and `PhoneContactImportView` into the same card/section language already used by capture/review/detail.
- **Accidentally flattening trust surfaces** — Avoid by keeping import trust, match trust, validation state, and sync attention visually distinct, matching S03 decision D047.
- **Relying on `xcodebuild -only-testing` success text alone** — Avoid by checking whether tests actually executed and preferring the continuity script or broader commands when selector behavior is suspect.
- **Diverging mobile and web Bento semantics** — Avoid by using the same palette intent and hierarchy rules across `BentoTheme.swift` and `app/globals.css` rather than creating route-specific color logic.

## Open Risks

- The unresolved S01 relaunch recovery fragility (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) may still block claims of fully retired UI-proof caveats unless S04 either fixes it or truthfully replaces the proof boundary.
- Some targeted Xcode selector commands may still false-green with `Executed 0 tests`, which can contaminate milestone proof if not called out explicitly.
- The three import entry screens are still visually behind the newer Bento surfaces; if left unchanged, the milestone may fail the “assembled premium product” bar even if review/detail pages are polished.
- Mobile and web already have parallel Bento layers, but they are not mechanically shared. Small token drift between `BentoTheme.swift` and `globals.css` could create subtle cross-surface mismatch if S04 edits one side only.
- The web pages currently use static session/seed examples in route components. S04 proof should focus on seam preservation and styling quality, not over-interpret those route stubs as production auth changes.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed at `~/.gsd/agent/skills/swiftui/SKILL.md`) | available / installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discoverable via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | discoverable via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `vercel-react-best-practices` (installed, broadly relevant to React/Next) | available / installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discoverable via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | discoverable via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser verification | `playwright-dev` (installed, but aimed at Playwright development rather than app testing) | available / installed |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | discoverable via `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Existing Bento visual contract, palette, typography, and anti-patterns (source: `DESIGN_DIRECTION.md`)
- Slice ownership and active requirement mapping for R024 with support obligations for R019/R020 (source: preloaded `.gsd/milestones/M002/M002-ROADMAP.md`, `.gsd/milestones/M002/M002-CONTEXT.md`, `.gsd/REQUIREMENTS.md`)
- Live continuity proof boundary and remaining UI-proof caveats (`scripts/verify-s01-live-continuity.sh`, unresolved relaunch regression, false-green selector risk) (source: preloaded `S01-SUMMARY.md`)
- Imported-source entrypoints, review diagnostics, and saved-source continuity patterns (source: preloaded `S02-SUMMARY.md` and code in `AllMyCircles/Features/Capture/Views/*ImportView.swift`, `DraftReviewView.swift`)
- Store-owned match truth, separate trust cards, and saved-detail merge/source projection patterns (source: preloaded `S03-SUMMARY.md`, `DraftReviewView.swift`, `PersonDetailView.swift`)
- iOS Bento tokens and reusable primitives already in use on capture/people/sync surfaces (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`, `ValidationStatusCard.swift`)
- Web Bento shell and tokenized CSS already applied to people/detail/circles routes (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Current mobile UI proof identifiers and flows for imports, recall/detail, and sync status (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
