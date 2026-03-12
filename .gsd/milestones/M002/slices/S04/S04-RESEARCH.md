# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 (Bento-guided premium UI refresh for M002 surfaces)** and supports **R019 (production-ready backend continuity)**, **R020 (stable full-surface verification for capture/recall/sync)**, and **R021 (higher-quality capture review, enrichment, and draft confidence handling)**. Based on the shipped S01–S03 code, the slice should be treated as an **assembly and proof slice**, not a greenfield design pass. The strongest path is to finish the Bento refresh by tightening a shared design system across the already-touched mobile and web surfaces, then close the milestone with truthful integrated proof that uses the durable seams established earlier rather than inventing new ones.

The codebase already contains a meaningful Bento foundation on both platforms: SwiftUI has `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and multiple refreshed screens; the web companion has shared shell/primitives and a tokenized `globals.css`. The main gap is not “missing Bento” so much as **incomplete consistency and assembled milestone proof**. Mobile surfaces are farther along than web in grounded product truth surfaces, while web is visually coherent but still partly hard-coded around seeded demo content and some generic copy. S04 should therefore focus on: (1) cross-surface consistency on the actual touched flows, (2) avoiding a cosmetic-only pass that bypasses persisted trust/diagnostic surfaces, and (3) closing milestone proof with explicit acknowledgement that the Xcode targeted-selector quirk still exists.

## Recommendation

Take an **assembly-first approach**:

1. **Use the existing Bento token/component system, do not redesign from scratch.** Reuse `BentoTheme` on iOS and the web `globals.css` + `bento-*` primitives.
2. **Concentrate styling work on the real M002 flows** already touched by S01–S03:
   - Mobile: `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`
   - Web: `app/(app)/people/page.tsx`, `app/(app)/people/[id]/page.tsx`, `app/(app)/circles/page.tsx`
3. **Keep trust surfaces visible.** Imported-source diagnostics, match attention, merge outcome, source continuity, and sync failure details are part of the product promise; styling must amplify them, not flatten them.
4. **Close S04 with truthful integrated proof.** The most trustworthy integration signal remains `scripts/verify-s01-live-continuity.sh`. For R020 support, milestone proof should explicitly distinguish between genuinely executed tests and selector-driven commands that may still report `Executed 0 tests`.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Premium card/surface styling on iOS | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` + `BentoTheme.swift` | Already encodes the light/dark palette, radius, emphasis, and tone model aligned with `DESIGN_DIRECTION.md`. |
| Shared section hierarchy on iOS | `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge` | Keeps all touched screens visually consistent and preserves accessibility identifiers/tests. |
| Premium shell and primitives on web | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | Provides an existing tokenized shell and reusable UI language for people, circles, and detail routes. |
| Continuity regression proof | `scripts/verify-s01-live-continuity.sh` | Highest-signal real integration proof across mobile/backend/web on the supported boundary. |
| Saved truth for people detail / merge continuity | `PeopleOrganizationViewModel.PersonDetailSnapshot` projections | Already gives the truthful surface for merged history, source continuity, and detail rendering. |
| Draft trust / matching review state | `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState` projected in `DraftReviewView` | Avoids re-deriving UI state or introducing styling-only summaries that drift from persisted truth. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction. Warm editorial paper light theme, graphite dark theme, deep evergreen primary accent, restrained support blue and warm ochre, one hero moment per screen, and an explicit warning against neon/purple gradient AI aesthetics.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — mobile design tokens already match the design doc closely. This is the correct place to extend shared spacing/radius/tone behavior if S04 needs more primitives.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared SwiftUI card/section/field primitives. Follow this pattern instead of per-screen custom backgrounds.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hierarchy well: one hero card, grouped entry launcher section, restrained secondary tiles. Good baseline for remaining capture-surface polish.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the most important S04 mobile truth surface. It already separates identity, encounter context, import trust, match trust, diagnostics, and finalize state. Styling changes should preserve that separation because it directly supports R021 and R010.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — strong Bento structure for recall and recovery, and contains the recovery anchor `recoveredDraftRow` that matters to the lingering S01 relaunch regression.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative mobile detail surface for merge continuity and source-capture visibility. S04 should make this feel premium without reducing data density or hiding source evidence.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already aligned with the Bento system and exposes sync state, failure summary, and retry action. Good proof surface for S01/S04 continuity assembly.
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — projects the saved-memory surfaces S04 should trust: `PersonDetailSnapshot`, `MergeOutcomeSummary`, `SourceCaptureSummary`, circle memberships, and encounter timeline.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` — source of truth for mobile sync badge, pending state, failure summary, and retry affordance. UI polish must not bypass its semantics.
- `web-companion/app/globals.css` — web token layer already mirrors the design direction closely, including warm light theme, dark theme, display/body font split, halo backgrounds, pills, timeline, shell, and cards.
- `web-companion/components/bento-shell.tsx` — reusable app frame and hero shell for web. This is the right place to keep page chrome consistent, not page-local rewrites.
- `web-companion/components/bento-primitives.tsx` — section headers, status cards, metric cards, list cards, pills, panels, timeline. Reuse and extend if needed instead of building one-off sections.
- `web-companion/app/(app)/people/page.tsx` — current assembled overview route for recency, search, retry context, and surface navigation. It is visually coherent but still partially demo-oriented (`query: 'climate'`, hard-coded “Search focus”).
- `web-companion/app/(app)/people/[id]/page.tsx` — current detail route for merged profile, timeline grouping, and source continuity. Good S04 target because it already exposes product truth, not just mock styling.
- `web-companion/app/(app)/circles/page.tsx` — companion circles route already shares the Bento shell and reads via existing seams. Useful for consistency proof but lower priority than people + detail.
- `web-companion/lib/data/people.ts` — current shared web data seam. Important constraint: some route content is still seed-backed unless `live-continuity` or `AMC_WEB_CONTINUITY_RUNTIME=live` is used.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the accountable slice.
  - The codebase already partially advances this requirement, but milestone-close proof must show the touched mobile and web flows feel intentionally unified and premium, not just “less raw.”

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 does not own backend wiring, but assembled milestone proof must exercise the real hosted continuity path introduced in S01 and avoid seed-only claims.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must be careful not to overstate proof. Targeted selectors remain fragile; milestone-close research should assume truthful proof may require broader runs and the S01 continuity script.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S03 already validated the requirement. S04 supports it by keeping import trust, match trust, diagnostics, and finalize readiness legible and premium across the refreshed review/detail surfaces.

## Constraints

- **Local-first remains non-negotiable.** S04 cannot make live backend availability a prerequisite for capture or everyday UI usefulness.
- **Use the real touched surfaces, not mockups.** The roadmap and context explicitly reject screenshot-only Bento work detached from reusable components and actual workflows.
- **Do not collapse trust surfaces for aesthetics.** `DraftReviewView` intentionally separates import trust and match trust; `PersonDetailView` intentionally keeps merged-history and source-capture evidence visible.
- **Web proof must respect runtime seams.** `web-companion/lib/data/people.ts` still supports both seeded and live-continuity modes; S04 proof should be explicit about which runtime is being exercised.
- **R020 is not automatically solved by styling work.** The S01/S03 summaries make clear that some `xcodebuild -only-testing` invocations can report success with `Executed 0 tests`.
- **Preserve accessibility identifiers.** Many mobile verification surfaces depend on identifiers such as `reviewCurrentDraftLink`, `recoveredDraftRow`, `draftReviewTitle`, `syncStatusBadge`, `personDetailMergeOutcome`, etc.

## Common Pitfalls

- **Cosmetic churn without shared primitives** — Avoid page-local custom colors/backgrounds. Extend `BentoTheme`, `BentoCard`, web primitives, or CSS tokens instead.
- **Overusing accent colors** — `DESIGN_DIRECTION.md` explicitly rejects loud color-heavy styling. One hero area per screen should earn emphasis; the rest should rely on hierarchy and spacing.
- **Flattening diagnostics into generic copy** — The sync, import, and matching systems already expose structured truth. Keep codes, phases, and state summaries inspectable.
- **Breaking UI tests while restyling** — Accessibility identifiers on recovery, review, sync, recall, and person-detail surfaces are part of the milestone’s proof story.
- **Mistaking existing Bento presence for completion** — The presence of tokens/components is not enough; S04 still needs consistent application and assembled proof across mobile and web.
- **Claiming broad live proof from seeded pages** — The companion can still render seeded data. Use the explicit live runtime seam when claiming continuity proof.

## Open Risks

- **R020 proof risk remains real.** The unresolved relaunch regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) and selector-discovery quirk can still undermine milestone-close claims if not handled truthfully.
- **Web may feel more editorial than product-operational if content remains overly static.** The current pages are polished, but some hard-coded labels/queries may weaken the sense of a real workspace.
- **Design consistency risk across platforms.** The mobile and web token systems are aligned in palette but not formally shared; divergence can creep in through ad hoc additions.
- **Information density risk on detail/review surfaces.** S04 needs to make the product feel premium without stripping useful evidence from merge/source/sync states.

## Implementation Constraints and Opportunities

### Mobile
- The shared mobile Bento primitives are already sufficient for most work. S04 likely needs **refinement, not more primitives**, unless new reusable patterns emerge for timeline rows, action clusters, or trust panels.
- `DraftReviewView` is a prime candidate for visual tightening because it currently carries the highest density and the most important trust states.
- `PersonDetailView` and `SyncStatusView` are good surfaces for finishing the “premium calm” direction because they already model hierarchy clearly.
- `PeopleHomeView` contains both the recovery entrypoint and recall surfaces, so any structural restyle there should preserve `recoveredDraftRow` and related identifiers.

### Web
- The web companion already has a strong tokenized baseline in `globals.css`; S04 should keep extending variables/classes rather than page-local inline styles.
- `BentoShell` and `bento-primitives` are the right abstraction points for any refresh to hero composition, metrics, panels, or list rows.
- The current pages are server-rendered and seam-driven; styling work should not change their data contracts or route protections.
- `people/page.tsx` is a likely candidate for making the “assembled milestone proof” feel more real by reducing static demo phrasing and leaning harder on actual sync/read-model values.

## Verification Implications for S04

The strongest truthful verification stack for this slice is likely:

1. **Run `bash scripts/verify-s01-live-continuity.sh`** as the authoritative mobile/backend/web continuity regression.
2. **Use existing mobile UI tests that actually execute** for capture/import/review/detail/sync surfaces, but report clearly when targeted selector invocations remain unreliable.
3. **Prefer broader or known-good commands over fragile class-path selectors** when assembling milestone proof.
4. **For web proof, exercise the real app routes and confirm the Bento shell still presents sync state, recent people, detail continuity, and source evidence without breaking existing seams.**

S04 closeout should explicitly separate:
- real executed integration proof,
- supported UI proof surfaces,
- and any remaining truthful caveat around the selector-discovery issue if it is not fully retired.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Web/front-end design | `frontend-design` | installed |
| Component systems / tokens | `building-components` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available (not installed) |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available (not installed) |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available (not installed) |
| Next.js best practices | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available (not installed) |
| Design tokens | `dylanfeltus/skills@design-tokens` | available (not installed) |
|

### Suggested install commands if the user wants them later
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add dylanfeltus/skills@design-tokens`

## Sources

- Design palette, restraint rules, and premium-direction constraints from `DESIGN_DIRECTION.md`.
- Mobile Bento token and primitive patterns from `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `AllMyCircles/Features/Shared/Bento/BentoCard.swift`.
- Touched M002 mobile surfaces from `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, and `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`.
- Saved truth / projected detail surfaces from `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`.
- Sync diagnostics truth surface from `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`.
- Web Bento shell, primitives, and token CSS from `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, and `web-companion/app/globals.css`.
- Web touched routes from `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, and `web-companion/app/(app)/circles/page.tsx`.
- Live-vs-seeded companion runtime constraints from `web-companion/lib/data/people.ts`.
- Skill availability from installed skills in system context plus `npx skills find "SwiftUI"`, `npx skills find "Next.js"`, and `npx skills find "design tokens"`.
