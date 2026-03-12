# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019**, **R020**, and **R021**. The important discovery is that the Bento foundation is already present and meaningful on both platforms: iOS has shared tokens and card/section primitives in `AllMyCircles/Features/Shared/Bento/`, and the web companion already uses a shared shell plus primitives from `web-companion/components/` with tokenized CSS in `web-companion/app/globals.css`. Because of that, S04 should not create a second visual system or do route-by-route cosmetic churn. The best implementation path is to deepen the existing Bento primitives and apply them consistently across the actual M002 proof surfaces.

The second key discovery is that S04 is as much about **truthful proof selection** as it is about design. S01 and S03 already documented that some targeted `xcodebuild -only-testing` selector shapes can false-green with `Executed 0 tests`. The most trustworthy integrated proof remains `bash scripts/verify-s01-live-continuity.sh`, while the most representative UI surfaces are the touched capture/review, people/detail, circles, and sync screens. S04 should therefore assemble proof around already-executing commands and preserve stable identifiers/semantic seams during the refresh.

## Active Requirements This Slice Owns or Supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Primary owning slice: S04
  - Research target: identify the shared design seams, touched surfaces, and risks that would reduce the refresh to cosmetic churn.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 supports final integrated proof.
  - Research target: ensure milestone-close proof keeps using the real hosted continuity seam from S01 instead of silently drifting to seed-only surfaces.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports milestone-close verification.
  - Research target: avoid known false-green selector forms and anchor proof to commands that actually execute.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 supports the assembled premium presentation.
  - Research target: preserve import-trust vs match-trust separation and saved-detail truth surfaces while refreshing hierarchy and feel.

## Recommendation

Implement S04 by **strengthening shared Bento primitives first, then refreshing touched screens through those primitives**. On iOS, continue to use `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` as the only source of visual truth for the refreshed capture, review, people, circles, detail, and sync screens. On the web, keep `app/layout.tsx` + `app/globals.css` + `bento-shell.tsx` + `bento-primitives.tsx` as the shared shell and avoid page-local styling islands.

For proof, treat `scripts/verify-s01-live-continuity.sh` as the highest-trust integrated milestone check, and use explicit UI verification commands known to execute real tests on the touched flows. Do not rely on the fragile class-path `-only-testing:AllMyCirclesUITests/Capture/...` selector shape documented in S01/S03. If S04 closes with any remaining caveat, it should say exactly which proof surfaces executed and which still remain non-authoritative.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| iOS Bento tokens/colors/spacing | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already mirrors `DESIGN_DIRECTION.md`; extending it is safer than scattering local `Color(...)` choices. |
| iOS premium card/section surfaces | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Existing screens already consume these primitives, so refining them preserves consistency and reduces churn. |
| Web Bento shell | `web-companion/components/bento-shell.tsx` | Already provides the shared hero/frame structure for people, person detail, and circles routes. |
| Web Bento card/list/pill primitives | `web-companion/components/bento-primitives.tsx` | Lets S04 deepen shared hierarchy without duplicating route-specific markup patterns. |
| Web token layer | `web-companion/app/globals.css` | Already contains the warm-paper / graphite / evergreen CSS token contract and shell classes. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | S01 established this as the most trustworthy mobile + backend + web continuity proof. |
| Review trust separation | `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` | S03 already separated import trust from match trust; S04 should preserve, not collapse, that distinction. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — Authoritative visual brief. It explicitly calls for restrained premium hierarchy, one hero area per screen, and avoidance of loud AI-tool aesthetics.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — Shared iOS palette, spacing, radii, confidence tone, and semantic status tone contract. It exactly matches the design direction palette.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — Shared iOS composition primitives. `BentoCard` handles hero-vs-standard card treatment; `BentoSection` and `BentoFieldSurface` define the current screen rhythm.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — Already follows the “one hero + grouped entrypoints” rule. Good baseline for the premium launcher.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — Highest-density mobile surface. Already preserves separate sections for identity, encounter, import trust, match trust, diagnostics, and finalize. This is the most important screen to refresh without losing clarity.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Good assembled proof surface because it combines unfinished-draft recovery, recall, recent people, and detail navigation.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — Main saved-truth surface for merge continuity, source continuity, circle membership, and encounter timeline. S04 should treat this as a premium detail dashboard, not a plain field dump.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — Already composed in Bento style and useful for cross-screen consistency proof.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Important support surface for R019/R020 because it exposes sync health, attention-needed state, failure details, and retry behavior.
- `web-companion/components/bento-shell.tsx` — Shared app frame + hero shell for web routes.
- `web-companion/components/bento-primitives.tsx` — Shared web status cards, metric cards, panels, pills, list cards, and timeline primitives.
- `web-companion/app/globals.css` — Tokenized web visual system. Includes light/dark tokens, shell halos, cards, nav, metrics, list, and timeline styling.
- `web-companion/app/(app)/people/page.tsx` — Strong example of route composition that preserves `getRecentPeople`, `getSyncPanel`, and `searchPeople` seams while presenting a Bento dashboard.
- `web-companion/app/(app)/people/[id]/page.tsx` — Strong detail route preserving `getPersonDetail` seam while rendering merged identity, timeline, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — Third route already using the Bento shell; useful for proving cross-route consistency.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — Best existing UI proof surface for imported-source review flows that S04 styling must not break.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — High-value proof surface for people → recall → detail flow.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — High-value proof surface for sync state hierarchy and failure visibility.

## Constraints

- **Do not bypass existing seams.** S04 must preserve S01/S02/S03 runtime and read-model boundaries rather than introducing special-case presentation data paths.
- **Local-first remains mandatory.** The refresh cannot assume hosted availability or obscure local-only / retry-needed states.
- **The design direction is intentionally restrained.** `DESIGN_DIRECTION.md` explicitly rejects neon, gradient-heavy AI-tool styling, too many colored pills, and toy-like rounded cards.
- **One hero per screen remains the intended composition rule.** Current screens already mostly follow this; avoid turning every subsection into a competing hero.
- **Trust surfaces must remain distinct.** S03 explicitly separated import trust from match trust in `DraftReviewView`; S04 should not merge them for visual simplicity.
- **Accessibility identifiers are part of the proof contract.** Existing UI tests rely on stable identifiers. Redesign work must preserve those hooks or remap them truthfully and deliberately.
- **Targeted `xcodebuild` selector behavior is still fragile.** S01 and S03 documented false-green `Executed 0 tests` outcomes for some selector shapes. S04 verification must not treat those as authoritative.
- **Web routes are App Router pages using root-layout global CSS.** The right styling pattern is shared layout + shared global tokens + route composition, not per-route CSS islands.

## Common Pitfalls

- **Cosmetic churn without shared-component improvement** — If S04 edits each screen independently without strengthening shared Bento primitives, the result will drift and become harder to extend later.
- **Breaking proof while polishing** — Many touched screens are already under UI test. Keep identifiers and interaction structure stable while changing hierarchy and appearance.
- **Over-styling the sync surface** — `SyncStatusView` exists to keep state and failures legible; decorative treatment must not obscure operational truth.
- **Collapsing trust surfaces into one summary card** — S03 intentionally separated imported-source trust from match trust. Keep both visible.
- **Adding motion without reduced-motion handling** — If S04 adds shell polish, hover motion, or transitions, it should respect reduced-motion settings.
- **Assuming web proof is browser E2E** — S01 already established that truthful web proof in this repo is node-test based, even when invoked through `npm run test:e2e`.
- **Relying on fragile class-path `-only-testing` selectors** — These can pass with zero executed tests and should not anchor milestone-close proof.

## Open Risks

- The remaining S01 relaunch regression may still prevent any truthful claim of fully retired mobile proof unless S04 either fixes it or explicitly keeps the caveat open.
- The current Bento implementation is real but still somewhat shallow in shared behavior; tokens exist, but route-to-route and screen-to-screen premium feel may still vary unless primitives tighten first.
- `DraftReviewView` is dense and easy to make visually noisier. Overusing tints, pills, or emphasis would violate the design brief.
- Because R021 is already validated, S04 could accidentally regress review clarity while trying to make the product feel more premium.
- Web and iOS are aligned at the palette level but still need consistent hierarchy and restrained interaction treatment to feel like one assembled system.

## Relevant Technology / Service Research

### SwiftUI
- Installed skill already available: **`swiftui`**
- Promising external skills discovered:
  - `avdlee/swiftui-agent-skill@swiftui-expert-skill` — 8K installs  
    Install: `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
  - `twostraws/swiftui-agent-skill@swiftui-pro` — 2.8K installs  
    Install: `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- Context7 notes:
  - SwiftUI exposes accessibility motion controls such as `accessibilityReduceMotion` and related accessibility-aware scroll/action APIs.
- Implication for S04:
  - Any added motion or hero polish on iOS should remain calm and degrade cleanly for Reduce Motion users.

### Next.js App Router
- No installed Next.js-specific skill, but installed **`vercel-react-best-practices`** is directly relevant.
- Promising external skills discovered:
  - `wshobson/agents@nextjs-app-router-patterns` — 7.8K installs  
    Install: `npx skills add wshobson/agents@nextjs-app-router-patterns`
  - `sickn33/antigravity-awesome-skills@nextjs-best-practices` — 2.9K installs  
    Install: `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`
- Context7 notes:
  - Global CSS belongs in the root App Router layout and should remain the shared styling source across routes.
- Implication for S04:
  - Keep the current `app/layout.tsx` + `globals.css` architecture instead of moving toward route-scoped styling fragmentation.

### Playwright / browser verification
- Installed project skill: **`playwright-dev`** exists, though S04’s main browser verification here is through pi browser assertions rather than framework changes.
- Promising external skills discovered:
  - `currents-dev/playwright-best-practices-skill@playwright-best-practices` — 7.8K installs  
    Install: `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`
- Context7 notes:
  - Playwright-style assertions emphasize explicit checks, screenshot validation, accessibility assertions, and clean diagnostics.
- Implication for S04:
  - Final browser verification should stay explicit: headings visible, continuity cards visible, no console errors, no failed requests.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | installed `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available |
| Frontend visual design | installed `frontend-design` | installed |
| Motion / interaction review | installed `design-motion-principles` | installed |
| React / Next performance | installed `vercel-react-best-practices` | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available |
| Playwright verification | installed `playwright-dev` | installed |
| Playwright verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available |

## Research Findings That Should Shape S04 Execution

### 1. The Bento foundation is already real on both platforms
The strongest S04 path is to refine and unify the current Bento primitives rather than invent new view-local patterns.

- iOS already has:
  - `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
  - `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- Web already has:
  - `web-companion/components/bento-shell.tsx`
  - `web-companion/components/bento-primitives.tsx`
  - `web-companion/app/globals.css`

That materially lowers risk for R024, but only if S04 keeps changes centralized.

### 2. The best mobile proof surfaces are already apparent
If S04 needs truthful milestone-close mobile proof, the most representative already-instrumented flows are:
- `AdditionalIngestionSourcesUITests.swift` — capture home → import → review
- `ContextualRecallUITests.swift` — people → recall → detail
- `AccountSyncStatusUITests.swift` — sync healthy/attention-needed states

These are better milestone-close surfaces than isolated component tests because they traverse the actual user-visible M002 assembly.

### 3. Command truthfulness is the main verification risk
S01 and S03 both show that some `-only-testing` invocations can succeed with `Executed 0 tests`. S04 should therefore treat proof-command design as part of the work.

Likely milestone-close pattern:
- run `bash scripts/verify-s01-live-continuity.sh`
- run explicit UI suites known to execute real tests on touched surfaces
- prefer broader suite/class selections over brittle class-path selector shapes when necessary
- record executed-test evidence honestly

### 4. Reduced-motion support matters if motion is added
Research surfaced:
- SwiftUI accessibility motion controls via Apple docs
- Next.js/global CSS architecture that keeps reduced-motion handling easy to add centrally
- Playwright-style verification patterns that favor explicit assertions over inferred success

S04 does not need elaborate animation, but if it adds polish, it should stay calm and respect reduced-motion preferences.

### 5. Draft review and person detail are the highest-value premium surfaces
From a user-perception perspective, the two most important surfaces are:
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`

If time is unevenly distributed, prioritize these screens over lower-density views. They are where users most strongly judge whether the product feels careful vs generic.

## Suggested S04 Verification Strategy

1. **Artifact / code verification for R024**
   - Confirm Bento token/component work lands in shared iOS and web primitives, not only in leaf screens.
   - Confirm touched screens consume those primitives consistently.

2. **Mobile UI verification**
   - Run capture/review proof via `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
   - Run people/recall/detail proof via `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
   - Run sync proof via `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
   - Avoid selector shapes already known to false-green.

3. **Hosted continuity verification for R019 support**
   - Run `bash scripts/verify-s01-live-continuity.sh`
   - Treat it as the primary integrated continuity proof unless a stronger truthful surface exists.

4. **Web verification**
   - Re-run the existing node-backed continuity tests if S04 changes shared web shell/primitives.
   - Verify routes still read only through existing seams: `getRecentPeople`, `getSyncPanel`, `searchPeople`, `getPersonDetail`, and `getCircles`.

5. **Human / UAT evidence**
   - If implementation asks for it, capture screenshots or browser assertions for `/people`, `/people/person-jordan`, and `/circles`, because R024 includes premium-feel judgment, not just structure.

## Sources

- Preloaded milestone roadmap, context, decisions, requirements, and S01/S02/S03 summaries
- `~/.gsd/agent/extensions/gsd/templates/research.md`
- Installed skill doc: `frontend-design`
- `DESIGN_DIRECTION.md`
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift`
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift`
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift`
- `AllMyCircles/Features/People/Views/PersonDetailView.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `web-companion/app/globals.css`
- `web-companion/components/bento-shell.tsx`
- `web-companion/components/bento-primitives.tsx`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- Context7 docs:
  - `/vercel/next.js` for App Router global CSS architecture
  - `/websites/developer_apple_swiftui` for accessibility-aware motion/scroll guidance
  - `/microsoft/playwright` for explicit assertion and diagnostics-oriented verification patterns
