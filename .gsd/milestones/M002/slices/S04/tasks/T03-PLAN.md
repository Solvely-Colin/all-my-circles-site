---
estimated_steps: 6
estimated_files: 6
---

# T03: Refresh people/detail and web companion surfaces on the same Bento system

**Slice:** S04 — Bento refresh and assembled milestone proof
**Milestone:** M002

## Description

Carry the same design language into the people/recall/detail flows and the web companion so M002 reads as one assembled product rather than a refreshed capture flow bolted onto older shells.

## Steps

1. Refresh `PeopleHomeView` so recovery, recall, circle filters, recent people, and recall results use the new Bento hierarchy while preserving current behavior and identifiers.
2. Refresh `PersonDetailView` so identity, memberships, encounter history, merge outcomes, and source captures feel composed and easier to scan without hiding continuity details.
3. Add a minimal web styling seam through `app/layout.tsx` and `app/globals.css` for neutral surfaces, accent usage, typography, and card/list treatments aligned to the design direction.
4. Rework the web people and circles pages onto that styling seam so sync state, recent people, search results, and circles feel like real product surfaces instead of bare lists.
5. Preserve the current data contracts and test entrypoints; do not replace the seeded/live adapters or weaken continuity diagnostics to make the UI prettier.
6. Re-run the mobile/web proof surfaces and tighten anything that regresses continuity visibility or stable hooks.

## Must-Haves

- [ ] People/detail mobile surfaces and the web companion share the same Bento visual system as capture/review/sync.
- [ ] The refreshed web and people/detail surfaces preserve the existing continuity, search, merge/source, and sync diagnostics used by tests and future agents.

## Verification

- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.test.js`
- `bash scripts/verify-m002-mobile-surfaces.sh`

## Observability Impact

- Signals added/changed: None at the underlying data layer; this task keeps existing person-detail and web continuity outputs while making them visually structured.
- How a future agent inspects this: Use the same `peopleRecall*`, `personDetail*`, and web companion render/test contracts after the refresh.
- Failure state exposed: Sync failure text, merge outcome summaries, source diagnostics, and recall-empty guidance remain visible on the refreshed surfaces.

## Inputs

- `DESIGN_DIRECTION.md` — the locked Bento direction for hierarchy, palette restraint, and premium surface treatment.
- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — current recall/recovery/recent/results shell.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — current saved-detail continuity and merge/source surface.
- `web-companion/app/layout.tsx` — current empty shell for web pages.
- `web-companion/app/(app)/people/page.tsx` — current bare people page.
- `web-companion/app/(app)/circles/page.tsx` — current bare circles page.

## Expected Output

- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — refreshed recall/recovery/recent/results surface using Bento hierarchy.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — refreshed detail surface with better continuity and merge/source scanability.
- `web-companion/app/layout.tsx` — shared web shell that imports the new styling seam.
- `web-companion/app/globals.css` — restrained Bento-aligned web tokens and component styles.
- `web-companion/app/(app)/people/page.tsx` — real people workspace surface on the new web system.
- `web-companion/app/(app)/circles/page.tsx` — real circles workspace surface on the new web system.
