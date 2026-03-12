# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 — Bento-guided premium UI refresh for M002 surfaces** and directly supports **R019 — production-ready backend continuity**, **R020 — stable full-surface verification for capture/recall/sync**, and **R021 — higher-quality capture review, enrichment, and draft confidence handling** at the assembled milestone level. Based on the shipped S01–S03 handoff, this slice should not invent new product seams. The correct job is to **apply one coherent Bento system across the already-proven mobile and web flows**, then close the milestone with proof that the real hosted continuity path, imported-source review, ambiguous-match handling, and refreshed UI all work as one system.

The good news is the repo already contains the start of that system. On iOS, `BentoTheme.swift` and `BentoCard.swift` define a real shared palette, spacing, radius, card, section, badge, and field-surface vocabulary, and the touched M002 mobile surfaces already consume it: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`. On web, `web-companion/app/globals.css`, `components/bento-shell.tsx`, and `components/bento-primitives.tsx` establish a matching editorial-paper + evergreen shell across `/people`, `/people/[id]`, and `/circles`. That means S04 should behave like a **system-completion and proof slice**, not a greenfield redesign.

The main risk is not lack of design primitives; it is **incomplete assembly**. S01 still documents unresolved UI-proof fragility: the capture relaunch recovery test remains red, and some targeted `xcodebuild -only-testing` selectors can falsely report `Executed 0 tests`. S04 therefore needs two parallel tracks: (1) tighten the remaining visual/system consistency across the mobile/web surfaces already touched by S02/S03, especially around trust hierarchy and cross-surface parity; and (2) define milestone-close proof around **truthful executable surfaces** and explicit caveats where the selector quirk still exists. The strongest existing integration signal remains `bash scripts/verify-s01-live-continuity.sh`.

## Recommendation

Take a **Bento system completion** approach:

1. **Do not hand-roll new per-screen styling.** Reuse and extend the existing shared Bento primitives on both iOS and web.
2. **Treat the mobile capture/review/detail/sync flow and the web people/circles/detail flow as one assembled product surface.** Align hero hierarchy, section semantics, trust states, and tone usage across them.
3. **Use existing truth surfaces, not debug-only views, for milestone proof.** On mobile that means `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`, and their stable identifiers. On web that means the existing `people.ts` / `live-people.ts` read-model seam rendered through the Bento shell.
4. **Be explicit about verification reality.** S04 should prefer proof that actually executes (`scripts/verify-s01-live-continuity.sh`, real node tests, broad/direct UI test selectors that run) and document the still-fragile targeted selector shape rather than pretending it is solved if it still yields 0 executed tests.

In practice, S04 should focus on: shared token/component polish, remaining hierarchy cleanup, cross-surface parity between mobile/web sync and continuity surfaces, and milestone-close artifacts/UAT that prove the refreshed flows feel coherent and premium while preserving the S01–S03 runtime boundaries.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Premium palette and spacing for M002 surfaces | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already encodes the exact warm-paper / graphite / evergreen / warm-support direction from `DESIGN_DIRECTION.md`; avoids drift between screens. |
| Mobile card/section field hierarchy | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` (`BentoCard`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`) | Gives a reusable premium surface language; S04 should extend this instead of styling each view ad hoc. |
| Mobile proof surfaces for capture/review/people/sync | `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView` | These are already the real user-facing seams touched by M002. Styling anywhere else would miss the actual requirement boundary. |
| Web Bento shell and tokens | `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx` | The web companion already has a shared shell and tokenized primitives; S04 should deepen consistency rather than create route-specific markup systems. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Best current milestone-level integration signal because it executes real mobile/web checks and reports by phase. |
| Saved merge/source truth surfaces | `PeopleOrganizationViewModel.PersonDetailSnapshot`, `PersonDetailView`, `web-companion/app/(app)/people/[id]/page.tsx` | S03 intentionally moved truth out of UI-local heuristics; S04 should style/project these surfaces, not re-derive merge/source state. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative design brief. The repo direction is explicitly **premium, calm, product-led, tactile, and restrained**, with warm paper in light mode, graphite in dark mode, evergreen as primary accent, and warm ochre/support as limited supporting tones.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — iOS token layer for palette, spacing, radius, confidence tones, and status tones. This is the correct place to extend tokens if S04 needs more state colors or spacing variants.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS view primitives for hero cards, sections, confidence badges, and inset field surfaces. This is the main reusable component seam for the mobile refresh.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero + launcher cards. Good baseline for the M002 capture entry aesthetic; reuse its structure when aligning other screens.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — core S02/S03 review surface. It already encodes the critical trust separation: **import trust**, **match trust**, **diagnostics**, and **finalize readiness** as separate cards/sections. S04 should preserve this structure and improve visual hierarchy, not collapse it.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — recall/recovery/recent people shell. This is the assembled post-S03 People entrypoint and should visually match Capture and Sync rather than feel like an older tab.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-memory detail seam for circles, encounter history, source continuity, and merge outcome. It is the authoritative mobile proof surface for “assembled milestone” memory quality.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — sync/account status surface already using Bento cards. It should align more tightly with the web companion’s sync summaries because R019 support and milestone proof depend on visible continuity and retry state.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — projects `PersonDetailSnapshot`, `SourceCaptureSummary`, `MergeOutcomeSummary`, recent people, recall results, and empty state. This is a key read-model seam; S04 should not bypass it for bespoke presentation state.
- `web-companion/app/layout.tsx` — imports `globals.css` from the root App Router layout, which matches Next.js App Router guidance for global CSS at the root layout.
- `web-companion/app/globals.css` — tokenized web Bento system using CSS variables, prefers-color-scheme, shared cards, grids, pills, topbar, timelines, and responsive behavior. Strong basis for S04 web polish.
- `web-companion/components/bento-shell.tsx` — shared topbar + hero shell. Any new web route styling should compose from this rather than duplicate shell markup.
- `web-companion/components/bento-primitives.tsx` — reusable section headers, status cards, metric cards, list cards, pills, panels, and timeline. This is the correct web analogue to the iOS Bento primitives.
- `web-companion/app/(app)/people/page.tsx` — assembled web people overview showing recent people, search results, continuity, and route links. It already leans on the existing data seam and should be treated as the web counterpart of `PeopleHomeView` + `SyncStatusView`.
- `web-companion/app/(app)/people/[id]/page.tsx` — web person detail route showing merged profile, encounter continuity, source continuity, and circles through the same read-model contract.
- `web-companion/app/(app)/circles/page.tsx` — web circles route reusing the Bento shell with sync context and circle list/detail summaries.
- `web-companion/lib/data/people.ts` — the shared web read-model seam with seed and live runtime selection; S04 should keep styling changes above this boundary.
- `web-companion/lib/data/live-people.ts` — the live web continuity adapter introduced in S01; a core milestone proof dependency because R019 support is about real continuity, not seed-only polish.
- `screens/bento-home-screen.svg`, `screens/bento-scan-review-screen.svg`, `screens/bento-contact-memory-screen.svg`, `screens/bento-search-circles-screen.svg`, `screens/bento-web-dashboard-screen.svg` — visual references that likely represent the intended Bento direction for the touched surfaces. These should guide composition and hierarchy choices in S04.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Owned by S04.
  - Real slice target: mobile and web surfaces touched in S02/S03 must visibly share one premium Bento system rather than feeling like isolated restyles.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports this by ensuring the refreshed mobile/web continuity surfaces still read from the real hosted seam and make continuity state visibly legible.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports this through milestone-close proof. Research risk: some targeted Xcode selectors remain untrustworthy; proof must use actually executing commands or explicitly document remaining gaps.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 supports this by refining hierarchy and clarity on the review/detail surfaces built in S02/S03 rather than changing the review contract itself.

## Constraints

- **Do not bypass the proven runtime seams.** Mobile must continue using the real/fake sync runtime selection from S01 and web must continue routing through `people.ts` / `live-people.ts`. S04 is a presentation-and-proof slice, not a data architecture rewrite.
- **Preserve local-first behavior.** Any Bento refresh work must not assume backend connectivity is available before the app becomes useful.
- **Do not collapse trust surfaces.** S03 explicitly separated import trust from match trust in `DraftReviewView`; S04 should enhance hierarchy around that separation, not merge them into one ambiguous status block.
- **Preserve stable accessibility identifiers.** Existing UI tests depend on identifiers like `peopleRecallQueryField`, `recoveredDraftRow`, `personDetailView`, `syncStatusBadge`, `draftSourceProvenanceValue`, and many match-related identifiers in `DraftReviewView`.
- **Use actual touched surfaces only.** The requirement is scoped to M002 surfaces, not a whole-app redesign. Focus on capture entry, draft review, people/recall/detail, sync, and the relevant companion routes.
- **Web should remain App Router-compatible.** `web-companion/app/layout.tsx` already imports `globals.css` at the root, which matches current Next.js App Router guidance.
- **Truthful verification beats pretty proof.** S01/S03 already recorded that some `xcodebuild -only-testing` invocations can report success with `Executed 0 tests`; S04 cannot rely on those as standalone proof.

## Common Pitfalls

- **Treating S04 like a visual-only cleanup** — Avoid screenshot polish that ignores continuity and assembled behavior. The slice must prove the refreshed flows still work on real seams.
- **Creating new component vocabularies per screen** — Reuse `BentoTheme`/`BentoCard` on iOS and `globals.css`/`bento-primitives.tsx` on web. Ad hoc styling will fragment the milestone.
- **Collapsing import trust and match trust into one “status” treatment** — S03 intentionally split these; preserve that cognitive model.
- **Restyling around test hooks** — Any UI changes that remove or rename stable identifiers will regress the already-hard-won proof surfaces.
- **Relying on fragile class-path `-only-testing` selectors** — Prefer broad/direct selectors that are known to execute, and pair them with `scripts/verify-s01-live-continuity.sh`.
- **Adding live-only visual states without fallback behavior** — Sync/continuity UI must remain useful in fake/local modes and when live configuration is incomplete.
- **Letting web drift from mobile semantics** — The web companion should present the same continuity, circles, sources, merge, and retry story, not invent a second product language.

## Open Risks

- **R020 proof gap remains partly unresolved.** S01 still documents a red relaunch recovery UI test and false-green selector shapes. S04 milestone proof must either retire these or clearly replace them with stronger truthful proof.
- **Cross-surface parity may still be uneven.** Mobile has richer detail and review semantics than some web routes; S04 may need small web projection improvements so the assembled product feels truly coherent.
- **Bento tokens may be sufficient but not yet complete.** Current primitives cover cards/sections/pills/fields, but S04 may need shared treatment for hero metrics, section dividers, or denser diagnostic rows.
- **Responsive and motion polish on web is basic.** The CSS has responsive layout and hover transitions, but there is little richer motion or interaction polish. If S04 raises motion quality, it should do so conservatively and with reduced-motion support.
- **Design refresh can accidentally hide observability.** Over-softening failure and trust surfaces would weaken R010/R019 support; warning and danger states must stay clear.

## Implementation Constraints and Opportunities by Surface

### Mobile
- `CaptureHomeView` already feels closest to the intended Bento launcher pattern. Use it as the benchmark for hero weight, card density, and icon treatment.
- `DraftReviewView` is structurally strong but dense. Biggest opportunity is hierarchy refinement: sharper spacing between trust layers, stronger primary/secondary text contrast, and clearer emphasis on the finalize section without visually drowning diagnostics.
- `PeopleHomeView` should feel more like a premium dashboard and less like a utility list. It already has the right sectioning; S04 should align row treatments and hero summary tone with Capture and Sync.
- `PersonDetailView` is the strongest proof surface for S03 outputs. Opportunity: make merge continuity and source continuity feel intentionally premium, not just technically exposed.
- `SyncStatusView` is functional but comparatively plain. S04 should align its hero and detail sections with the confidence of Capture/People so continuity reads like a first-class product surface.

### Web
- `globals.css` already matches `DESIGN_DIRECTION.md` unusually well: warm-paper light theme, graphite dark theme, evergreen/warm accents, restrained shadows, editorial display font, and shared radius tokens.
- `/people` is the main assembled milestone dashboard on web. It already mixes sync, recency, search, and continuity. S04 should prioritize this route if only one web surface gets deeper polish.
- `/people/[id]` is the best web counterpart to mobile `PersonDetailView`; it should remain the desktop proof surface for merged history and source continuity.
- `/circles` is already in the Bento shell but should stay visually subordinate to people/detail if time is constrained; it supports assembled coherence more than core milestone novelty.

## Verification and Proof Guidance for Execution

Use these as the most trustworthy verification anchors for S04 work:

- `bash scripts/verify-s01-live-continuity.sh`
  - Best current integrated proof for live continuity.
- Mobile real surfaces and identifiers:
  - `CaptureHomeView.swift`
  - `DraftReviewView.swift`
  - `PeopleHomeView.swift`
  - `PersonDetailView.swift`
  - `SyncStatusView.swift`
- Web real surfaces and read-model routes:
  - `web-companion/app/(app)/people/page.tsx`
  - `web-companion/app/(app)/people/[id]/page.tsx`
  - `web-companion/app/(app)/circles/page.tsx`
- Existing executed tests and continuity contracts from S01–S03 summaries:
  - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
  - `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
  - `web-companion/src/__tests__/people-sync-continuity.contract.tsx`
  - `web-companion/src/__tests__/people-live-continuity.test.js`

For milestone-close proof, prefer a combination of:
- one truthful live continuity command,
- one or more actually executing mobile UI flows against refreshed surfaces,
- one web companion route/test verification pass,
- and an explicit note if any legacy targeted selector still returns 0 executed tests.

## Skill Discovery

Installed / already available in system prompt:
- **frontend-design** — directly relevant for the Bento premium UI refresh on mobile/web surfaces.
- **design-motion-principles** — relevant if S04 includes motion/interaction polish review, though this skill is audit-oriented and expects user confirmation before full audit workflow.
- **swiftui** — already installed and directly relevant for the iOS surfaces.
- **vercel-react-best-practices** — installed and relevant to the Next.js/React companion implementation.

Promising additional skills discovered (not installed):

| Technology | Skill | Status | Install command |
|------------|-------|--------|-----------------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | none installed via skills.sh; promising | `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | none installed via skills.sh; promising | `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | none installed via skills.sh; promising | `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | none installed via skills.sh; promising | `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Supabase / Postgres-backed web auth/data patterns | `supabase/agent-skills@supabase-postgres-best-practices` | none installed via skills.sh; promising but only tangential for S04 UI work | `npx skills add supabase/agent-skills@supabase-postgres-best-practices` |
| Next.js + Supabase auth | `sickn33/antigravity-awesome-skills@nextjs-supabase-auth` | promising if future live-auth web work expands, but less directly relevant than App Router patterns | `npx skills add sickn33/antigravity-awesome-skills@nextjs-supabase-auth` |

## Relevant Library / Framework Notes

### Next.js App Router
Context7 confirms the current web pattern is aligned with platform guidance:
- global CSS should be imported in the root App Router layout,
- root layouts must include `<html>` and `<body>`,
- and route components can remain server components by default.

That matches the existing structure in `web-companion/app/layout.tsx`, so S04 should keep extending the current App Router layout/shell approach rather than introducing a client-only design system wrapper.

## Sources

- Bento direction, palette, typography, and surface rules from `DESIGN_DIRECTION.md`.
- Mobile shared design primitives from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift`.
- Mobile touched M002 surfaces from `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, and `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`.
- Saved-memory/read-model projection seam from `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`.
- Web Bento shell and primitives from `web-companion/app/globals.css`, `web-companion/components/bento-shell.tsx`, and `web-companion/components/bento-primitives.tsx`.
- Web companion routes and read-model seams from `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, and `web-companion/lib/data/people.ts`.
- Existing slice handoff intelligence from the preloaded S01, S02, and S03 summaries.
- Next.js App Router styling/layout guidance via Context7 (`/vercel/next.js`, query: `App Router styling globals.css server components layouts responsive design and metadata best practices`).