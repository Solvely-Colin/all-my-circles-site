# M002 / S01 — Research

**Date:** 2026-03-11

## Summary

S01 directly owns **R019 (Production-ready backend continuity)** and **R020 (Stable full-surface verification for capture, recall, and sync)**. The current repo still proves continuity through deterministic stand-ins rather than a real hosted backend. On iOS, `AllMyCircles/App/AllMyCirclesApp.swift` always constructs `SyncBackendClientFake()` and a locally seeded `AuthSessionClient`, while the web companion in `web-companion/lib/data/people.ts` serves hardcoded seed snapshots keyed by `WEB_COMPANION_SEED`. The Postgres schema contract exists in `backend/schema/sync-schema.sql`, but there is no live adapter in either runtime that reads or writes that schema.

Verification is partially healthier than the M001 caveat: targeted UI tests now actually execute on a valid simulator and the recall/sync suites pass, which materially strengthens proof around R020. But capture proof is still red in truthful execution. On `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests -only-testing:AllMyCirclesUITests/ContextualRecallUITests -only-testing:AllMyCirclesUITests/AccountSyncStatusUITests`, 5 tests executed, 2 failed, both in `CaptureReviewFlowUITests`. So the old “0 executed” caveat is gone for targeted runs on this machine, but S01 still needs capture-flow stabilization before R020 can be called delivered.

## Recommendation

Take S01 as two linked workstreams with one environment seam:

1. **Replace seed-backed continuity with an explicit real-backend adapter seam** that coexists with fake/seed implementations for local and test determinism.
2. **Repair capture UI proof and lock a truthful verification command set** around targeted and full-surface iOS UI suites plus web continuity tests.

The repo is already structured for this: `SyncBackendClient` is a protocol boundary on iOS, and the web companion already centralizes its data access behind `lib/data/people.ts`. The safest path is to preserve local-first behavior while introducing environment-selected live adapters rather than ripping out fake paths wholesale. That aligns with the milestone open question and the project constraint that first useful capture must not depend on backend availability.

## Don't Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Mobile sync transport boundary | `AllMyCircles/Features/Sync/Services/SyncModels.swift` → `SyncBackendClient` | The app already depends on a protocol seam; a live client can slot in without rewriting coordinator orchestration. |
| Sync observability and user-facing status | `RelationshipMemoryStore` sync metadata + `SyncStatusViewModel` | Failure visibility is already encoded in stable metadata fields and UI labels; S01 should preserve and extend this instead of inventing a new status system. |
| Web continuity read-model entrypoint | `web-companion/lib/data/people.ts` | Replace or branch this module to a real backend-backed implementation instead of pushing queries into pages. |
| Backend data model contract | `backend/schema/sync-schema.sql` | The schema already expresses the intended system-of-record tables and sync diagnostics; use it as the implementation target. |

## Existing Code and Patterns

- `AllMyCircles/Features/Sync/Services/SyncModels.swift` — Defines the core sync protocol seam (`SyncBackendClient`), queue payloads, sync phases, and the fake backend currently used everywhere.
- `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift` — Processes pending local records, uploads assets first, then record payloads, and records inspectable failures. This is the right orchestration layer to keep while swapping the backend implementation.
- `AllMyCircles/App/AllMyCirclesApp.swift` — Current app bootstrap hardwires `AuthSessionClient` and `SyncBackendClientFake`; this is the main mobile seam to convert to environment-based runtime selection.
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — Local-first system of record on device; also the durable sync queue and diagnostics source. Any live backend work must preserve this local-first ownership.
- `AllMyCircles/App/UITestSeeder.swift` — Seeds deterministic scenarios for recall and sync proof. Useful for retained test coverage, but not sufficient for S01’s live continuity acceptance.
- `web-companion/lib/data/people.ts` — Entire companion data layer is hardcoded seed snapshots. This is the central web seam to replace with real auth + backend reads.
- `web-companion/lib/auth/session.ts` — Already normalizes a minimal authenticated session contract and throws structured auth errors. Good boundary to keep while wiring real session sourcing.
- `backend/schema/sync-schema.sql` — Strong starting schema with user scoping, sync diagnostics, memberships, encounters, and source-capture storage references. No runtime client currently targets it.
- `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift` — Current capture proof surface. Both tests executed and failed in live targeted verification, making this the immediate R020 red path.
- `AllMyCirclesUITests/People/ContextualRecallUITests.swift` — Targeted recall UI proof now executes and passes on simulator.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — Targeted sync status UI proof now executes and passes on simulator.
- `web-companion/src/__tests__/people-sync-continuity.contract.tsx` — Current web proof is truthful only for the seed adapter, not the live backend path.

## Constraints

- The product must stay **local-first**. `RelationshipMemoryStore` cannot become a cache of a remote-first backend; it remains the device truth for offline capture.
- S01 must preserve **failure visibility**. Existing sync metadata fields (`state`, `pendingAssetCount`, `lastAttemptedAt`, `retryCount`, `lastFailure`) already back UI diagnostics and should survive the live adapter transition.
- The web companion currently has **no real backend runtime**; it depends entirely on seed snapshots. Any live continuity proof must add real session + query infrastructure, not just replace one function body.
- The iOS runtime currently has **no auth/environment configuration seam** for hosted backend endpoints or credentials. Bootstrap work is required before a live adapter can exist.
- The backend schema expects **more entity coverage** (contacts, circles, events, encounters, source captures) than the current mobile sync queue, which presently only materializes contact queue records in `RelationshipMemoryStore`.

## Common Pitfalls

- **Replacing the fake adapter globally too early** — Keep fake/seed implementations available for deterministic unit/UI tests and local proof. Use runtime selection, not destructive replacement.
- **Treating R019 as contact-only continuity** — The schema and milestone boundary imply broader relationship-memory continuity. Even if S01 proves contact-led flow first, document clearly what entity types the live path truly supports.
- **Breaking local-first guarantees during auth wiring** — Session presence should unlock backup/web continuity, not block local capture or review.
- **Assuming web proof becomes live just because pages render** — Current web tests only verify seeded snapshots. S01 needs distinct proof against real backend reads.
- **Declaring R020 fixed because tests execute** — The 0-executed selector problem appears retired on this machine, but capture tests still fail and full-suite reliability still needs confirmation.

## Open Risks

- **Entity-model mismatch risk:** `sync-schema.sql` supports all core entities, but `RelationshipMemoryStore.pendingSyncRecords()` and related sync helpers currently only queue contacts. Live continuity may initially under-deliver versus the declared backend contract.
- **Bootstrap/auth drift risk:** iOS and web both use trivial in-memory session objects today. Real auth wiring could expose assumptions around user identity, record ownership, and seeded test setup.
- **Capture proof instability risk:** The failing capture tests indicate either UI regressions or harness assumptions that still break the intended proof path. S01 cannot close with recall/sync-only green status.
- **False confidence from seed continuity:** The web companion contract test passing (`npm test`) only proves the seed adapter behavior, not hosted continuity.

## Verification Snapshot

### Commands run

- `cd web-companion && npm test` ✅
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesUITests/CaptureReviewFlowUITests -only-testing:AllMyCirclesUITests/ContextualRecallUITests -only-testing:AllMyCirclesUITests/AccountSyncStatusUITests` ⚠️

### Results

- Web companion contract test passed: **1 test executed, 1 passed**.
- Targeted iOS UI run executed **5 tests** total:
  - `AccountSyncStatusUITests`: **pass**
  - `ContextualRecallUITests`: **pass**
  - `CaptureReviewFlowUITests`: **2 failures**

### What this means for S01

- The historical “targeted selector returned success with 0 executed tests” caveat does **not** appear to hold on this machine when using a valid installed simulator destination.
- R020 is still **not** satisfied because capture proof remains red.
- R019 is still **not** satisfied because all continuity code paths remain fake/seed-backed.

## Likely Execution Targets for S01

1. **Introduce runtime configuration for backend/auth selection**
   - Mobile bootstrap in `AllMyCircles/App/AllMyCirclesApp.swift`
   - Possibly `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`
   - Web env/runtime entrypoints around `web-companion/server.mjs` and page loaders

2. **Implement a live mobile backend client behind `SyncBackendClient`**
   - New service beside `SyncModels.swift` / `SyncCoordinator.swift`
   - Must preserve asset-upload then record-upload semantics and failure recording

3. **Implement a real web data adapter**
   - Replace or branch `web-companion/lib/data/people.ts` from seed snapshots to backend reads
   - Keep page contracts stable so UI tests/components do not churn unnecessarily

4. **Repair capture UI proof**
   - Investigate why `recoveredDraftRow` and saved-person row assertions fail in `CaptureReviewFlowUITests.swift`
   - Re-run targeted capture tests until green, then confirm broader intended suite execution

5. **Add live continuity proof path**
   - Separate from deterministic seed tests
   - Should prove mobile write/sync → backend persistence → web read-model visibility

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| Next.js / App Router | `vercel-react-best-practices` | installed |
| Next.js / App Router | `wshobson/agents@nextjs-app-router-patterns` | available |
| Supabase / hosted Postgres backend | `supabase/agent-skills@supabase-postgres-best-practices` | available |
| PostgreSQL | `wshobson/agents@postgresql-table-design` | available |

### Promising external skills not installed

- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add wshobson/agents@nextjs-app-router-patterns`
- `npx skills add supabase/agent-skills@supabase-postgres-best-practices`
- `npx skills add wshobson/agents@postgresql-table-design`

## Sources

- Mobile app bootstrap, seeded session/backend wiring, and test seeding behavior (source: repo files `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/App/UITestSeeder.swift`, `AllMyCircles/Core/Support/AppLaunchConfiguration.swift`)
- Sync protocol seam, coordinator orchestration, and fake backend behavior (source: repo files `AllMyCircles/Features/Sync/Services/SyncModels.swift`, `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift`)
- Durable local-first persistence and sync metadata implementation (source: repo file `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`)
- Sync status observability surface and user-facing diagnostics (source: repo files `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`)
- Seed-backed web data/auth boundaries and local test server behavior (source: repo files `web-companion/lib/data/people.ts`, `web-companion/lib/auth/session.ts`, `web-companion/server.mjs`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`)
- Backend schema contract for live continuity target (source: repo file `backend/schema/sync-schema.sql`)
- Current web and iOS proof surfaces plus truthful execution results (source: repo files `web-companion/src/__tests__/people-sync-continuity.contract.tsx`, `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests.swift`, `AllMyCirclesUITests/People/ContextualRecallUITests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`; commands run in this session)
