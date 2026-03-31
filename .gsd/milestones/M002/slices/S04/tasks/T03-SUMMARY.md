---
id: T03
parent: S04
milestone: M002
provides:
  - A real Bento-styled web companion shell plus fuller People/Detail mobile surfaces that preserve the existing continuity/search/detail contracts while matching the refreshed mobile visual system
key_files:
  - AllMyCircles/Features/People/Views/PeopleHomeView.swift
  - AllMyCircles/Features/People/Views/PersonDetailView.swift
  - web-companion/app/globals.css
  - web-companion/app/layout.tsx
  - web-companion/app/(app)/people/page.tsx
  - web-companion/app/(app)/circles/page.tsx
  - web-companion/app/(app)/people/[id]/page.tsx
  - web-companion/src/support/renderPeopleSyncCompanion.js
  - web-companion/src/support/renderPeopleSyncCompanion.ts
  - web-companion/server.mjs
key_decisions:
  - The web shell contract lives in `shell`, `sections`, and `detailPanels` on the render helper so tests can verify premium presentation without mutating the underlying people/sync data adapters.
patterns_established:
  - Keep the Bento shell vocabulary consistent across mobile and web: hero, supporting cards, restrained pills, and explicit continuity panels.
  - For the local companion server, inject the same CSS token file into the raw HTTP layout so the browser preview and page components do not drift visually.
observability_surfaces:
  - `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.test.js`
  - `bash scripts/verify-m002-mobile-surfaces.sh`
  - browser assertions on `http://127.0.0.1:3001/people` and `/people/person-jordan`
duration: 1h 10m
verification_result: passed
completed_at: 2026-03-12T19:05:21Z
blocker_discovered: false
---

# T03: Refresh people/detail and web companion surfaces on the same Bento system

**Carried the Bento system into People/Detail and turned the web companion from bare scaffolding into a real premium shell with stable presentation contracts.**

## What Happened

On mobile, this task finished the job that T02 only partially pulled forward. `PeopleHomeView` now hides the stock list chrome, uses the Bento canvas, and presents recovery, recall, result, and empty states inside the same restrained card language as capture and sync. `PersonDetailView` now uses Bento cards for memberships, encounter history, merge outcome, and source captures so the detail screen reads as one composed memory surface instead of an identity card plus plain list rows.

On the web side, I added a real styling seam through `web-companion/app/globals.css` and imported it from `app/layout.tsx`. The people, circles, and person-detail routes now render against the same warm-paper / restrained-accent vocabulary instead of bare headings and bullets. The local companion server was updated to inject that same CSS file into its raw HTTP layout, so the live browser preview reflects the same shell as the app route files instead of diverging into a second unstyled implementation.

To keep the proof contract honest, I updated `renderPeopleSyncCompanion.{js,ts}` to expose a stable shell/section/detail-panel structure on top of the existing sync and people data. That satisfies the T01 failing contract without polluting the underlying data adapters with UI-only concerns.

## Verification

Ran:

- `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.contract.tsx src/__tests__/people-live-continuity.test.js`
- `bash scripts/verify-m002-mobile-surfaces.sh`
- Browser verification on `http://127.0.0.1:3001/people`
- Browser verification on `http://127.0.0.1:3001/people/person-jordan`

Observed results:

- Web companion tests passed (3/3) with the new shell/section/detail-panel contract.
- `bash scripts/verify-m002-mobile-surfaces.sh` passed with real executed tests across capture premium surface proof, people/detail proof, and sync attention proof.
- Browser assertions passed on the people shell route for the new hero and companion sections.
- Browser assertions passed on the Jordan Lee detail route for identity, timeline, and preserved encounter content.

## Diagnostics

- Use `renderPeopleSyncCompanion.{js,ts}` when you need the stable presentation contract the tests assert against (`shell`, `sections`, `detailPanels`).
- Use `web-companion/app/globals.css` as the source of truth for the current web Bento shell styling.
- For live preview of this branch’s web companion, use the local server on `PORT=3001` rather than port 3000 if another stale process is already occupying the default port.

## Deviations

- Updated `web-companion/server.mjs` in addition to the page files so the local browser preview reflects the same styling seam as the route components.
- Deepened the People/Detail mobile refresh beyond the hero hooks added in T02 so the surfaces actually share the Bento system instead of only satisfying the test identifiers.

## Known Issues

- The broader assembled proof still remains: scan-import relaunch recovery and final milestone-close orchestration are not closed by T03.
- The existing process on port 3000 was serving stale UI from outside this branch’s current server implementation; the verified T03 preview used `PORT=3001` instead.

## Files Created/Modified

- `AllMyCircles/Features/People/Views/PeopleHomeView.swift` — fuller Bento treatment for recovery, recall, results, and empty states
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — fuller Bento treatment for memberships, encounter history, merge outcome, and source captures
- `web-companion/app/globals.css` — shared web Bento tokens and layout/card styling
- `web-companion/app/layout.tsx` — imported the shared global styling seam
- `web-companion/app/(app)/people/page.tsx` — real people workspace shell on the Bento system
- `web-companion/app/(app)/circles/page.tsx` — real circles shell on the Bento system
- `web-companion/app/(app)/people/[id]/page.tsx` — real person detail shell on the Bento system
- `web-companion/src/support/renderPeopleSyncCompanion.js` — stable shell/section/detail-panel contract for executable web proof
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — TypeScript companion of the same render contract
- `web-companion/server.mjs` — local browser server now injects the shared CSS and renders the refreshed shell
