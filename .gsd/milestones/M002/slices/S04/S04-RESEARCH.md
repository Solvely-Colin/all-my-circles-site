# S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports milestone-close proof for **R019**, **R020**, and **R021**. Based on the shipped S01–S03 surfaces, this slice should not invent new runtime seams or alternate proof routes. The work is primarily a **design-system consolidation and premium-surface recomposition** slice across already-real mobile and web flows. The strongest execution path is to keep the current persisted truth boundaries intact, style those truth surfaces through the existing Bento primitives, and use the already-proven continuity/test seams as milestone-close proof rather than replacing them with screenshot-only or selector-fragile checks.

The codebase is already partway through the intended direction. Mobile now has a real `BentoTheme`, `BentoCard`, `BentoSection`, `BentoFieldSurface`, and refreshed screens for capture, review, people, circles, person detail, and sync. Web likewise already has a shared Bento shell, shared primitives, tokenized global CSS, and refreshed people/circle/detail routes on the existing `people.ts` / `live-people.ts` seam. The remaining S04 risk is therefore less “how do we design Bento?” and more **how do we prove the assembled M002 product is coherent, premium, and still truthful across mobile + web without regressing identifiers, diagnostics, or the known selector caveats**.

## Active requirements this slice owns or supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 is the owning slice.
  - Research focus: whether touched mobile + web surfaces now share a coherent token hierarchy, one hero/status moment per screen, restrained accent use, and preserved truth surfaces instead of cosmetic card spam.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 support role is milestone assembly proof, not new backend wiring.
  - Research focus: final proof should continue using the real hosted continuity seam from S01 instead of drifting back to seed-only visual checks.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 support role is truthful closeout evidence around the touched surfaces.
  - Research focus: avoid relying on known-fragile `xcodebuild -only-testing` selector shapes that can report `Executed 0 tests`; prefer real executed UI suites plus `scripts/verify-s01-live-continuity.sh` and explicit caveat language if needed.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve it visually.
  - Research focus: imported-source trust and match-trust must remain visibly separate, and saved merge/source continuity must stay inspectable on detail surfaces.

## Recommendation

Treat S04 as an **assembled experience + proof slice**, not as a new feature slice. Concretely:

1. **Keep the shared Bento primitives as the only styling entrypoint** on both mobile and web.
   - Mobile: `BentoTheme.swift`, `BentoCard.swift`, `BentoSection`, `BentoConfidenceBadge`, `BentoFieldSurface`.
   - Web: `components/bento-shell.tsx`, `components/bento-primitives.tsx`, `app/globals.css`.
2. **Preserve all existing truth surfaces and identifiers** while only improving hierarchy, spacing, emphasis, and calmness.
   - Especially preserve identifiers already used by UI proof: `draftSourceProvenanceValue`, `draftMatchSectionTitle`, `draftMatchGuidanceText`, `recoveredDraftRow`, `peopleRecallQueryField`, `peopleRecallResultsHeader`, `personDetailCircleMembershipsValue`, `syncStatusBadge`, `syncFailureCodeLabel`, etc.
3. **Use one deliberate hero/status moment per screen** and demote all secondary content to calmer sections/cards.
   - This matches `DESIGN_DIRECTION.md` and avoids a “Bento but everything is equally loud” failure mode.
4. **Close milestone proof with executed seams that are already trustworthy**.
   - Mobile functional proof: `AdditionalIngestionSourcesUITests`, `ContextualRecallUITests`, `CirclesAndHistoryUITests`, `AccountSyncStatusUITests`, plus supporting unit/view-model persistence tests.
   - Hosted integration proof: `bash scripts/verify-s01-live-continuity.sh`.
   - Web contract proof: `npm test -- --runInBand ...` and `npm run test:e2e -- live-continuity` on existing node-based continuity tests.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile design tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already matches `DESIGN_DIRECTION.md` palette and keeps light/dark behavior centralized. |
| Shared mobile cards/sections/field surfaces | `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Prevents ad hoc screen-local styling drift and preserves consistent hierarchy. |
| Shared web shell and route framing | `web-companion/components/bento-shell.tsx` | Keeps the companion visually consistent and avoids page-local layout hacks. |
| Shared web component presentation | `web-companion/components/bento-primitives.tsx` + `web-companion/app/globals.css` | Centralizes token use, tone mapping, and card/list/status composition. |
| Hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Most trustworthy assembled integration signal from S01–S03; phase-separated and diagnosable. |
| Review and merge truth | `ContactDraft.matchCandidates`, `matchDecision`, `matchAttentionState`, and `PeopleOrganizationViewModel.PersonDetailSnapshot` | These are already the authoritative persisted/projection surfaces from S03; styling should project them, not reinterpret them. |

## Existing Code and Patterns

- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — canonical mobile tokens. Colors mirror `DESIGN_DIRECTION.md` almost exactly, including warm paper light theme, graphite dark theme, evergreen primary accent, warm support colors, and restrained status tones.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — reusable mobile primitives for cards, sections, confidence badges, and field surfaces. This is the right boundary for further S04 visual refinement.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — already follows the S04 T03 plan: one hero card, recovery prominence, calmer launcher cards, and preserved entry identifiers (`quickAddEntryLink`, `emailSignatureEntryLink`, etc.).
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — already uses separate sections for identity, encounter context, source trust, match trust, diagnostics, and finalize. This directly supports R021 and must not be collapsed into a generic review form.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — already implements a hero section, recovery panel, recall section, recent/results grouping, and stable identifiers (`recoveredDraftRow`, `peopleRecallQueryField`, `peopleRecallResultsHeader`, etc.).
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — already projects saved truth through identity, membership, encounter history, merge continuity, and source capture sections. It is the correct surface for S03-derived merge/source inspection.
- `AllMyCircles/Features/People/Views/CirclesHomeView.swift` — already uses Bento hierarchy for circle overview while preserving `circleRow_*` anchors and summary state.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — already promotes sync attention state through a hero badge, detail rows, failure summary section, and retry CTA without hiding failure metadata.
- `web-companion/components/bento-shell.tsx` — root App Router shell with shared topbar, halos, and hero framing. This is the right shell boundary for web consistency.
- `web-companion/components/bento-primitives.tsx` — shared section headers, status cards, metric cards, list cards, pills, panels, and timelines. These should remain the only route-level presentation building blocks.
- `web-companion/app/globals.css` — canonical web tokens. Mirrors the mobile palette and the design direction. Also already follows Next.js App Router guidance by centralizing global CSS.
- `web-companion/app/(app)/people/page.tsx` — good example of route composition that stays on the existing data seam (`getRecentPeople`, `getSyncPanel`, `searchPeople`) while composing a premium shell.
- `web-companion/app/(app)/people/[id]/page.tsx` — detail route already groups timeline data and keeps source continuity visible from the read model.
- `web-companion/app/(app)/circles/page.tsx` — circles overview already mirrors people shell and preserves continuity context.
- `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift` — authoritative mobile proof that import entrypoints, source trust, match trust, and finalize blockers remain visible and operable.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — authoritative mobile proof for recall search, filters, result navigation, and no-match diagnostics.
- `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift` — authoritative mobile proof for circle navigation and person detail history anchors.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — authoritative mobile proof for local-only / healthy / attention sync states.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — authoritative web contract proof that the people/circle/person-detail continuity model still renders expected authenticated state and failure diagnostics.

## Constraints

- **Do not create new truth seams for styling work.** S04 must stay on the established boundaries from S01–S03: `CaptureFlowViewModel`, `PeopleOrganizationViewModel`, `SyncStatusViewModel`, and web `lib/data/people.ts` / `live-people.ts`.
- **Do not flatten trust surfaces.** S03 explicitly separated import trust and match trust in `DraftReviewView`; S04 must preserve that separation visually and semantically.
- **Do not hide failure visibility.** R010 is already validated and must remain intact; sync badges, failure code/phase, diagnostics summaries, and ambiguous-review blockers must stay explicit.
- **Do not depend on known-fragile Xcode selector syntax as sole proof.** S01 and S03 both recorded that some `-only-testing` invocations can report `Executed 0 tests`. Milestone-close proof should cite executed suites and the hosted continuity script.
- **Keep the app local-first.** Any final “assembled proof” language should avoid implying the UI refresh requires backend availability to be useful.
- **Global CSS should stay root-owned in App Router.** Next.js docs confirm global CSS belongs in the root layout; avoid additional route-local global imports.
- **Accessibility identifiers are part of the contract.** Apple’s SwiftUI `accessibilityIdentifier(_:)` is the supported testing hook; existing identifiers should be preserved through any further visual refinement.

## Common Pitfalls

- **Turning Bento into uniform card spam** — The design direction calls for one stronger hero/status surface per screen and restrained accents elsewhere. Keep the hierarchy obvious.
- **Rewriting logic while restyling** — S04 is not the place to move matching, continuity, or read-model logic. Recompose visuals around existing view-model/state contracts only.
- **Accidentally removing test anchors** — Several UI tests assert on exact identifiers and sometimes exact labels. Any rename can silently break milestone proof.
- **Using too many colored pills** — `DESIGN_DIRECTION.md` explicitly warns against this. Pills should be sparse, semantic, and subordinate to content hierarchy.
- **Adding page-specific web styling hacks** — The web companion already has `bento-shell.tsx`, `bento-primitives.tsx`, and `globals.css`. New page-local styling would weaken consistency.
- **Assuming green selector-targeted xcodebuild means tests executed** — S01/S03 show that assumption is unsafe here. Prefer citing suites with observed execution and the continuity script.
- **Hiding merged/source continuity inside prose** — `PersonDetailView` and web person detail should keep merge outcomes, source captures, and encounter/source labels as explicit inspectable UI, not narrative-only copy.

## Open Risks

- **Milestone-close proof may over-claim R020** if it treats selector-fragile mobile commands as fully retired without acknowledging where real executed proof actually came from.
- **Visual coherence could still drift between mobile and web** because the tokens match, but component rhythm and emphasis density might still differ by surface.
- **The unresolved capture relaunch regression from S01 may remain a caveat** unless S04 explicitly chooses stronger replacement proof language rather than pretending the issue disappeared.
- **The current SwiftUI screens use `ScrollView` + eager `VStack` heavily.** This is acceptable for the current scale, but if lists grow, Apple guidance suggests `LazyVStack`/constant view-count discipline for better performance. This is a watch item, not necessarily a blocker for S04.

## Skill Discovery

Directly relevant core technologies for this slice are **SwiftUI** and **Next.js App Router**.

### Installed / available from system skill list
- **SwiftUI** — installed skill: `swiftui` at `/Users/solvely/.gsd/agent/skills/swiftui/SKILL.md`
- **Frontend/UI composition** — installed skill: `frontend-design`
- **Component system/design tokens** — installed skill: `building-components`
- **Next.js/React performance review** — installed skill: `vercel-react-best-practices`

### Additional promising skills found (not installed)

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available via `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available via `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js | `wshobson/agents@nextjs-app-router-patterns` | available via `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available via `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |

## Library / framework notes

### SwiftUI
Relevant Apple docs confirmed:
- `accessibilityIdentifier(_:)` is the correct SwiftUI test hook and should remain part of the surface contract.
- For scrollable collections, `LazyVStack` and stable/constant per-element view structure are recommended when scale matters.

Implication for S04:
- Preserve identifiers exactly where tests depend on them.
- If a screen’s list grows or becomes more dynamic during refinement, prefer `LazyVStack` only if changing layout does not disturb test hooks or semantics.

### Next.js App Router
Relevant Next.js docs confirmed:
- Global CSS should be imported in the root `app/layout.tsx`.
- Shared shell composition belongs in the App Router root layout boundary.
- Async server component page composition is appropriate for route-level data assembly.

Implication for S04:
- Keep `globals.css` imported once in the root layout.
- Keep route pages server-rendered and composed from shared presentational primitives.
- Continue fetching from the route-level seam instead of introducing client-side refetch or ad hoc data flows.

## Proof strategy recommendations for S04

1. **Mobile UI proof**
   - Prefer executed suites already aligned to touched surfaces:
     - `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`
     - `AllMyCirclesUITests/People/ContextualRecallUITests.swift`
     - `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`
     - `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
   - Supporting model/persistence proof:
     - `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift`
     - `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift`
     - `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift`

2. **Hosted continuity proof**
   - Re-run `bash scripts/verify-s01-live-continuity.sh` and explicitly mention that this is still the highest-trust assembled integration proof.

3. **Web proof**
   - Re-run:
     - `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.integration.tsx`
     - `cd web-companion && npm run test:e2e -- live-continuity`
     - `cd web-companion && npm run lint`
   - These remain truthful because this repo maps the “e2e” contract to its actual node-based executable surface.

4. **Closeout wording**
   - Be explicit if R020 is satisfied by a **stronger truthful proof mix** rather than by fully repairing every legacy selector pathway.
   - Do not claim the class-path selector issue is fixed unless directly proven.

## Sources

- Bento palette, restraint rules, and premium hierarchy direction (source: `DESIGN_DIRECTION.md`)
- Mobile shared token and component system (source: `AllMyCircles/Features/Shared/Bento/BentoTheme.swift`, `AllMyCircles/Features/Shared/Bento/BentoCard.swift`)
- Refreshed mobile surfaces and preserved identifiers (source: `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift`, `DraftReviewView.swift`, `AllMyCircles/Features/People/Views/PeopleHomeView.swift`, `PersonDetailView.swift`, `CirclesHomeView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Web shared shell, primitives, and tokens (source: `web-companion/components/bento-shell.tsx`, `web-companion/components/bento-primitives.tsx`, `web-companion/app/globals.css`)
- Web refreshed route composition on existing seams (source: `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`)
- Mobile UI proof anchors (source: `AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/People/CirclesAndHistoryUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`)
- Web continuity contract proof (source: `web-companion/src/__tests__/people-sync-continuity.contract.tsx`)
- S04 task intent and must-haves (source: `.gsd/milestones/M002/slices/S04/tasks/T03-PLAN.md`, `.gsd/milestones/M002/slices/S04/tasks/T04-PLAN.md`)
- Next.js App Router documentation on root layout and global CSS (source: Context7 `/vercel/next.js` docs for App Router CSS/layout guidance)
- Apple SwiftUI documentation on `accessibilityIdentifier(_:)`, `LazyVStack`, and performant scrollable stacks (source: Context7 `/websites/developer_apple_swiftui` docs)
