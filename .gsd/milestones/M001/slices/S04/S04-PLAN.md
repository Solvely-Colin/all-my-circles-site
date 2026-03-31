# S04: Account-backed sync and web companion integration

**Goal:** Add account-backed sync and a meaningful secondary web companion without breaking the local-first iPhone app, with visible sync and attention state across mobile and web.
**Demo:** A user can create/finalize people locally on iPhone, sign into an account later, sync finalized contacts/circles/events/encounter context plus source-capture metadata and assets to the backend, and view the same synchronized recent people, circles, contextual search, person detail, and sync-health state in the web companion.

## Must-Haves

- Finalized local relationship-memory records sync to an account-backed backend without making signup required for first meaningful mobile use.
- Source-capture assets and metadata have an explicit upload path and visible attention state when upload or record sync fails.
- The iPhone app exposes signed-out, syncing, healthy, and attention-needed sync state plus last-sync diagnostics.
- The web companion is a real authenticated product surface, not an admin shell: recent people, contextual search continuity, circles visibility, person detail, and sync recency must work on synchronized data.
- Drafts remain local-only attention-state items in M001; this slice does not collapse the draft/finalized trust boundary.
- Verification proves both happy-path continuity and at least one inspectable failure/diagnostic path for sync.

## Proof Level

- This slice proves: integration
- Real runtime required: yes
- Human/UAT required: yes

## Verification

- `AllMyCirclesTests/Sync/SyncMetadataAndQueueTests.swift` — proves finalized entities gain durable sync metadata, drafts stay local-only, and failure state records phase/code/message/timestamps.
- `AllMyCirclesTests/Sync/SyncCoordinatorTests.swift` — proves reconnect/resume, asset-upload-before-record-finalization behavior, and conservative outbound sync transitions against a deterministic backend client fake.
- `AllMyCirclesTests/Sync/SyncStatusViewModelTests.swift` — proves signed-out/local-only, syncing, healthy, and attention-needed states surface correctly from durable sync diagnostics.
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift` — proves the iPhone account/sync surface shows local-only, connected, and attention-needed states with stable accessibility identifiers.
- `web-companion/src/__tests__/people-sync-continuity.test.tsx` — proves authenticated recent people, circles, search continuity, person detail rendering, and sync status badges against seeded synchronized data.
- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncMetadataAndQueueTests -only-testing:AllMyCirclesTests/SyncCoordinatorTests -only-testing:AllMyCirclesTests/SyncStatusViewModelTests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests`
- `pnpm --dir web-companion test -- --runInBand people-sync-continuity`
- Integrated runtime proof: start the web companion locally, run the seeded mobile sync scenario, then verify the synced person appears in the browser with `browser_assert` checks for recent people, circles, person detail, and visible sync recency.
- Failure-path proof: run the seeded backend failure scenario and verify the mobile and web surfaces expose attention-needed state, last failure phase, and retry affordance without losing local data.

## Observability / Diagnostics

- Runtime signals: durable per-entity sync metadata, sync run status transitions, asset-upload state, last successful sync timestamp, retry count, and stable failure codes/messages.
- Inspection surfaces: `RelationshipMemoryStore` sync query APIs, mobile sync/account screen, stable UI identifiers, backend sync status endpoints/tables, and web companion sync badges/panels.
- Failure visibility: last sync phase, last failure timestamp, per-record attention-needed state, queued/pending counts, and signed-out/local-only fallback state.
- Redaction constraints: do not log auth tokens, raw asset bytes, or private contact payloads beyond already-persisted user data; diagnostics should use IDs, phases, counts, and redacted error summaries.

## Integration Closure

- Upstream surfaces consumed: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/App/RootView.swift`, existing Contact/Encounter/Circle/Event/SourceCapture models, and the S03 recall contract.
- New wiring introduced in this slice: local sync metadata + queueing, mobile auth/session and sync coordinator composition, backend persistence/storage/auth contract, seeded sync diagnostics, and a Next.js web companion wired to the synchronized Postgres-backed data.
- What remains before the milestone is truly usable end-to-end: milestone-close integrated proof still needs the previously documented capture/recal UI-test caveats reconciled if M001 wants fully green simulator automation across all slices.

## Tasks

- [x] **T01: Add failing sync contract and companion continuity tests** `est:1h`
  - Why: S04 needs executable stopping conditions before architecture changes; this task defines the sync, diagnostics, and web continuity contracts the rest of the slice must satisfy.
  - Files: `AllMyCirclesTests/Sync/SyncMetadataAndQueueTests.swift`, `AllMyCirclesTests/Sync/SyncCoordinatorTests.swift`, `AllMyCirclesTests/Sync/SyncStatusViewModelTests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, `web-companion/src/__tests__/people-sync-continuity.test.tsx`, `AllMyCircles/App/UITestSeeder.swift`, `project.yml`, `package.json`
  - Do: Add initially failing iOS unit/UI tests and web companion tests that assert drafts stay local-only, finalized records gain durable sync metadata, sync failures are inspectable, mobile sync status is visible, and synchronized recent people/circle/detail/search data renders in the web companion. Wire the new test targets/commands into the repo without claiming runtime functionality yet.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesTests/SyncMetadataAndQueueTests -only-testing:AllMyCirclesTests/SyncCoordinatorTests -only-testing:AllMyCirclesTests/SyncStatusViewModelTests -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests` and `pnpm --dir web-companion test -- --runInBand people-sync-continuity` both fail for the expected missing implementation reasons.
  - Done when: The slice has named failing tests for mobile sync metadata, sync orchestration, sync UI, and web continuity, and those failures point at missing S04 behavior rather than test harness gaps.
- [x] **T02: Add local sync metadata, auth/session boundary, and sync diagnostics in the iPhone app** `est:2h`
  - Why: R006 and R010 require the mobile app to remain local-first while gaining durable account-backed sync state and inspectable failure surfaces.
  - Files: `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/People/Models/Contact.swift`, `AllMyCircles/Features/People/Models/Encounter.swift`, `AllMyCircles/Features/People/Models/SourceCapture.swift`, `AllMyCircles/Features/People/Models/Circle.swift`, `AllMyCircles/Features/People/Models/Event.swift`, `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift`, `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`
  - Do: Add additive sync metadata for finalized syncable entities plus store APIs for pending/failed/synced inspection, keep drafts excluded from outbound sync, introduce an auth/session plus backend client boundary, and implement sync coordination rules for asset upload, record upsert, reconnect resume, and durable failure-state recording.
  - Verify: The targeted sync unit tests pass and store/view-model inspection shows signed-out/local-only, syncing, healthy, and attention-needed states with stable failure metadata.
  - Done when: The mobile app can compute and persist truthful sync state for finalized data without regressing local-only use, and the new sync tests pass.
- [x] **T03: Ship the mobile account/sync surface and app composition wiring** `est:1h30m`
  - Why: Sync is not launchable if users cannot connect an account later, understand local-only mode, or see when sync needs attention.
  - Files: `AllMyCircles/App/AllMyCirclesApp.swift`, `AllMyCircles/App/RootView.swift`, `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/App/UITestSeeder.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
  - Do: Compose the new session/sync services at app startup, add a visible account/sync entrypoint in the app shell, surface last sync time/pending counts/failure state/retry action, and keep the signed-out experience explicitly useful and local-only. Reuse People-side organization data where needed instead of duplicating read models.
  - Verify: `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:AllMyCirclesUITests/Sync/AccountSyncStatusUITests -only-testing:AllMyCirclesTests/SyncStatusViewModelTests`
  - Done when: A user can reach a real sync/account screen in the app, see truthful sync state, and the mobile sync UI verification passes.
- [x] **T04: Build the backend and web companion on real synchronized data** `est:2h30m`
  - Why: R007 requires a meaningful secondary web companion and S04 is the slice that must actually wire mobile-to-backend-to-web continuity.
  - Files: `web-companion/package.json`, `web-companion/app/layout.tsx`, `web-companion/app/(app)/people/page.tsx`, `web-companion/app/(app)/people/[id]/page.tsx`, `web-companion/app/(app)/circles/page.tsx`, `web-companion/lib/data/people.ts`, `web-companion/lib/auth/session.ts`, `backend/schema/*`
  - Do: Create the authenticated companion shell, wire server-side data access to the synchronized backend tables, implement recent people, circles, contextual search, person detail, and sync recency/attention surfaces using the same conceptual read model as S03, and ensure backend schema/storage contracts match the mobile sync boundary.
  - Verify: `pnpm --dir web-companion test -- --runInBand people-sync-continuity` and a local browser smoke check against the running seeded app.
  - Done when: The web companion renders real synchronized relationship-memory data behind auth, not fixtures hardcoded in the UI, and the web continuity tests pass.
- [x] **T05: Prove integrated mobile-to-backend-to-web continuity and failure visibility** `est:1h30m`
  - Why: The slice is only honestly closed when the real wiring is exercised end-to-end, including a visible failure-path signal.
  - Files: `AllMyCircles/App/UITestSeeder.swift`, `AllMyCirclesTests/Sync/SyncCoordinatorTests.swift`, `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`, `web-companion/src/__tests__/people-sync-continuity.test.tsx`, `.gsd/milestones/M001/slices/S04/S04-SUMMARY.md`, `.gsd/PROJECT.md`, `.gsd/REQUIREMENTS.md`
  - Do: Add deterministic seeded sync scenarios for success and recoverable failure, run the targeted mobile/web verification plus browser assertions against the local companion, confirm local-only fallback survives auth/sync issues, and update slice closeout artifacts with truthful proof and remaining milestone caveats.
  - Verify: Full S04 targeted xcodebuild command, web companion test command, and browser assertions for synced people/circles/detail plus attention-needed failure state all pass.
  - Done when: The real S04 demo is exercised across mobile, backend, and web with one happy-path and one inspectable failure-path proof, and the slice closeout artifacts reflect the actual verification boundary.

## Files Likely Touched

- `project.yml`
- `package.json`
- `AllMyCircles/App/AllMyCirclesApp.swift`
- `AllMyCircles/App/RootView.swift`
- `AllMyCircles/App/UITestSeeder.swift`
- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`
- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`
- `AllMyCircles/Features/People/Models/Contact.swift`
- `AllMyCircles/Features/People/Models/Encounter.swift`
- `AllMyCircles/Features/People/Models/SourceCapture.swift`
- `AllMyCircles/Features/People/Models/Circle.swift`
- `AllMyCircles/Features/People/Models/Event.swift`
- `AllMyCircles/Features/Sync/Services/SyncCoordinator.swift`
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift`
- `AllMyCircles/Features/Sync/Views/SyncStatusView.swift`
- `AllMyCirclesTests/Sync/SyncMetadataAndQueueTests.swift`
- `AllMyCirclesTests/Sync/SyncCoordinatorTests.swift`
- `AllMyCirclesTests/Sync/SyncStatusViewModelTests.swift`
- `AllMyCirclesUITests/Sync/AccountSyncStatusUITests.swift`
- `backend/schema/`
- `web-companion/package.json`
- `web-companion/app/layout.tsx`
- `web-companion/app/(app)/people/page.tsx`
- `web-companion/app/(app)/people/[id]/page.tsx`
- `web-companion/app/(app)/circles/page.tsx`
- `web-companion/lib/data/people.ts`
- `web-companion/lib/auth/session.ts`
- `web-companion/src/__tests__/people-sync-continuity.test.tsx`
- `.gsd/PROJECT.md`
- `.gsd/REQUIREMENTS.md`
- `.gsd/milestones/M001/slices/S04/S04-SUMMARY.md`
