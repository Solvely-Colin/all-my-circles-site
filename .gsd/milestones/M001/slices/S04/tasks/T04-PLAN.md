---
estimated_steps: 5
estimated_files: 8
---

# T04: Build the backend and web companion on real synchronized data

**Slice:** S04 — Account-backed sync and web companion integration
**Milestone:** M001

## Description

Create the real backend/web side of S04. This task defines the synchronized backend schema/storage contract and ships a meaningful authenticated web companion that reads real synchronized relationship-memory data for recent people, circles, contextual search, person detail, and sync recency.

## Steps

1. Define the backend schema and storage/auth contract so finalized contacts, encounters, circles, events, source captures, and sync metadata have a durable server-side home.
2. Build server-side auth/session access for the web companion and protect the authenticated app routes.
3. Implement server-side data access utilities that map synchronized backend rows into the same conceptual list/detail/recall shapes proven on mobile in S03.
4. Build the authenticated web companion routes for recent people, circles, person detail, contextual search, and visible sync state using real data access instead of hardcoded fixtures.
5. Run the web continuity tests and local app smoke check until the companion renders synchronized data correctly.

## Must-Haves

- [ ] Web companion routes are authenticated and backed by real synchronized data.
- [ ] Recent people, circles, contextual search, person detail, and sync recency are all represented in the companion.
- [ ] The backend contract preserves Postgres as the system of record and treats source assets as a storage-backed channel, not inline blob data.

## Verification

- `pnpm --dir web-companion test -- --runInBand people-sync-continuity`
- Local browser smoke check against the running companion verifying recent people, circles, search results, person detail, and sync status render from seeded synchronized data.

## Observability Impact

- Signals added/changed: Server-visible sync recency, attention-needed state, and authenticated route protection outcomes.
- How a future agent inspects this: Web companion UI, server-side data mappers, and backend sync tables/status fields localize cross-surface issues.
- Failure state exposed: Missing session, stale sync, and attention-needed records have explicit UI/state surfaces instead of blank screens.

## Inputs

- S03 summary forward intelligence — reuse the existing recall/list/detail contract instead of inventing a web-only search model.
- T02 output — mobile sync metadata and backend client contract define what the backend must accept and return.
- S04 research recommendation — Postgres remains system of record and assets use object storage.

## Expected Output

- `backend/schema/*` — backend persistence contract for synchronized data.
- `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx` — authenticated companion routes.
- `web-companion/lib/data/people.ts` and `web-companion/lib/auth/session.ts` — server-side data/auth wiring.
- `web-companion/src/__tests__/people-sync-continuity.test.tsx` — now passing against real data wiring.
