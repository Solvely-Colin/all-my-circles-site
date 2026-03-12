# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the assembled milestone closeout for the M002 surfaces already changed in S01–S03 and is the primary owner of **R024 — Bento-guided premium UI refresh for M002 surfaces** while also supporting milestone-close proof for **R019 — production-ready backend continuity**, **R020 — stable full-surface verification for capture, recall, and sync**, and **R021 — higher-quality capture review, enrichment, and draft confidence handling**. The codebase already contains a meaningful Bento foundation on both iOS and web, but it is unevenly distributed: the token palette and core card/section primitives exist, several touched surfaces already use them, and the web companion has a coherent shell, yet the milestone-close burden is now about proving assembled consistency and truthful end-to-end behavior rather than inventing a fresh visual system.

The strongest S04 approach is to treat this as a **finish-and-proof slice**, not a greenfield redesign. Reuse the existing Bento token systems (`BentoTheme` on iOS and CSS variables + `BentoShell`/`bento-primitives` on web), extend only where the current patterns show obvious gaps, and focus implementation on the user-visible paths M002 actually touched: mobile capture home, draft review, people home, person detail, sync status, and the companion people/circles/detail surfaces. Pair that with milestone-proof artifacts that explicitly distinguish **real executed proof** from the still-fragile Xcode selector path. The biggest risk is over-rotating into cosmetic churn while leaving the known S01 UI-proof caveat vague or unresolved.

## Recommendation

Use the existing Bento systems as the sole styling authority and close S04 with two coordinated outcomes:

1. **Visual system completion on touched flows**
   - Keep using `BentoTheme`/`BentoCard`/`BentoSection`/`BentoFieldSurface` on iOS.
   - Keep using `globals.css` tokens plus `BentoShell` and `bento-primitives` on web.
   - Tighten consistency on hero treatment, card hierarchy, support/warning/success semantics, and spacing across the touched M002 screens rather than introducing new visual idioms.

2. **Truthful assembled milestone proof**
   - Use `scripts/verify-s01-live-continuity.sh` as the authoritative executed continuity proof for R019.
   - Use the already-real targeted suites from S02/S03 for imported-source, review, matching, and saved-detail proof.
   - For R020, explicitly document that targeted `xcodebuild -only-testing` remains discovery-fragile and either retire it with a stronger command contract or treat a broader executable UI command plus the continuity script as the truthful replacement proof.

In short: **don’t hand-roll a second design system, don’t invent a new proof harness, and don’t claim selector reliability that the repo has not actually earned.**

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile visual language | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already maps the design doc palette/tone model into reusable SwiftUI primitives used by capture, people, and sync screens. |
| Shared web Bento shell and primitives | `web-companion/components/bento-shell.tsx` + `web-companion/components/bento-primitives.tsx` + `web-companion/app/globals.css` | Already provides a coherent page shell, metric/panel/list/pill primitives, and tokenized CSS variables for the touched companion routes. |
| Live continuity proof | `scripts/verify-s01-live-continuity.sh` | S01 established this as the most trustworthy executed proof because it reports mobile/web/smoke phases separately and runs real tests. |
| Imported-source + matching truth surfaces | Persisted draft fields in `ContactDraft`, store-owned matching in `RelationshipMemoryStore`, and projected detail snapshots from `PeopleOrganizationViewModel` | S03 already made these the durable truth surfaces; S04 should style and verify them, not recreate logic in the UI layer. |
| Existing premium direction | `DESIGN_DIRECTION.md` and `screens/bento-*.svg` | The palette, hierarchy, and “warm editorial paper + evergreen” direction are already defined; S04 should implement against them rather than reinterpret the brand. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative visual direction. Key constraints: calm premium surfaces, restrained neutral foundation, deep evergreen primary accent, warm support accent, minimal blue, and “one premium hero area per screen.”
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile design tokens. It directly mirrors the design doc palette and establishes `StatusTone`, `FieldConfidence`, spacing, and radius scales.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — mobile shared primitives. Reusable premium card/section/field-surface primitives already exist and should stay the base layer for S04.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already expresses the Bento launcher pattern with one emphasized hero plus calmer entry cards. Good baseline for other touched capture surfaces.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already separates import trust, match trust, diagnostics, and finalize readiness into explicit sections. This is the most important mobile S04 truth surface for R021 + R024.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — contains the recovery row (`recoveredDraftRow`), recall UI, recent people list, and results/empty states. This is also the unresolved relaunch proof surface from S01.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merged-history visibility, source captures, and membership state via Bento sections. This is the primary saved-memory proof surface from S03.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already uses Bento hierarchy and keeps sync attention/failure details inspectable. This is the key mobile support surface for R019/R020/R010.
- `web-companion/app/globals.css` — web token layer. It already encodes the same warm paper / graphite / evergreen / warm accent palette and hero/card styling.
- `web-companion/components/bento-shell.tsx` — app frame + page shell pattern with one premium hero area and calm navigation chrome.
- `web-companion/components/bento-primitives.tsx` — current reusable card, panel, metric, list, pill, section-header, and timeline pieces.
- `web-companion/app/(app)/people/page.tsx` — people overview route already uses the Bento shell while staying on `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams.
- `web-companion/app/(app)/circles/page.tsx` — circles route shows the intended web pattern: shared shell + metrics + preserved sync diagnostics.
- `web-companion/app/(app)/people/[id]/page.tsx` — person detail route preserves merged identity, timeline, and source continuity on the same read-model seam.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — contains the still-relevant relaunch recovery test proving the `recoveredDraftRow` path.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — the best current UI proof for import-review-match flows added in S02/S03.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` and `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — existing targeted proof surfaces for sync and recall, but S01/S03 warn that selector/discovery reliability is still fragile.

## Slice-Owned / Supported Requirements

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the owning slice.
  - Research target: ensure the refresh is coherent across all touched M002 mobile and web surfaces, uses reusable tokens/components, and stays tied to real runtime data/flows.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must not re-implement continuity, but milestone-close proof has to visibly exercise the live mobile/backend/web path established in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must either retire or truthfully replace the selector-based proof caveat that remains from S01/S03.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 should preserve and visibly elevate those trust surfaces instead of diluting them during visual refresh.

## Constraints

- **Local-first remains non-negotiable.** S04 cannot make backend availability a prerequisite for first useful capture; visuals and proof must respect the existing local-first capture/recovery path.
- **Use the already-proven continuity boundary.** S01 explicitly only proved the hosted contact/source-capture seam. S04 should not imply full hosted entity coverage for circles/events/encounters beyond what is actually proven.
- **Do not bypass store-owned truth.** Matching and finalize branching are store-owned in `RelationshipMemoryStore`; UI work must project persisted state, not recreate duplicate heuristics.
- **Import trust and match trust must remain separate.** S03 established separate review cards and stable identifiers for these concerns; S04 should refine them visually, not collapse them.
- **Accessibility identifiers are part of the contract.** Tests depend on IDs like `recoveredDraftRow`, `draftFinalizeButton`, `draftMatchSectionTitle`, `syncStatusBadge`, `recentPersonRow_*`, and `personDetailSourceCaptureRow_*`.
- **Web routes must stay on existing data/auth seams.** `protectAppRoute`, `getRecentPeople`, `getCircles`, `getSyncPanel`, and `getPersonDetail` are the intended read-model boundaries.
- **One premium hero per screen.** The design direction explicitly warns against many competing highlights; current code already mostly follows this.
- **Do not create a second token vocabulary.** The mobile palette in `BentoTheme` and the web CSS variables already match the design doc closely.

## Common Pitfalls

- **Cosmetic churn detached from product truth** — Avoid introducing styling changes that don’t preserve persisted diagnostics, merge visibility, source continuity, or sync attention surfaces. R024 is a product-surface requirement, not a screenshot exercise.
- **Breaking UI tests by renaming identifiers during polish** — Many M002 proof surfaces rely on stable accessibility identifiers. Preserve them even if layout/styling changes.
- **Claiming R020 is solved because targeted commands are green** — S01 and S03 both warn that some `-only-testing` commands can still report success with `Executed 0 tests`. Milestone proof must call out which commands executed real tests.
- **Overusing accent colors and pills** — The design direction explicitly warns against “too many colored pills” and loud, generic AI-tool styling. Current code already uses many pills; S04 should consider reducing or prioritizing them rather than adding more.
- **Diverging mobile and web design languages** — Right now both token layers follow the same palette and calm hierarchy. S04 should deepen that alignment, not let each surface drift into separate aesthetics.
- **Flattening trust cues into a single status card** — S03 intentionally separated import uncertainty from duplicate-match uncertainty. Preserve that cognitive separation.
- **Relying on stale assumptions about web verification** — S01 established that the truthful web proof surfaces are node tests, not browser E2E.

## Open Risks

- The unresolved `testFixtureScanReviewRecoversDraftStateAfterRelaunch` failure still threatens milestone-close proof if S04 does not either fix the recovery anchor path or explicitly replace it with stronger truthful proof.
- The targeted Xcode selector/discovery quirk may still produce false confidence if milestone closeout relies on `-only-testing` output without checking execution counts.
- Web and iOS already share tokens conceptually, but they are maintained separately. Small visual drift can accumulate unless S04 explicitly compares touched surfaces against the same Bento principles.
- `DraftReviewView` is already very dense. A premium refresh could accidentally worsen scannability if it adds decoration without clarifying hierarchy.
- `PeopleHomeView` is both a design surface and the recovery proof surface. Changes there can easily destabilize the already-fragile relaunch flow if not verified carefully.

## Verification Implications for S04

### Highest-signal existing proof surfaces
- `bash scripts/verify-s01-live-continuity.sh`
  - Best current proof for R019.
  - Also the most trustworthy executed integration signal in the milestone overall.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - Best mobile UI proof for S02/S03 assembled flows: import entrypoints, review trust surfaces, ambiguous match decisions, and finalize blocking.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`
  - Critical for the older capture/recovery gap; especially `testFixtureScanReviewRecoversDraftStateAfterRelaunch`.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - Best targeted sync-attention UI surface if execution is real.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
  - Existing recall UI proof surface, but still needs truthful execution confirmation.
- Web node tests under `web-companion/src/__tests__/*live-continuity*` and related people continuity tests
  - These remain the truthful companion proof surfaces.

### What S04 proof likely needs to show
- Mobile capture/import/review/detail/sync screens visibly share one Bento-guided hierarchy and token system.
- Web people/circles/person-detail routes visibly share the same Bento direction and still read through the same auth/read-model seams.
- Live continuity proof still passes after visual refresh work.
- The M001/M002 UI-proof caveat is either materially reduced or truthfully replaced by a documented stronger proof contract.

## Skills Discovered

Installed skills already relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| UI refresh across mobile/web | `frontend-design` | installed |
| SwiftUI app work | `swiftui` | installed |
| Motion/interaction review if S04 adds animation polish | `design-motion-principles` | installed |
| React/Next.js performance and product patterns | `vercel-react-best-practices` | installed |

Promising not-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser testing | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available — install with `npx skills add microsoft/playwright-cli@playwright-cli` |

## Sources

- Bento visual direction, palette, and component rules (source: `DESIGN_DIRECTION.md`)
- Research template structure and expectations (source: `~/.gsd/agent/extensions/gsd/templates/research.md`)
- Existing mobile Bento tokens and primitives (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Existing mobile touched surfaces for capture, people, detail, and sync (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Existing web Bento shell, primitives, and tokenized styling (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Existing web companion touched routes (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`)
- Existing and fragile mobile proof surfaces, especially relaunch recovery and additional-ingestion review (source: `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, plus grep of related accessibility identifiers)
- Slice dependencies and proof caveats carried from prior slices (source: preloaded S01, S02, and S03 summaries in the auto-mode context)
