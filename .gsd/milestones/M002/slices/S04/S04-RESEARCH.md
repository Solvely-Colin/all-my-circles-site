# M002/S04 — Research

**Date:** 2026-03-11

## Summary

S04 owns **R024** directly and supports **R019**, **R020**, and **R021** at milestone-assembly time. The codebase is already partway through a Bento refresh on both iOS and web: mobile has a shared `BentoTheme`, `BentoCard`, `BentoSection`, and `BentoFieldSurface` system, while the web companion already has parallel `BentoShell` and `bento-primitives` components plus matching CSS tokens in `web-companion/app/globals.css`. That means S04 should **not** invent a new design system. The real work is to finish the refresh across the touched M002 surfaces, tighten cross-surface consistency, and produce truthful assembled proof that the refreshed product still rides the real S01/S02/S03 seams rather than becoming screenshot polish.

The most important execution constraint is that S04 is a milestone-proof slice, not a visual rewrite slice. The safest path is to treat the already-shipped mobile/web Bento tokens and persisted trust surfaces as the foundation, then finish styling the M002-critical surfaces that assemble the milestone story: mobile capture launcher, draft review, people home/recovery, person detail, sync status, and web people/detail/circles. Verification should explicitly pair design-surface assertions with real continuity proof and honest notes about the lingering `xcodebuild -only-testing` selector quirk from S01/S03. Do not let “premium refresh” drift into uncontrolled component churn or unverified motion work.

## Active requirements this slice owns or supports

### Primary owner
- **R024 — Bento-guided premium UI refresh for M002 surfaces**
  - S04 owns final delivery and proof.
  - The requirement is already structurally advanced by S02/S03, but not yet proven as a coherent, premium, cross-surface system.

### Supporting requirements
- **R019 — Production-ready backend continuity**
  - S04 must preserve and re-prove the live hosted path while refreshed surfaces are exercised.
  - Risk: a design-only pass could accidentally rely on seed-only states or bypass the supported S01 contact/source-capture continuity seam.
- **R020 — Stable full-surface verification for capture, recall, and sync**
  - S04 must assemble truthful proof and explicitly state what is actually executed.
  - Risk: false-green targeted `xcodebuild -only-testing` output remains known and must not be silently treated as hard proof.
- **R021 — Higher-quality capture review, enrichment, and draft confidence handling**
  - Already validated in S03, but S04 must preserve the trust surfaces visually and structurally.
  - Risk: cleanup/styling work could collapse or visually bury the separate import-trust vs match-trust sections that S03 deliberately introduced.

## Recommendation

Use the existing Bento primitives as the canonical implementation base and finish S04 as a **surface-assembly and proof** slice, not as a system reinvention.

Recommended implementation order:
1. **Lock the touched-surface inventory** around the milestone story: mobile `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, `SyncStatusView`; web `/people`, `/people/[id]`, `/circles`; and any directly supporting shared Bento components/tokens.
2. **Normalize cross-surface tokens and hierarchy** rather than adding bespoke styles per screen. The palette is already aligned to `DESIGN_DIRECTION.md`; remaining work is consistent elevation, hero-card hierarchy, metadata density, pills usage, typography rhythm, and spacing.
3. **Preserve inspectable truth surfaces** from S03 while refreshing visuals: import trust, match trust, diagnostics, merge continuity, source continuity, sync failure visibility, and recovery state must remain visually distinct and test-addressable.
4. **Close with assembled proof** that combines S01 continuity verification, real executed mobile/web UI verification where possible, and human-readable evidence that the Bento refresh is actually present on the touched routes/screens.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Shared mobile design tokens | `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` | Already encodes the approved light/dark palette, spacing, radii, and state tones from `DESIGN_DIRECTION.md`. |
| Shared mobile surfaces | `BentoCard`, `BentoSection`, `BentoFieldSurface`, `BentoConfidenceBadge` in `AllMyCircles/Features/Shared/Bento/BentoCard.swift` | Prevents ad hoc card styling and keeps premium hierarchy consistent across Capture, People, and Sync. |
| Shared web shell/layout | `web-companion/components/bento-shell.tsx` | Already provides the app frame, top bar, hero shell, and cross-page structure for the refreshed companion. |
| Shared web primitive cards/pills/panels | `web-companion/components/bento-primitives.tsx` | Keeps People, Detail, and Circles pages visually aligned without page-local CSS inventions. |
| Web token layer | `web-companion/app/globals.css` | Already mirrors the design direction with reusable CSS variables, card styling, halo/background treatment, and responsive layout rules. |
| Saved-memory truth surfaces | `PeopleOrganizationViewModel.PersonDetailSnapshot` + `PersonDetailView.swift` | S03 made these the authoritative inspection layer for merge/source continuity; S04 should style and verify them, not bypass them. |
| Real hosted continuity proof | `scripts/verify-s01-live-continuity.sh` | Still the most trustworthy assembled regression signal for R019 across mobile/backend/web. |

## Existing code and patterns

- `DESIGN_DIRECTION.md` — Source-of-truth visual guidance: calm editorial paper light mode, graphite dark mode, muted evergreen primary accent, restrained warm support tone, and strong warning against generic AI gradients or too many colored pills.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — Mobile token contract: palette, spacing, radius, confidence tones, and status tones. Reuse directly for any remaining touched iOS surfaces.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — Mobile primitive layer. The pattern is one emphasized hero card per screen plus quieter section cards and field surfaces.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — Already refreshed launcher surface with hero card and source-entry grid. Good example of token use; likely needs consistency tuning more than structural change.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — High-value S04 surface because it assembles R021 + R008 trust UX. It already separates **Import trust**, **Match trust**, **Diagnostics**, and **Finalize** using Bento sections. This separation must survive any visual polish.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — Important for R020/R024 because it includes the unresolved recovery entrypoint (`recoveredDraftRow`) plus recall and recent-people surfaces. If S04 tries to change recovery behavior, it should do so carefully because S01 identified this area as fragile.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — Already projects merged history, source continuity, and memberships into Bento sections. This is the clearest mobile proof surface for S03 → S04 continuity.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — Already refreshed and structurally aligned with failure visibility. S04 should ensure this remains part of milestone proof rather than treating sync as a hidden backend concern.
- `web-companion/app/globals.css` — Web token mirror of the mobile design direction. Notable strengths: restrained paper palette, display/body typography split, subtle halos, glassy cards, and responsive grid shells. Notable risk: the web CSS currently uses more visual effects (`backdrop-filter`, halos, gradients, box shadows) than the iOS layer, so S04 should judge whether this still feels “calm” rather than ornamental.
- `web-companion/app/(app)/people/page.tsx` — Main assembled companion proof route. Already ties recent people, search, and retry context into the Bento shell while staying on existing data seams.
- `web-companion/app/(app)/people/[id]/page.tsx` — Companion detail proof route for merged profile, encounter continuity, and source continuity.
- `web-companion/app/(app)/circles/page.tsx` — Companion circles route already aligned to the Bento shell; useful for proving touched-surface consistency.

## Constraints

- **S04 must stay attached to real product surfaces and reusable components, not screenshot-only polish.** This comes directly from milestone context and `DESIGN_DIRECTION.md`.
- **Local-first behavior must remain intact.** No Bento refresh work should make backend availability a precondition for capture or review.
- **Do not collapse trust surfaces.** S03 deliberately separated import/extraction trust from match/merge trust (`DraftReviewView.swift`); visually merging them would weaken R021/R008 clarity.
- **Do not bypass the proven S01 hosted seam.** The supported live boundary is still intentionally narrow: contact continuity plus hosted source-capture continuity. Avoid claiming more than the repo truly proves.
- **Be explicit about proof quality.** Targeted `xcodebuild -only-testing` remains known-fragile and can report success with `Executed 0 tests`; S04 verification must call this out when relevant.
- **Reuse shared tokens before adding new ones.** Mobile and web already have tokenized Bento foundations. Adding alternate palettes or page-local one-offs will increase drift.
- **Keep accessibility/test identifiers stable.** Many mobile proof surfaces depend on accessibility identifiers already added in S01–S03 (`recoveredDraftRow`, `draftReviewTitle`, `syncStatusBadge`, `personDetail...` identifiers). Styling changes should not remove them.

## Common pitfalls

- **Treating S04 as a fresh redesign** — Avoid rebuilding the Bento system. The repo already has working token and primitive layers on both platforms.
- **Over-styling pills and accent colors** — `DESIGN_DIRECTION.md` explicitly warns against too many colored pills and loud color use. Several surfaces already use many badges; S04 should reduce competition, not add more.
- **Making web more ornamental than product-led** — `globals.css` has halos, gradients, blur, and shadows. Keep them subordinate to content hierarchy so the result stays “premium, calm, intentional.”
- **Collapsing review cards** — `DraftReviewView` depends on separate sections for source trust, match trust, diagnostics, and finalize readiness. Combining them may look simpler but would erase the trust model established in S03.
- **Breaking the People recovery surface while polishing it** — S01 identified the unfinished scanned-draft relaunch anchor as fragile. Any S04 changes around `PeopleHomeView` recovery should be verified carefully.
- **Claiming R020 closure from false-green selectors** — If a command reports `Executed 0 tests`, it is not trustworthy proof of executed UI coverage.
- **Letting web and iOS diverge semantically** — The current codebase already has good conceptual alignment; if S04 introduces new card roles or tones on one surface, it should map them intentionally on the other.

## Open risks

- The biggest milestone-close risk remains **assembled proof honesty**: the product can look finished while still carrying selector/discovery caveats from S01/S03.
- The `PeopleHomeView` recovery flow remains a hotspot because S01 explicitly called out relaunched scan-draft recovery as unstable.
- The web companion’s Bento shell is visually coherent, but the CSS effects may drift beyond the “restrained” design direction if S04 adds more flourishes instead of tightening hierarchy.
- The mobile Bento layer currently lacks explicit motion guidance; if S04 adds animation, it should stay subtle and optional rather than inventing unverified motion patterns.

## Skill discovery

Installed skills already directly relevant:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| Frontend UI design | `frontend-design` | installed |
| Component systems / design tokens | `building-components` | installed |
| Motion / interaction review | `design-motion-principles` | installed |

Promising non-installed skills discovered via `npx skills find`:

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available — install with `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill` |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available — install with `npx skills add twostraws/swiftui-agent-skill@swiftui-pro` |
| Next.js App Router | `wshobson/agents@nextjs-app-router-patterns` | available — install with `npx skills add wshobson/agents@nextjs-app-router-patterns` |
| Next.js | `sickn33/antigravity-awesome-skills@nextjs-best-practices` | available — install with `npx skills add sickn33/antigravity-awesome-skills@nextjs-best-practices` |
| Design tokens | `dylanfeltus/skills@design-tokens` | available — install with `npx skills add dylanfeltus/skills@design-tokens` |

### Skill-use guidance for S04
- Use **`frontend-design`** as the primary creative constraint: it reinforces that S04 should produce a memorable but intentional premium system, not generic AI polish.
- Use **`building-components`** to keep token/primitive reuse disciplined if S04 needs to extend Bento components.
- Use **`swiftui`** if mobile surface work expands materially beyond styling tweaks.
- `design-motion-principles` is only relevant if S04 introduces or audits motion; do not use it to justify gratuitous animation.

## Suggested S04 execution checklist

1. **Inventory touched M002 surfaces** and confirm each already uses Bento tokens or identify the few gaps.
2. **Tune mobile consistency** across `CaptureHomeView`, `DraftReviewView`, `PeopleHomeView`, `PersonDetailView`, and `SyncStatusView`:
   - hero-card emphasis
   - section spacing rhythm
   - pill density
   - field-surface consistency
   - stronger hierarchy for the most important trust messages
3. **Tune web consistency** across `/people`, `/people/[id]`, `/circles`:
   - shared section rhythm
   - reduce any ornamental excess that competes with the data
   - keep retry/failure/context panels visibly secondary to the main content story
4. **Do not change observability semantics**; only improve their clarity.
5. **Build milestone proof around real seams**:
   - `bash scripts/verify-s01-live-continuity.sh`
   - truthful mobile UI verification for touched surfaces
   - truthful web tests already covering continuity/read-model routes
   - human-readable evidence that the Bento refresh is present across mobile and web touched surfaces
6. **Document any remaining proof caveats explicitly** instead of flattening them into a “green enough” claim.

## Sources

- Milestone roadmap/context/decisions/requirements (preloaded) — established that S04 owns R024 and supports assembled proof for R019/R020/R021.
- `DESIGN_DIRECTION.md` — defines the visual target and anti-patterns the Bento refresh must follow.
- `AllMyCircles/Features/Shared/Bento/BentoTheme.swift` — confirms mobile token system already exists.
- `AllMyCircles/Features/Shared/Bento/BentoCard.swift` — confirms reusable mobile primitive surfaces already exist.
- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — current refreshed capture launcher pattern.
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — current trust-surface layout and identifiers.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — current recovery/recall/recent people surface and recovery identifier.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — current merged-history/source-continuity detail surface.
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — current sync/failure-visibility surface.
- `web-companion/components/bento-shell.tsx` — current shared web shell.
- `web-companion/components/bento-primitives.tsx` — current web primitive layer.
- `web-companion/app/globals.css` — current web tokens and layout rules.
- `web-companion/app/(app)/people/page.tsx` — current companion overview route.
- `web-companion/app/(app)/people/[id]/page.tsx` — current companion detail route.
- `web-companion/app/(app)/circles/page.tsx` — current companion circles route.
- `npx skills find "SwiftUI"` — discovered additional SwiftUI-focused skills.
- `npx skills find "Next.js"` — discovered additional Next.js-focused skills.
- `npx skills find "design tokens"` — discovered additional token-system skills.
