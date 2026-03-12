# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019** and **R020** at milestone-close. In practice, this slice is less about inventing new product behavior and more about assembling the already-proven S01–S03 seams into one coherent, premium system without breaking the proof boundary. The main implementation risk is not token creation itself — much of the Bento system already exists in both SwiftUI and the web companion — but accidentally weakening stable diagnostics, accessibility identifiers, or the already-truthful hosted continuity path while doing visual cleanup.

The codebase already shows the chosen direction clearly: a warm editorial-paper light mode, graphite dark mode, restrained evergreen/support/warm accents, one emphasized hero card per screen, and reusable Bento primitives on both iOS and web. The strongest approach for S04 is to **extend and standardize these existing primitives rather than re-theme screens ad hoc**. For milestone proof, the authoritative execution surface remains the hosted continuity script plus the existing imported-source/detail suites and web continuity tests. Research confirms the remaining delivery risk is still R020: the mobile proof story has known red/fragile paths, so S04 closeout must be explicit about what is green, what is partially green, and what remains caveated.

## Recommendation

Take a **composition-first assembly pass**:

1. Treat `BentoTheme.swift` + `BentoCard.swift` and `web-companion/app/globals.css` + `components/bento-*.tsx` as the system-of-record for visual tokens/primitives.
2. Refresh only the milestone-touched screens/routes already identified in the slice plan: capture, review, people, person detail, circles, sync, and the corresponding companion pages.
3. Preserve all stable identifiers and diagnostic/trust sections exactly where tests and downstream slices already rely on them.
4. Keep milestone proof anchored to the already-executing seams: `scripts/verify-s01-live-continuity.sh`, imported-source/detail tests, and web continuity/lint/browser verification.
5. Document R020 caveats plainly instead of trying to mask them with broader selector targeting or design-only verification.

This minimizes churn, preserves S01–S03 truth surfaces, and best satisfies R024 without regressing R019/R020 support.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` | Already encode the approved Bento palette, spacing, radius, confidence, and status semantics for SwiftUI. |
| Shared web styling | `web-companion/app/globals.css`, `components/bento-shell.tsx`, `components/bento-primitives.tsx` | Already mirror the Bento hierarchy on the companion without introducing a new runtime seam. |
| Draft review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | Already keeps import trust, match trust, diagnostics, and finalize readiness separate with stable identifiers from S02/S03. |
| Saved continuity detail projection | `AllMyCircles/Features/People/Views/PersonDetailView.swift` + `PeopleOrganizationViewModel.PersonDetailSnapshot` | Already exposes merge/source/encounter continuity as the user-facing truth surface instead of raw store internals. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Fastest and most trustworthy end-to-end proof for the supported live boundary. |
| Companion page shell | `BentoAppFrame` / `BentoShell` | Gives a consistent web frame and hero composition without per-page duplication. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative SwiftUI token layer for palette, spacing, radius, confidence, and status tones. Matches `DESIGN_DIRECTION.md` closely.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable mobile card/section/field wrappers. Important pattern: emphasized hero cards use restrained gradients and slightly stronger borders instead of loud fills.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already follows the “single hero + grouped launchers” composition. Reuse this pattern for other touched screens rather than inventing denser layouts.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — core S04 trust surface. Must preserve section boundaries for identity, encounter context, import trust, match trust, diagnostics, and finalize state.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already demonstrates the intended premium composition: one hero, optional recovery card, then recall and list sections.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-detail continuity UI. Reuse its projected data; do not re-derive merged/source state in the view.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — simple circle summary surface that should remain calm and content-first.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — existing failure visibility surface. Styling changes must not reduce visibility of phase/code/summary/retry details.
- `web-companion/app/globals.css` — existing web Bento token system with warm paper/graphite palette, halo background, hero cards, sticky topbar, and restrained metrics.
- `web-companion/components/bento-shell.tsx` — app frame and per-route shell abstraction. This is the right seam for cross-route premium consistency.
- `web-companion/components/bento-primitives.tsx` — web primitives for section headers, status cards, metrics, lists, pills, panels, and timeline.
- `web-companion/app/(app)/people/page.tsx` — demonstrates proper Next.js server-component pattern: parallel data fetch with `Promise.all`, no new client state, and continued use of existing data seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — strongest companion detail example; preserves merged identity, encounter continuity, and source continuity through the established read-model contract.
- `web-companion/app/(app)/circles/page.tsx` — companion route that proves the Bento shell can wrap non-people routes without bypassing `protectAppRoute` / `getCircles` / `getSyncPanel`.
- `DESIGN_DIRECTION.md` — primary design contract: premium not flashy, limited accents, one premium hero area per screen, cards with structure over saturation, and strong semantic hierarchy.
- `.gsd/milestones/M002/slices/S04/S04-PLAN.md` — explicit proof boundary and touched-file list for the slice.
- `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md` — shows the real closeout boundary: R024 materially advanced, R019 still proven, R020 still open.

## Constraints

- **R024 is scoped to touched M002 surfaces only.** S04 does not need a whole-app redesign; it needs coherent premium treatment on milestone-touched mobile and web flows.
- **Do not weaken S01–S03 proof surfaces.** Stable accessibility identifiers and semantic sections in `DraftReviewView`, `PersonDetailView`, `PeopleHomeView`, and `SyncStatusView` are part of the testing/diagnostic contract.
- **The product remains local-first.** Visual work must not introduce dependencies that make account/backend availability a precondition for core capture/review flows.
- **Hosted proof is intentionally narrow.** S01 only proved the live contact/source-capture continuity seam, not a broader all-entity live-write surface.
- **Web refresh must stay on the existing App Router/data seams.** Pages currently read through `protectAppRoute`, `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles`; do not bypass those boundaries for styling convenience.
- **Human/UAT is required, but not sufficient alone.** The slice still needs executable proof; visual inspection only complements the existing continuity/test surfaces.
- **R020 caveats remain real.** The historical relaunch recovery regression and `-only-testing` selector/discovery quirk cannot be silently treated as resolved.

## Common Pitfalls

- **Collapsing trust surfaces into one pretty summary card** — Keep import trust, match trust, diagnostics, and finalize readiness separate in `DraftReviewView`; S03 explicitly established this separation for product trust and UI-test stability.
- **Restyling by copy/pasting colors per screen** — Reuse `BentoTheme` and `bento-*` primitives. Ad hoc styling will drift quickly across iOS and web.
- **Overusing accent color and pills** — `DESIGN_DIRECTION.md` explicitly warns against loud AI-tool aesthetics and too many colored pills. Use one hero/status emphasis per screen.
- **Breaking accessibility/test hooks during layout cleanup** — Preserve identifiers like `recoveredDraftRow`, `personDetail...`, `sync...`, and draft review IDs. Styling work must wrap these hooks, not rename them casually.
- **Treating green selector output as proof when `Executed 0 tests`** — For milestone-close claims, rely on the hosted continuity script and actually executing suites, then call out selector quirks honestly.
- **Adding client-side complexity to web routes** — The current companion pages are lightweight server components with parallel fetches. Keep that pattern to avoid unnecessary hydration and bundle growth.

## Open Risks

- **R020 remains the main milestone-close risk.** Even if S04 visual work is strong, the milestone cannot honestly claim full proof retirement while targeted mobile paths remain red or selector-fragile.
- **Design drift between iOS and web.** Both platforms now have parallel Bento systems, but there is no shared generated token source; manual drift is possible if one side is adjusted without the other.
- **Visual churn could obscure diagnostics.** Cards and hero emphasis can accidentally demote failure summaries, ambiguous-match guidance, or imported-source diagnostics below the fold or into visually weak regions.
- **Companion shell polish could hide data-contract regressions.** Web routes must continue to prove continuity through the existing server/data seams, not through a decorative but disconnected shell.
- **Ambiguous-review flows are especially sensitive.** S03’s persisted match state is authoritative; UI-only embellishments around merge/new decisions can easily conflict with the actual store-owned contract.

## Active Requirements This Slice Owns or Supports

- **R024 — Bento-guided premium UI refresh for M002 surfaces** — **Primary owner**: S04. Research focus: shared token/primitives, touched-screen scope, one-hero-per-screen rule, preservation of trust/diagnostic surfaces during visual assembly.
- **R019 — Production-ready backend continuity** — **Supporting slice**: S04. Research focus: ensure the assembled refresh does not bypass or regress the live mobile/backend/web continuity seam proven in S01.
- **R020 — Stable full-surface verification for capture, recall, and sync** — **Supporting slice**: S04. Research focus: keep milestone-close proof truthful, preserve executable surfaces, and document unresolved relaunch/selector gaps rather than overstating closure.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling** — already validated in S03, but S04 materially depends on it. Research focus: preserve the review/detail truth surfaces and do not flatten them during the Bento refresh.
- **R010 — Failure visibility for sync and data confidence** — already validated, but S04 must preserve it. Research focus: sync failure panels, imported-source diagnostics, and ambiguous-match attention states must remain user-visible.

## Skill Discovery

Installed skills directly relevant to this slice:

- **`frontend-design`** — installed at `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`; highly relevant for premium UI composition and non-generic aesthetics.
- **`swiftui`** — installed at `/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md`; directly relevant for the mobile surfaces in this slice.
- **`vercel-react-best-practices`** — installed at `/Users/solvely/.agents/skills/vercel-react-best-practices/SKILL.md`; directly relevant for companion Next.js route composition and performance-safe refactors.
- **`playwright-dev`** — installed at `/Users/solvely/.agents/skills/playwright-dev/SKILL.md`; potentially relevant for browser-side verification if the slice expands web proof work.

Additional promising skills discovered via `npx skills find` (not installed):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |
| Playwright | `microsoft/playwright-cli@playwright-cli` | available — `npx skills add microsoft/playwright-cli@playwright-cli` |

## Directly Relevant Technology Notes

### SwiftUI
- The mobile Bento system is already implemented as reusable theme primitives rather than view-local constants.
- Existing screens follow a clear pattern: `ScrollView` + vertical stack + one emphasized hero + several calmer `BentoSection`s.
- This supports S04’s requirement well: extend the shared system, don’t branch into bespoke layouts.

### Next.js App Router / React Server Components
- Companion routes are already implemented as async server components.
- Data fetches use `Promise.all` where independent (`people/page.tsx`, `circles/page.tsx`), which aligns with Vercel best practices for avoiding waterfalls.
- There is no evidence that S04 needs new client components; preserving the current server-first pattern will keep the companion lightweight and coherent.

### Browser-based local verification
- S04’s truthful summary relies on browser verification of local routes (`/people`, `/people/person-jordan`, `/circles`) plus explicit no-console/no-network-error checks.
- This is a good fit for UI confirmation of R024, but it must remain supplemental to the existing contract/integration tests.

## Sources

- Bento visual contract and anti-patterns come from `DESIGN_DIRECTION.md`.
- Mobile token/primitives and touched-screen composition come from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `BentoCard.swift`, `CaptureHomeView.swift`, `DraftReviewView.swift`, `PeopleHomeView.swift`, `PersonDetailView.swift`, `CirclesHomeView.swift`, and `SyncStatusView.swift`.
- Web token/primitives and companion composition come from `web-companion/app/globals.css`, `web-companion/app/layout.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx`.
- Proof boundary and closeout caveats come from `.gsd/milestones/M002/slices/S04/S04-PLAN.md` and `.gsd/milestones/M002/slices/S04/S04-SUMMARY.md`.
- Upstream dependency risks and authoritative diagnostics come from the preloaded S01, S02, and S03 summaries.
