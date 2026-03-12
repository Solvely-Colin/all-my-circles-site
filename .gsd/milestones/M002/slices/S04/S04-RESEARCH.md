# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. Based on the current codebase, the slice should not invent a new design system or restyle screens independently. The repo already contains a real cross-surface Bento foundation on both iOS and web: `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface` on SwiftUI, plus mirrored CSS tokens and `bento-primitives` / `bento-shell` on the companion. The highest-value path is to finish S04 as an **assembly and consistency pass** over the touched capture, review, people, detail, circles, and sync surfaces while preserving the existing accessibility identifiers and diagnostics that earlier slices established as proof surfaces.

The strongest implementation boundary is already visible in code and decisions: style the screens through shared tokens/primitives first, then keep all persisted truth and test seams intact. That means S04 should treat `CaptureFlowViewModel`, `RelationshipMemoryStore`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and the web `lib/data/people*` adapters as authoritative data/diagnostic boundaries, while the Bento work remains a projection layer. For proof, the slice should rely primarily on the hosted continuity script plus the actually executing import/match/detail/web suites, and it must remain explicit that the unresolved mobile relaunch/selector caveat is still a live risk unless direct execution proves otherwise.

## Recommendation

Take a **shared-foundation-first Bento assembly approach**:

1. **Preserve existing truth surfaces**: do not rename or remove accessibility identifiers, diagnostics labels, error codes, or the persisted draft/detail/sync semantics already proven in S01-S03.
2. **Unify the touched iOS surfaces through existing Bento primitives**: capture launcher/import entry, draft review, people home, person detail, circles home/detail, and sync status should all use the same hero-card, section, field-surface, pill, spacing, and tone semantics.
3. **Keep the web companion on the same tone system**: the current CSS and web Bento primitives already mirror the iOS palette and shell direction. Extend that system only through the existing token names and component-level patterns.
4. **Close with truthful milestone proof, not visual-only proof**: run the hosted continuity script and the executing suites that cover import, match, detail, and web continuity; explicitly record whether R020 remains open because of the relaunch/0-executed selector caveat.

This approach best satisfies **R024** while materially supporting **R019/R021** and avoiding a fake “premium refresh” that accidentally launders diagnostics, breaks tests, or forks the mobile/web visual languages.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Cross-surface Bento tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` and `web-companion/app/globals.css` | They already implement the design-direction palette and should remain the single source of visual truth for S04. |
| Shared surface primitives | `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge`, `web-companion/components/bento-primitives.tsx`, `web-companion/components/bento-shell.tsx` | They let S04 refresh touched screens coherently without one-off restyles or token drift. |
| Persisted match/review truth | `RelationshipMemoryStore`, `ContactDraft.matchCandidates`, `CaptureFlowViewModel`, `DraftReviewView` | S03 already established that matching and finalize decisions are store-owned; S04 should only style/project this contract. |
| Saved detail continuity | `PeopleOrganizationViewModel.PersonDetailSnapshot` and `PersonDetailView` | This is the durable inspection surface for merge/source continuity; do not replace it with UI-only summaries. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | It is the highest-signal real integration proof in M002 and reports mobile/web/smoke phases separately. |
| Web continuity data seam | `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts` | These keep live vs seed continuity explicit and already expose structured failure surfaces required by milestone proof. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento token source. The palette exactly matches `DESIGN_DIRECTION.md`: warm paper light theme, graphite dark theme, evergreen primary, support blue, warm accent, restrained status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable iOS primitives for hero cards, sections, confidence badges, and field surfaces. S04 should extend usage of these instead of introducing ad hoc card styles.
- `DESIGN_DIRECTION.md` — explicit design contract: premium, calm, product-led, restrained, deep accent + warm support, no neon-green-main-brand, no loud gradients, one hero area per screen.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hero and launcher groupings, so S04 should refine consistency rather than redesign the flow model.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — the core S04 mobile proof surface for R021 support. Import trust, match trust, diagnostics, and finalize are already separated into Bento sections with stable identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — recovery, recall, recent/results states, and person navigation already live in a Bento shell. Important for S04 because it contains the unresolved `recoveredDraftRow` relaunch anchor that S01 flagged as fragile.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already renders merged-history, source continuity, membership toggles, and timeline detail with Bento sections and stable identifiers. This is the clearest mobile “assembled milestone proof” screen.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already expresses sync health, failure details, and retry with Bento semantics; S04 should ensure its tone aligns visually with people/detail/review surfaces, not invent sync-only styling.
- `web-companion/app/globals.css` — mirrored Bento token layer for web with the same palette and shell philosophy. This is already strong enough to support S04 without adding a second visual language.
- `web-companion/components/bento-primitives.tsx` — reusable web primitives (`BentoStatusCard`, `BentoMetricCard`, `BentoListCard`, `BentoPill`, `BentoPanel`, `BentoTimeline`) for page assembly.
- `web-companion/components/bento-shell.tsx` — top-level companion shell with nav, hero, and overall frame; best place to keep all touched companion routes visually coherent.
- `web-companion/server.mjs` — current local proof/runtime shell uses inline HTML/CSS that mirrors the token system manually. It is already Bento-aligned, but it creates a drift risk because styling is duplicated outside the React/CSS primitive layer.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — stable logical read-model harness for continuity tests; useful because it proves the companion via data seams rather than browser-only inference.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — authoritative web assembled proof for authenticated synced recent people, circles, detail, search, and failure diagnostics.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative hosted web continuity proof for success and structured-failure cases.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — authoritative executed mobile UI proof for new imports and ambiguous match review. These identifiers must remain stable during S04.

## Constraints

- **R024 is owned by S04, but it must remain attached to real touched product surfaces.** The roadmap and D032 explicitly reject screenshot-only or cosmetic-only Bento work.
- **S04 supports R019 and R021, but does not own the runtime truth.** Styling must not bypass `RelationshipMemoryStore`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, or the web `people/live-people` adapters.
- **The app must remain local-first.** No S04 design work should accidentally imply or require online-only flows, especially in capture/recovery states.
- **The mobile/web continuity boundary is intentionally narrow.** S01 proved hosted continuity mainly for contact/source-capture seams; S04 should not claim broader hosted coverage than that proof surface supports.
- **Accessibility/test identifiers are part of the proof contract.** `draftMatchSectionTitle`, `draftFinalizeButton`, `recoveredDraftRow`, `personDetail*`, `sync*`, and import-entry identifiers must survive visual changes.
- **Targeted `xcodebuild -only-testing` remains unreliable in this generated project.** S04 research and proof must distinguish between green commands and actually executed tests.
- **There is already an unresolved relaunch regression.** `CaptureReviewFlowUITests.testFixtureScanReviewRecoversDraftStateAfterRelaunch` remains the known blocker from S01 and still matters to R020 at milestone close.
- **Web shell drift is a real implementation constraint.** The Next-style primitives/CSS exist, but `web-companion/server.mjs` also hardcodes a second Bento-like style layer inline.

## Common Pitfalls

- **One-off restyling per screen** — Avoid custom local colors, radii, or layouts when the shared Bento primitives already cover the need. This creates cross-surface drift and weakens the “assembled” claim.
- **Breaking identifiers while polishing UI** — S04 touches the same screens used by executed UI tests; any identifier churn can silently reduce proof quality.
- **Using hero tinting everywhere** — `DESIGN_DIRECTION.md` is explicit that only one hero area per screen should earn stronger color. Over-highlighting everything will push the app back toward noisy/generic aesthetics.
- **Flattening trust surfaces into a prettier but less honest UI** — Import trust, match trust, diagnostics, and finalize readiness were intentionally separated in S03. Keep them distinct.
- **Treating web companion proof as browser-only** — In this repo, the most truthful web proof surfaces are node tests over the data/render seams, not only local visual browsing.
- **Assuming a green targeted xcodebuild means executed proof** — S01 and S03 both documented false-green `Executed 0 tests` behavior.
- **Letting `server.mjs` diverge from shared web primitives** — The inline shell currently mirrors the Bento language manually; further drift would make the web refresh harder to maintain and verify.

## Open Risks

- The unresolved relaunch recovery anchor on mobile may still block truthful retirement of R020 even if S04 visuals are strong.
- Web Bento styles are currently split between shared CSS/components and inline `server.mjs` styles; this can cause token drift or inconsistent screenshots/proof artifacts.
- Final milestone proof can be overstated if S04 reports “assembled green” without explicitly carving out the remaining selector/relaunch caveat.
- The capture/review surfaces are already dense; additional visual polish could reduce scannability if hierarchy becomes too ornamental.
- Dark-mode parity is easy to regress because both iOS and web rely on restrained contrast rather than loud fills; subtle token changes can produce illegible secondary text or weak borders.

## Active Requirements This Slice Owns or Supports

### Owned
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the primary owner.
  - Research implication: focus on shared tokens/primitives, premium calm hierarchy, and coherent refresh across all milestone-touched mobile and web screens.

### Supports
- **R019 — Production-ready backend continuity**
  - S04 must present the live continuity surfaces coherently without weakening the hosted proof seam.
  - Research implication: do not disturb `scripts/verify-s01-live-continuity.sh`, web live adapters, or sync/detail truth surfaces.

- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 supports milestone-close proof but does not automatically retire the known mobile relaunch/selector caveat.
  - Research implication: final proof language must stay honest about what actually executed.

- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve and present that quality through the refreshed review/detail UI.
  - Research implication: import trust, match trust, diagnostics, and merge/source continuity need to remain legible and distinct.

## Skill Discovery

Directly relevant technologies in this slice:
- SwiftUI
- web companion UI/runtime (React/Next-style component patterns + CSS tokens + Node-rendered tests)
- design-system/component primitives

Installed/available skills already relevant:
- **Installed**: `swiftui` — directly relevant to the iOS Bento refresh and any SwiftUI component/tone refactors.
- **Installed**: `frontend-design` — directly relevant to executing the Bento premium visual pass without generic aesthetics.
- **Installed**: `building-components` — directly relevant to reusable tokens/primitives, accessibility, and composable UI surfaces.
- **Installed**: `vercel-react-best-practices` — useful if S04 deepens the web companion’s React/Next-style component structure.

Promising external skills found (do not install automatically):

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js / App Router patterns | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |

Notes:
- No missing skill appears more relevant than the already installed `swiftui`, `frontend-design`, and `building-components` set for this slice.
- The Node.js testing skill search returned low-install-count generic results and does not appear core enough to justify recommendation for S04.

## Library / Framework Notes

No additional external library documentation appears necessary for this research slice because the relevant work is primarily codebase-local: SwiftUI + repo Bento primitives + local Node/React/CSS companion seams. If S04 implementation later shifts deeper into framework-specific App Router concerns, a focused Context7 fetch for Next.js App Router composition patterns would be the right follow-up.

## Sources

- M002 roadmap, context, requirements, and decisions were preloaded in the unit context and define S04’s ownership/support boundaries.
- `DESIGN_DIRECTION.md` — authoritative visual direction for palette, restraint, hierarchy, and anti-patterns.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — authoritative iOS token mapping for the Bento palette.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — authoritative iOS shared primitive layer.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — authoritative mobile review truth surface for import trust, match trust, diagnostics, and finalize.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — authoritative mobile recovery/recall/recent-results assembly surface.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory detail/merge/source continuity surface.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — authoritative sync status/failure/retry UI surface.
- `web-companion/app/globals.css` — authoritative shared web Bento tokens and shell styling.
- `web-companion/components/bento-primitives.tsx` — authoritative reusable web primitive layer.
- `web-companion/components/bento-shell.tsx` — authoritative shared web shell.
- `web-companion/server.mjs` — current local companion runtime shell; useful but also the clearest drift risk because it duplicates styling.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — authoritative logical test harness for web continuity rendering.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — authoritative assembled companion proof for synced people/circles/person detail/search/failure diagnostics.
- `web-companion/src/__tests__/people-live-continuity.test.js` — authoritative hosted continuity proof for live success/failure web behavior.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — authoritative executed mobile UI proof for S02/S03 review flows that S04 must preserve.
