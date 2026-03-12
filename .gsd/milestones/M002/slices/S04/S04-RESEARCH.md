# M002 / S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024 (Bento-guided premium UI refresh for M002 surfaces)** and supports **R019 (production-ready backend continuity)**, **R020 (stable full-surface verification for capture/recall/sync)**, and **R021 (higher-quality capture review, enrichment, and draft confidence handling)**. The codebase is already partially positioned for this slice: the iOS app now has a shared `BentoTheme`, `BentoCard`, `BentoSection`, `BentoConfidenceBadge`, and `BentoFieldSurface` primitive set, and the primary M002 mobile surfaces already render through that system. The web companion also already has a parallel Bento shell and primitives plus a warm CSS token layer. So S04 is not a greenfield styling slice; it is a **coherence, proof, and parity** slice.

The main research conclusion is that S04 should avoid broad visual churn and instead tighten a focused cross-surface assembly: complete the Bento refresh on the already-touched mobile and web flows, verify the refreshed hierarchy still preserves the established trust/diagnostic seams, and close the milestone with truthful proof that explicitly separates **real executed proof** from the still-fragile `xcodebuild -only-testing` selector surface. The biggest delivery risk is not “lack of design system”; it is **mistaking existing warm card styling for completed premium system work** while leaving uneven hierarchy, duplicated token vocabularies, and unresolved proof ambiguity in place.

## Recommendation

Take an **assembly-first** approach:

1. Treat S04 as a consolidation slice across the already-touched M002 surfaces rather than adding new capability.
2. Use the existing mobile Bento primitives and web Bento shell/primitives as the primary implementation path; extend them only where a repeated gap appears in more than one surface.
3. Keep all work attached to already-proven truth surfaces:
   - mobile: `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, `SyncStatusView`, and the People recovery/recall shell around them
   - web: people overview, people detail, circles, and the sync/read-model framing built on `getRecentPeople`, `getPersonDetail`, `getCircles`, and `getSyncPanel`
4. Close the slice with verification that distinguishes:
   - real hosted continuity proof (`scripts/verify-s01-live-continuity.sh`)
   - real web route/render proof
   - truthful mobile UI proof on commands that actually execute tests
   - explicit written caveat or replacement proof if the targeted selector quirk remains

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Mobile premium surface styling | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` + `BentoCard.swift` | Already defines the current M002 token language, card hierarchy, confidence badges, and field surfaces used across touched iOS views. |
| Web premium shell and component framing | `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css` | Already provides a warm Bento frame, pills, panels, list cards, hero shell, and shared CSS variables across people/circles/detail routes. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Still the most trustworthy integrated proof surface in the milestone because it executes real mobile/web continuity checks. |
| Match/review truth surface | `ContactDraft.matchCandidates`, `matchDecision`, `matchReviewState`, `matchAttentionState` projected through `CaptureFlowViewModel` and `DraftReviewView` | Prevents S04 from introducing styling-only state or flattening the trust boundaries established in S03. |
| Saved person continuity truth surface | `PeopleOrganizationViewModel.PersonDetailSnapshot` and `PersonDetailView` / web `getPersonDetail` | Keeps merge/source/history rendering attached to persisted truth instead of duplicating logic in new presentation code. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical iOS Bento token set right now: palette, spacing, radius, field-confidence tones, and status tones. This is the mobile styling contract S04 should extend rather than bypass.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — shared iOS primitives for emphasized hero cards, sections, confidence badges, and field surfaces. Reuse this to avoid one-off rounded-rectangle styling.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already uses Bento hierarchy for launcher/hero/resume-draft state. Good pattern for premium-but-functional overview cards; likely needs refinement, not replacement.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — most important mobile trust surface in S04. It already separates identity, encounter context, import trust, match trust, diagnostics, and finalize state. Any refresh must preserve that separation and the stable accessibility identifiers.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — authoritative saved-memory premium/detail surface. Already renders merge continuity and source continuity with Bento sections; strongest candidate for visual polishing and parity tuning with web detail.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already refreshed into Bento structure with hero, details, failure summary, and retry card. Important for R019/R020 support because the attention state is visible and testable.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — although not explicitly preloaded in context, grep output shows it is also using Bento sections and includes the recovery row and recall shell. This is likely central to S04 because it intersects the remaining S01 relaunch caveat.
- `web-companion/components/bento-shell.tsx` — top-level web app frame with warm halo background, branded topbar, primary nav, and hero shell. This is the web layout contract to keep consistent.
- `web-companion/components/bento-primitives.tsx` — shared web section header, status card, metric card, list card, pill, panel, and timeline primitives. Extend only if multiple routes need the same new presentation pattern.
- `web-companion/app/globals.css` — current web token layer. It mirrors the same warm neutral / evergreen / support / warm palette as iOS but is maintained separately as CSS variables.
- `web-companion/app/(app)/people/page.tsx` — Bento overview route built directly on existing read-model seams. Good evidence that S04 web work should stay route-level and seam-preserving.
- `web-companion/app/(app)/people/[id]/page.tsx` — web detail route for merged profile, timeline, and source continuity. Best web parity target for `PersonDetailView.swift`.
- `web-companion/app/(app)/circles/page.tsx` — web circles page already aligned to the Bento shell; useful for milestone-level coherence proof even though circles are not the primary S04 trust surface.
- `web-companion/lib/data/people.ts` — data seam for recent people, person detail, circles, search, and sync panel. S04 should not move view logic around this seam.
- `web-companion/lib/data/live-people.ts` — structured live continuity adapter and error model. Important for ensuring visual refresh still respects real continuity and failure states.

## Constraints

- S04 owns **R024**, but it must support rather than weaken **R019**, **R020**, and **R021**. Any “premium refresh” that hides sync errors, merge diagnostics, or import trust cues would violate milestone intent.
- The product must remain **local-first**. Mobile refresh work cannot assume backend availability or relocate primary attention-state cues into web-only surfaces.
- The strongest already-proven hosted boundary is still the **contact/source-capture continuity seam** from S01; S04 proof should not imply broader live entity coverage than has actually been verified.
- The S03 review architecture depends on **separate trust surfaces** for import/extraction vs match/merge. Styling must preserve that distinction visually and semantically.
- Stable identifiers on mobile review/detail/sync surfaces are already part of the truthful verification contract. Any refactor that breaks those identifiers increases R020 risk.
- Web routes are intentionally routed through `protectAppRoute` plus `getRecentPeople` / `getPersonDetail` / `getCircles` / `getSyncPanel`; S04 should not bypass these seams for presentation convenience.
- Mobile and web token systems are similar but not truly shared: iOS uses Swift `BentoTheme`, web uses CSS variables in `globals.css`. S04 should expect parity coordination work rather than assuming one source of truth already exists.
- The milestone still carries a known proof caveat: some targeted `xcodebuild -only-testing` invocations can report success with `Executed 0 tests`. S04 must not present those as strong proof without corroboration.

## Common Pitfalls

- **Equating “already warm cards” with completed Bento refresh** — The repo already has Bento primitives, but consistency, density, hierarchy, and parity are still uneven. Audit repeated patterns before declaring the visual system done.
- **Flattening trust cues into one premium hero** — `DraftReviewView` intentionally separates import trust and match trust. Do not merge them into one summary card just because it looks cleaner.
- **Breaking accessibility/test hooks while polishing layout** — Mobile views rely on stable accessibility identifiers such as `draftMatchSectionTitle`, `draftFinalizeButton`, `syncFailureCodeLabel`, and detail identifiers. Preserve them during restructuring.
- **Using targeted `-only-testing` success as proof without checking execution count** — S01 and S03 both document the false-green selector quirk. S04 proof should explicitly note which commands executed real tests.
- **Over-extending the web refresh past the existing read-model seam** — The web companion is intentionally still a companion/workspace seam, not a new data domain. Keep visual work on route composition and shared primitives.
- **Letting iOS/web Bento vocabularies drift further apart** — If S04 adds new tone names, spacing semantics, or pill behaviors on one side only, parity will worsen.
- **Restyling around data rather than from truth surfaces** — The detail and review views already project the persisted/store-owned truth. Avoid recreating duplicate derived summaries in the UI layer that can diverge from the underlying model.

## Open Risks

- The remaining S01 mobile relaunch regression (`testFixtureScanReviewRecoversDraftStateAfterRelaunch`) may still block “assembled milestone proof” if S04 depends on broad green mobile UI proof rather than a truthful replacement proof strategy.
- The iOS/web Bento systems are visually aligned but technically separate; parity drift could produce a milestone that feels inconsistent across surfaces even if each surface looks individually polished.
- `PeopleHomeView` appears to be central to recovery + recall + recent-people flows, but it was not part of the preloaded context and likely needs careful inspection during execution because it intersects both design refresh and the unresolved proof caveat.
- The web companion currently mixes seed-backed default routes with optional live continuity runtime. S04 proof must be precise about which screens are visually verified under seed mode vs which continuity behaviors are verified under live mode.
- Any attempt to “solve” proof instability through UI restructuring could accidentally worsen R020 if it changes navigation/recovery anchors without revalidating the actual test harness behavior.

## Active Requirement Targeting

### Owned by S04
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - Core implementation focus should be the touched mobile capture/review/people/sync surfaces and the touched web people/detail/circles surfaces.
  - Success depends on coherent hierarchy, reusable Bento primitives/tokens, and premium calmness without reducing inspectability.

### Supported by S04
- **R019 — Production-ready backend continuity**
  - S04 should preserve and visibly honor the live continuity/read-model path, especially in sync and web companion surfaces.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 milestone proof must truthfully close or explicitly replace the remaining caveat around targeted/full-surface UI execution.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - S04 should enhance legibility and premium feel of the S03 review/detail truth surfaces without collapsing the trust model.

## Implementation Constraints and Slice Implications

### Mobile
- `CaptureHomeView`, `DraftReviewView`, `PersonDetailView`, and `SyncStatusView` already use shared Bento primitives; likely missing pieces are spacing consistency, emphasis rules, and stronger reusable status/meta patterns rather than major architectural work.
- `PeopleHomeView` likely needs special attention because it mixes recovery, recall, recent people, and navigation into detail. It is probably the place where S04 can most visibly assemble the milestone while also intersecting the unresolved relaunch proof story.
- `ValidationStatusCard` and `ConfidenceFieldRow` are already reusable subcomponents inside the capture flow. S04 should prefer extending these instead of duplicating new review-only variants.

### Web
- The web companion is already laid out through `BentoShell` plus `Bento*` primitives. The most likely S04 work is parity improvement and route-level composition polish rather than introducing a new component framework.
- `globals.css` is the de facto web Bento token source. If S04 adds states or surfaces, prefer expanding the existing CSS variable vocabulary and existing utility classes over ad hoc inline styling.
- The people overview/detail/circles pages all retain explicit prose about preserving existing seams. That is a good product-truth pattern, but some of the explanatory copy may be too implementation-centric for a final premium user-facing experience and could be a refinement target.

## Verification Guidance

Use a milestone-close proof plan that distinguishes **styling completion** from **system truth**:

1. **Hosted continuity regression:**
   - `bash scripts/verify-s01-live-continuity.sh`
   - Treat this as the highest-signal cross-surface continuity regression.

2. **Mobile targeted proof on executed surfaces:**
   - Prefer commands/class selections known to execute real tests, not just plan-era class-path selectors.
   - Explicitly capture whether the command reported actual executed tests.
   - Focus on capture/review, recall/recovery, and sync surfaces that correspond to the refreshed UI.

3. **Web route/render proof:**
   - Keep using existing node test surfaces around `renderPeoplePage`, `renderPersonDetailPage`, circles route rendering, and continuity contracts.
   - If browser verification is added locally, treat it as supplemental visual evidence, not a replacement for data-seam proof.

4. **Human/UAT premium-feel judgment:**
   - Verify the refreshed screens feel coherent as one system: same hierarchy language, tone semantics, spacing density, and attention-state handling across mobile and web.

5. **Truthful caveat handling:**
   - If the selector/discovery quirk remains, the slice summary should say so plainly and explain the replacement proof surface used for milestone closeout.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` (installed) | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Frontend/web UI design | `frontend-design` (installed) | installed |
| Next.js App Router | `vercel-react-best-practices` (installed, React/Next best practices) | installed |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js App Router | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Playwright / browser verification | `playwright-dev` (installed, more tooling/dev oriented) | installed |
| Playwright / browser verification | `currents-dev/playwright-best-practices-skill@playwright-best-practices` | available — install with `npx skills add currents-dev/playwright-best-practices-skill@playwright-best-practices` |

## Sources

- Existing research template and output structure guidance (source: `~/.gsd/agent/extensions/gsd/templates/research.md`)
- Installed frontend design skill guidance on bold, intentional premium UI direction (source: `/Users/solvely/.gsd/agent/skills/frontend-design/SKILL.md`)
- Installed skill inventory showing project-relevant local skills (`frontend-design`, `swiftui`, `vercel-react-best-practices`, `playwright-dev`) (source: system `<available_skills>`)
- Additional external skill discovery for SwiftUI, Next.js, and Playwright via `npx skills find` (source: local CLI search output)
- iOS Bento token and primitive implementation details (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Mobile touched-surface implementation patterns and constraints (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `AllMyCircles/Features/Capture/Views/DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, plus repo search results for `PeopleHomeView.swift`)
- Web Bento primitives, shell, routes, and token system (source: `web-companion/components/bento-primitives.tsx`, `web-companion/components/bento-shell.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/globals.css`)
- Hosted continuity data seam and structured live error constraints (source: `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`)
- Milestone and dependency-slice constraints, proof caveats, and forward intelligence (source: preloaded M002 roadmap/context/decisions/requirements and S01/S02/S03 summaries in user-provided context)
