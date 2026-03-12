# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for **R024** and supports milestone proof for **R019**, **R020**, and **R021**. The codebase already contains a meaningful Bento foundation on both iOS and web: shared Bento tokens/components exist in `AllMyCircles/Features/Shared/Bento/` and `web-companion/components/`, and the main M002-touched surfaces already render through those primitives. That means S04 should not invent a second design system or do screenshot-only polish. The highest-value work is to tighten the existing Bento system into a coherent premium layer across the exact proof surfaces: capture launcher/review, people/recall/detail, sync status, and the web people/circles/detail routes.

The main research conclusion is that S04 is less about new architecture and more about **cohesion, proof selection, and honest verification**. The current mobile and web UI already reflect the palette and hierarchy direction from `DESIGN_DIRECTION.md`, but the experience is still somewhat “componentized” rather than fully assembled. Meanwhile, the milestone still carries S01/S03 proof caveats: the hosted continuity script is the most trustworthy executed proof surface, while some targeted `xcodebuild -only-testing` invocations can still false-green with `Executed 0 tests`. S04 must therefore close with proof that leans on the already-trustworthy continuity script, plus explicit UI-test commands that actually execute, and likely artifact-level evidence for Bento token/component wiring.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owning slice.
  - Research target: identify the touched mobile/web surfaces, reusable token/component seams, and risks that would reduce the refresh to cosmetic churn.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - Supported by S04 integrated milestone proof.
  - Research target: ensure the final proof uses the real hosted continuity seam already established in S01 instead of silently falling back to seed-only paths.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - Supported by S04 milestone-close verification.
  - Research target: avoid known false-green selector shapes and design a truthful proof strategy around actually executed test surfaces.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 supports its assembled presentation.
  - Research target: preserve the import-trust vs match-trust separation and saved-detail truth surfaces while styling them more coherently.

## Recommendation

Use S04 to **consolidate the existing Bento primitives into a stronger, milestone-wide product shell**, not to restyle each screen independently. On iOS, refine the existing `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` primitives so the capture, people, person-detail, circles, and sync screens feel like one system. On web, continue using `bento-shell.tsx`, `bento-primitives.tsx`, and `app/globals.css` as the single source of styling truth across people/circles/detail routes. If additional premium expression is added, it should come from hierarchy, spacing, hero treatment, restrained motion, and shell consistency rather than more colors or route-specific ornament.

For proof, treat `scripts/verify-s01-live-continuity.sh` as the milestone’s highest-trust integration check, then add/choose UI verification commands that are known to execute real tests on the touched surfaces. S04 should explicitly avoid relying on the fragile class-path `-only-testing:AllMyCirclesUITests/Capture/...` selector form documented in S01/S03. If necessary, S04 closeout should state which commands produced real executed tests and which selector shapes remain non-authoritative.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS Bento tokens/colors/spacing | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already encodes the exact palette from `DESIGN_DIRECTION.md`; extending it is safer than ad hoc per-view colors. |
| iOS premium card/section surface | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Existing views already depend on it; changing shared surfaces preserves consistency and reduces churn. |
| Web Bento shell and primitives | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx` | The app routes already use these abstractions; S04 should deepen them rather than duplicate route-specific markup patterns. |
| Web Bento tokenization | `web-companion/app/globals.css` | Contains the warm-paper / muted-emerald token layer and shell/card/list classes aligned to the design doc. |
| Hosted continuity verification | `scripts/verify-s01-live-continuity.sh` | S01 established this as the most trustworthy multi-phase proof surface across mobile + web + smoke. |
| Review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust from match trust; S04 should preserve this instead of collapsing sections for visual simplicity. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — The authoritative visual brief: warm editorial light theme, graphite dark theme, restrained evergreen accent, one hero area per screen, material quality over flashy color.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — Encodes the shared iOS palette, spacing, radii, status tones, and confidence badge semantics. Reuse this instead of embedding `Color(...)` literals in screens.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — Shared iOS structural primitives. `BentoCard` provides hero-vs-standard card treatment; `BentoSection` and `BentoFieldSurface` define the current screen rhythm.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — Already a solid Bento-aligned launcher with a single hero area plus grouped entrypoints. Good baseline for the “one premium hero per screen” rule.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — The highest-information mobile surface. It already preserves trust-surface separation, which is key to R021 + R024. Styling changes should improve scannability, not flatten sections together.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Good assembled proof surface because it combines recovery, recall, recent people, and saved-detail navigation in one screen.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — The main truth surface for merged history, source continuity, and circle membership. S04 should use this as a premium detail page, not merely a data dump.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Important R019/R020 support surface because it expresses live continuity state and failure visibility. Its clarity matters more than decorative styling.
- `web-companion/components/bento-shell.tsx` — Shared app frame / hero shell for web routes. This is the right abstraction for premium coherence across people/circles/detail pages.
- `web-companion/components/bento-primitives.tsx` — Reusable web cards, pills, panels, list cards, section headers, timeline. S04 should extend this layer before editing route pages heavily.
- `web-companion/app/globals.css` — Tokenized web visual system with light/dark palette, shell halos, card styles, nav, lists, and one existing transition. This is the primary place to improve cohesion.
- `web-companion/app/(app)/people/page.tsx` — Strong example of a Bento dashboard composed from shared pieces while preserving existing data seams (`getRecentPeople`, `getSyncPanel`, `searchPeople`).
- `web-companion/app/(app)/people/[id]/page.tsx` — Good detail-route baseline; preserves read-model truth through `getPersonDetail` while presenting timeline/source continuity.
- `web-companion/app/(app)/circles/page.tsx` — Third web surface already using the Bento shell; useful for proving multi-route consistency.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — High-value executed UI proof surface for S02/S03 capture/review behaviors that S04 styling must not break.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — High-value recall/detail proof surface for S04 because it traverses People → recall → detail.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — High-value sync surface proving local-only / healthy / attention-needed states.
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — Useful stable-anchor proof for circles + person history.

## Constraints

- **Do not bypass the existing seams.** S04 must preserve the S01/S02/S03 runtime and read-model boundaries rather than creating special-case presentation data paths.
- **Local-first remains mandatory.** Styling cannot assume hosted availability or hide local-only / retry-needed states.
- **The design direction is intentionally restrained.** `DESIGN_DIRECTION.md` explicitly rejects neon, AI gradients, excessive multicolor pills, and toy-like cards.
- **One hero per screen is the intended composition rule.** Many current screens already follow this; avoid turning every subsection into a competing hero treatment.
- **Trust surfaces must remain distinct.** S03 explicitly separated import trust from match trust in `DraftReviewView`; S04 should not merge them for visual simplicity.
- **Accessibility identifiers are part of the proof contract.** Existing UI tests depend on stable identifiers like `draftFinalizeButton`, `draftMatchSectionTitle`, `syncStatusBadge`, `recoveredDraftRow`, and `personDetailEncounterHistorySection`. Any redesign must preserve or truthfully remap them.
- **Targeted `xcodebuild` selector behavior is still fragile.** S01 and S03 both documented false-green `Executed 0 tests` outcomes for some `-only-testing` shapes. S04 verification must avoid treating those as authoritative.
- **Web routes are App Router pages using global CSS.** The correct web styling pattern is shared layout + global tokenized CSS + route composition, not per-route CSS islands.

## Common Pitfalls

- **Cosmetic churn without shared-component improvement** — If S04 edits each screen separately without strengthening `BentoTheme` / Bento primitives, the result will drift and become harder to extend in M003.
- **Breaking proof while polishing** — Many touched views are already under UI test. Preserve identifiers and interaction structure while changing visual hierarchy.
- **Over-styling the sync surface** — `SyncStatusView` exists to keep failure visibility legible; too much decorative treatment could obscure the actual state hierarchy.
- **Collapsing trust surfaces into one summary card** — S03 intentionally separated imported-source trust from match trust. Keep that separation visible.
- **Adding motion without reduced-motion handling** — Web currently has minimal transition usage and no visible `prefers-reduced-motion` rule; iOS research also surfaced `accessibilityReduceMotion` as the correct environment signal. Any S04 motion should be optional and restrained.
- **Assuming web proof is browser E2E** — S01 already established that the truthful web proof in this repo is node-test based, even when invoked via `npm run test:e2e`.
- **Relying on class-path `-only-testing` selectors for milestone closeout** — These can pass with 0 executed tests. Use commands known to execute, and say so explicitly.

## Open Risks

- The remaining S01 relaunch regression (`CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`) may still contaminate any claim of full mobile proof unless S04 either fixes it or explicitly replaces it with a stronger truthful boundary.
- The current Bento implementation is real but somewhat shallow in shared behavior: tokens and shells exist, yet the premium feel may still vary route-to-route unless primitives are tightened first.
- Web and iOS are visually aligned at the palette level, but not yet obviously aligned at the motion/interaction level; careless enhancements could create divergence.
- `DraftReviewView` is dense and easy to make visually noisier. A premium refresh that adds too much tint, too many pills, or too many emphasized cards would violate the design brief.
- Because R021 is already validated, S04 could accidentally regress review clarity while trying to make it feel more “designed.” Proof should include review readability, not just continuity and route rendering.

## Relevant Technology / Service Research

### SwiftUI
- Existing installed skill: **`swiftui`** (installed in system prompt)
- Promising external skills discovered:
  - `avdlee/swiftui-agent-skill@swiftui-expert-skill` — 8K installs
    - Install: `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
  - `twostraws/swiftui-agent-skill@swiftui-pro` — 2.8K installs
    - Install: `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- Relevant doc takeaways:
  - SwiftUI exposes `@Environment(\.accessibilityReduceMotion)` for motion-sensitive users.
  - SwiftUI transitions/animations can be adapted through `transaction` and motion-aware transition semantics.
- Implication for S04: any added motion or hero transitions on iOS should degrade cleanly for Reduce Motion users.

### Next.js App Router
- Existing installed skill: none specific to Next.js, but installed **`vercel-react-best-practices`** is directly relevant.
- Promising external skills discovered:
  - `wshobson/agents@nextjs-app-router-patterns` — 7.8K installs
    - Install: `npx skills add wshobson/agents@nextjs-app-router-patterns`
  - `sickn33/antigravity-awesome-skills@nextjs-best-practices` — 2.9K installs
    - Install: `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`
- Relevant doc takeaways:
  - App Router global CSS belongs in the root layout and should remain the shared styling source.
  - `metadata` / `viewport` APIs are the official route-level presentation seams if S04 needs theme-color polish.
- Implication for S04: keep the current root-layout + global token architecture, and avoid moving toward route-scoped style fragmentation.

### React
- Existing installed skill: **`vercel-react-best-practices`** is directly relevant.
- Relevant doc takeaways:
  - React preserves or resets state based on tree position and keys, which matters if S04 restructures conditional route sections or dynamic panels.
- Implication for S04: preserve component positions/keys carefully if changing layout composition around route panels, especially for future interactive enhancements.

### Supabase / hosted backend seam
- No direct installed skill surfaced in the system prompt.
- Promising external skill discovered:
  - `supabase/agent-skills@supabase-postgres-best-practices` — 32.2K installs
    - Install: `npx skills add supabase/agent-skills@supabase-postgres-best-practices`
- Relevance caveat:
  - This may be useful later for backend continuity hardening, but it is not central to S04’s primary design/proof scope unless milestone-close proof surfaces reveal hosted adapter issues.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | installed `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available |
| Motion / interaction review | installed `design-motion-principles` | installed |
| Frontend visual design | installed `frontend-design` | installed |
| Next.js / React performance | installed `vercel-react-best-practices` | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available |
| Hosted Postgres / Supabase | `supabase/agent-skills@supabase-postgres-best-practices` | available |

## Research Findings That Should Shape S04 Execution

### 1. The Bento foundation is already real on both platforms
The strongest S04 implementation path is to refine and unify the current Bento primitives rather than create new view-local patterns.

- iOS already has shared theme tokens and primitives:
  - `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
  - `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- Web already has shared shell + primitives + global tokens:
  - `web-companion/components/bento-shell.tsx`
  - `web-companion/components/bento-primitives.tsx`
  - `web-companion/app/globals.css`

This materially reduces implementation risk for R024, but only if S04 keeps extending these central abstractions.

### 2. The best S04 mobile proof surfaces are already obvious
If S04 needs milestone-close UI proof, the most representative and already instrumented flows are:
- `AdditionalIngestionSourcesUITests.swift` — capture home → import → review
- `ContextualRecallUITests.swift` — people → recall → detail
- `AccountSyncStatusUITests.swift` — sync health/attention states
- `CirclesAndHistoryUITests.swift` — circles → person history

These together cover the user-visible M002 assembly better than isolated component tests.

### 3. The main proof caveat is command truthfulness, not just selectors
S01 and S03 both emphasize that some targeted `-only-testing` invocations can succeed while executing 0 tests. S04 should treat “proof command design” as part of the work, not just a documentation footnote.

Likely milestone-close proof pattern:
- Use `bash scripts/verify-s01-live-continuity.sh`
- Use explicit UI-test commands known to execute real tests on the touched suites
- If needed, prefer broader class names / suite selections over brittle class-path selector shapes
- Record executed-test evidence honestly

### 4. Reduced-motion support is a current gap worth addressing if motion is added
Research found:
- SwiftUI official guidance: use `accessibilityReduceMotion`
- Web CSS has only one visible `transition` today and no `prefers-reduced-motion` rule found via ripgrep

S04 does not need elaborate animation, but if it adds shell polish, hover transitions, or hero motion, it should include reduced-motion handling. This is especially aligned with the “premium, calm, intentional” brief.

### 5. Person detail and draft review are the most important premium-feel surfaces
From a product perception standpoint, the two screens with the highest density and trust burden are:
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`

If S04 cannot polish everything equally, prioritize these over lower-information views. They are where users judge whether the product feels careful vs generic.

## Suggested S04 Verification Strategy

1. **Artifact / code verification for R024**
   - Confirm shared Bento token/component changes land in central iOS and web primitives, not only in leaf screens.
   - Confirm touched screens consume those primitives consistently.

2. **Mobile UI verification**
   - Run capture/review proof via `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
   - Run people/recall/detail proof via `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
   - Run circles/history proof via `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`
   - Run sync proof via `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
   - Avoid selector shapes already known to false-green.

3. **Hosted continuity verification for R019 support**
   - Run `bash scripts/verify-s01-live-continuity.sh`
   - Treat this as the primary integrated continuity proof unless/until a stronger truthful surface exists.

4. **Web verification**
   - Re-run the existing node-backed continuity tests for web routes if S04 changes shared web shell/primitives.
   - Verify route output still uses the existing `getRecentPeople` / `getSyncPanel` / `searchPeople` / `getPersonDetail` / `getCircles` seams.

5. **Human/UAT-style evidence**
   - Capture before/after screenshots for the key M002 touched surfaces if requested during implementation, because R024 includes premium-feel judgment, not just structural correctness.

## Sources

- Milestone roadmap and context plus S01/S02/S03 summaries (preloaded project context)
- `DESIGN_DIRECTION.md` — Bento visual brief and palette/system constraints
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCircles/App/AllMyCirclesApp.swift`
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/globals.css`
- `web-companion/app/layout.tsx`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/lib/data/people.ts`
- Context7 docs:
  - SwiftUI reduce motion / transactions (`/websites/developer_apple_swiftui`)
  - Next.js App Router global CSS / metadata / viewport (`/vercel/next.js`)
  - React state preservation under conditional rendering (`/websites/react_dev`)
- Skill references read:
  - `~/.gsd/agent/extensions/gsd/templates/research.md`
  - installed skill `frontend-design`
  - installed skill `design-motion-principles`
  - installed skill `vercel-react-best-practices`
