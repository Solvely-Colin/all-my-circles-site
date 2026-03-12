# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns the milestone-close assembly work for the already-shipped M002 capabilities, not a greenfield feature. Based on the roadmap and prior slice outputs, the primary owned Active requirement is **R024 — Bento-guided premium UI refresh for M002 surfaces**. The slice also directly **supports R019** by proving the live continuity surfaces in their refreshed state and **supports R020** by closing the milestone with truthful, executed verification across the touched capture, recall, sync, and web companion surfaces. Research therefore needs to focus on whether the existing Bento system is sufficiently reusable, where the remaining visual inconsistency still lives, and which proof surfaces are trustworthy enough for assembled milestone evidence.

The codebase is already partway through the Bento refresh. On iOS, `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and `BentoConfidenceBadge` exist and are already used by the major M002-touched mobile surfaces: `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, `PeopleHomeView`, `CirclesHomeView`, and `SyncStatusView`. On web, the App Router companion already has a Bento shell and shared primitives in `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx`, with people, person-detail, and circles pages using them. That means S04 should favor **consistency, polish, token hardening, and proof assembly** over inventing a second visual system.

The main delivery risk is not absence of Bento work; it is **incomplete milestone-level coherence and shaky proof language**. S01 and S03 both explicitly warn that some targeted `xcodebuild -only-testing` commands can report success with `Executed 0 tests`, and S01 still carries one real red regression in `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`. S04 therefore cannot honestly claim R020 closure by repeating selector-fragile command shapes without checking executed-test truth. The most trustworthy current integration proof remains `scripts/verify-s01-live-continuity.sh`, and any assembled S04 closeout should pair that with explicitly executed mobile UI suites and clear caveat language if the relaunch regression still exists.

## Recommendation

Take a **design-system consolidation + assembled proof** approach:

1. **Treat the current Bento primitives as the single source of truth** on both iOS and web.
   - Reuse `BentoTheme` / `BentoCard` / `BentoSection` on mobile and `bento-shell` / `bento-primitives` on web.
   - Avoid screen-specific ad hoc colors, spacing, or badge styles.
   - If a missing pattern is discovered, add it once as a reusable primitive instead of patching each screen individually.

2. **Focus S04 implementation on the actual M002 touched flows**:
   - mobile capture launcher and draft review
   - mobile people/recall and person detail
   - mobile sync status
   - web people overview, web person detail, and web circles

3. **Use milestone proof that is truthful about execution quality**.
   - Keep `bash scripts/verify-s01-live-continuity.sh` as the authoritative continuity proof.
   - Run broad or class-name mobile UI suites only in forms that actually execute tests.
   - Call out any remaining red UI path explicitly rather than letting `Executed 0 tests` produce a false-green milestone claim.

4. **Tie design acceptance to existing user-trust surfaces**.
   - S03 established separate import-trust and match-trust cards in `DraftReviewView` and explicit merge/source continuity in `PersonDetailView`.
   - S04 should preserve those truth surfaces while making them feel calmer, more premium, and more coherent—not by removing detail or hiding diagnostics.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile visual language for M002 screens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `BentoCard.swift` | Already aligned with `DESIGN_DIRECTION.md` palette, spacing, confidence, and status-tone rules. |
| Shared web visual shell for companion routes | `web-companion/components/bento-shell.tsx` and `web-companion/components/bento-primitives.tsx` | Already used by people, detail, and circles routes; extending these keeps the refresh coherent. |
| Trust presentation in review flow | `DraftReviewView.swift` import-trust and match-trust sections | S03 already separated these concerns with stable identifiers and persisted truth surfaces. |
| Live continuity milestone proof | `scripts/verify-s01-live-continuity.sh` | Most trustworthy real integration proof across mobile, backend, and web; phase-separated diagnostics are already established. |

## Existing Code and Patterns

- `DESIGN_DIRECTION.md` — authoritative Bento direction: warm editorial paper light theme, graphite dark theme, deep evergreen accent, warm support tone, restrained pills, one hero per screen, and semantic emphasis over flashy gradients.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — codifies the recommended light/dark palette almost verbatim from `DESIGN_DIRECTION.md`; also defines spacing, radii, field-confidence, and status-tone semantics.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared mobile surface primitives already support hero-vs-standard emphasis, bordered soft cards, section shells, field surfaces, and confidence badges. S04 should extend here instead of inventing per-screen wrappers.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero + launcher section and import/source entry tiles. Good base for premium polish, hierarchy tuning, and consistency checks against review/detail screens.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — highest-value M002 mobile truth surface. Already separates identity, encounter, import trust, match trust, diagnostics, and finalize. S04 should preserve this semantic segmentation while refining density, CTA hierarchy, and calmness.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merge continuity, encounter timeline, memberships, and source evidence as Bento sections. This is the saved-memory counterpart to the review flow and should visually mirror its trust emphasis.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already applies Bento styling to continuity diagnostics. Important because R019 proof should look production-ready, not debug-only.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` and `CirclesHomeView.swift` — recall and organization surfaces already adopted Bento primitives; S04 should inspect them for consistency with capture/sync/detail rather than redesign them independently.
- `web-companion/components/bento-shell.tsx` — shared App Router frame/topbar/hero shell. This is the right place for companion-wide tone, spacing, halo/background treatment, and route coherence.
- `web-companion/components/bento-primitives.tsx` — reusable section headers, status cards, metric cards, pills, panels, list cards, and timelines. Any web refresh should deepen these primitives first.
- `web-companion/app/(app)/people/page.tsx` — people overview already expresses sync state, recency, search results, and companion navigation in Bento terms; key S04 task is ensuring this still reflects the real continuity/read-model seam cleanly.
- `web-companion/app/(app)/people/[id]/page.tsx` — detail page already mirrors merged identity, encounter continuity, and source continuity; good anchor for milestone proof screenshots or browser assertions.
- `web-companion/app/(app)/circles/page.tsx` — circles route already shares shell/tokens and explicitly documents seam preservation. Useful proof that Bento refresh is route-wide rather than one-off.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — strongest executed mobile UI proof for the new M002 import/review/match flow.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — real recall UI proof with seeded scenario and stable identifiers.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — real sync surface proof across local-only, healthy, and attention-needed states.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — still contains the known relaunch regression and therefore must be handled carefully in milestone proof.

## Constraints

- **S04 owns R024 directly and only supports R019/R020.** It should not quietly expand into new backend or matching scope; use S01–S03 delivered seams as-is.
- **The product must remain local-first.** Any visual refresh of sync/account surfaces cannot imply backend dependence for basic capture.
- **Trust surfaces must remain visible.** `DESIGN_DIRECTION.md` and prior decisions both reject cosmetic polish that hides diagnostics or confidence state.
- **One hero per screen, not many competing highlights.** This is explicit in `DESIGN_DIRECTION.md` and already reflected in the current Bento structure.
- **Use restrained color and pills.** The design direction specifically warns against too many colored pills, toy-like cards, and neon/gradient-heavy styling.
- **Mobile proof commands remain selector-fragile.** S01 and S03 both record that targeted `-only-testing` can return `Executed 0 tests`; S04 must distinguish compile/selector success from actual test execution.
- **One real red regression still exists unless repaired in S04:** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch`.
- **Web companion is on Next.js App Router server-component-style pages.** Shared composition should remain page/server-component friendly; shared primitives should not force unnecessary client boundaries.

## Common Pitfalls

- **Mistaking “already Bento-styled” for “milestone-complete.”** The touched surfaces already use Bento primitives, but S04 still needs coherence review, premium-feel polish, and assembled proof. Audit consistency rather than assuming the requirement is already closed.
- **Adding screen-local styling instead of hardening primitives.** If one screen needs a new badge/panel/metric variation, add it to shared Bento primitives first.
- **Using false-green UI commands in milestone proof.** Any `xcodebuild` run that reports `Executed 0 tests` should not be presented as verification evidence.
- **Over-polishing by hiding diagnostics.** Import diagnostics, match ambiguity, sync failure phase/code, and source continuity are part of the product trust contract and must remain legible.
- **Making web feel visually disconnected from mobile.** The companion already shares Bento shell language; route-specific flourishes should not diverge from mobile token intent.
- **Letting pills and accent colors multiply.** The design direction explicitly warns that too many colored pills weaken the premium Bento feel.

## Open Risks

- The biggest milestone-close risk is **truthful R020 proof**, not raw UI styling. If S04 cannot either repair or truthfully replace the remaining red relaunch proof gap, the milestone may still need caveated closeout language.
- Existing Bento coverage may hide **subtle inconsistency** in spacing, badge semantics, hero copy density, or trust-card hierarchy across mobile and web. The risk is death-by-inconsistency rather than absence of components.
- The web companion currently appears to have strong shared primitives, but without browser verification it is easy to miss layout imbalance, overflow, or hierarchy issues in real rendering.
- Any attempt to “premiumize” by tightening layouts too much could reduce scan/review readability, especially in the dense `DraftReviewView` trust sections.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed / available in system prompt |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | discovered; not installed (`npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`) |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | discovered; not installed (`npx skills add wshobson/agents@nextjs-app-router-patterns`) |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | discovered; not installed (`npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices`) |
| Playwright / browser verification | `playwright-dev` | installed / available in system prompt |
| Playwright | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | discovered; not installed (`npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices`) |
| Frontend UI design | `frontend-design` | installed / available in system prompt |

## Sources

- M002 roadmap and context established that S04 owns the Bento refresh and assembled milestone proof while supporting live continuity and proof hardening. (source: preloaded milestone roadmap/context)
- `DESIGN_DIRECTION.md` defined the authoritative palette, tone, restraint rules, and “one premium hero per screen” principle. (source: local file)
- `BentoTheme.swift` confirmed the mobile palette/tokens already encode the design direction directly. (source: local file)
- `CaptureHomeView.swift`, `DraftReviewView.swift`, `PersonDetailView.swift`, and `SyncStatusView.swift` showed that the primary mobile M002 surfaces already use shared Bento primitives and stable accessibility identifiers. (source: local files)
- `bento-shell.tsx`, `bento-primitives.tsx`, and the web companion route files showed that the web companion already follows a shared Bento shell on Next.js App Router pages. (source: local files)
- `CaptureReviewFlowUITests.swift`, `ContextualRecallUITests.swift`, `AccountSyncStatusUITests.swift`, and `AdditionalIngestionSourcesUITests.swift` identified the real mobile proof surfaces and the known remaining relaunch regression. (source: local files and preloaded slice summaries)
- Next.js App Router docs reinforced the current composition pattern: keep route pages as server components and compose shared components without forcing unnecessary client boundaries. (source: Context7 `/vercel/next.js`, query: “App Router shared components server components and composition patterns for route pages”)
