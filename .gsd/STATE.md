# GSD State

**Active Milestone:** M001 — Core relationship memory foundation
**Active Slice:** none
**Active Task:** M001 complete
**Phase:** S04 is complete. M001 now has completed seeded integrated proof across mobile sync state derivation and the running authenticated web companion, including visible attention-needed diagnostics and updated closeout artifacts.

## Recent Decisions
- M001 is iPhone-led with a meaningful secondary web companion.
- Local-first capture comes before signup; account-backed sync is part of M001.
- M001 launch capture scope is cards, badges, and quick add.
- S01 will start with a real iPhone app plus unit/UI test targets and failing slice-specific tests before implementation.
- S01 capture paths will share one draft-first pipeline with persisted diagnostics and separate Contact/Encounter/SourceCapture finalization.
- T02 save validation accepts a name or alternate identifying field set, but always requires at least one encounter-context field before finalization.
- T03 keeps business card, badge, and quick add on one draft-first pipeline with persisted source staging, fixture-backed OCR, and stable capture phase diagnostics.
- T04 routes manual circle membership edits through RelationshipMemoryStore.setMembership and a shared PeopleOrganizationViewModel instance so People and Circles refresh from the same store-backed snapshot.
- S02 uses a dedicated people/circles organization boundary instead of growing `CaptureFlowViewModel` into the long-term organization owner.
- S02 UI-test seeding is now stabilized by running the app with an in-memory store in UI-test mode and seeding before view-model creation.
- Fixture-backed extraction tests now inject the repository fixture directory explicitly in unit tests.
- S03 will start with failing persistence, recall-view-model, and People-tab UI tests driven by a seeded recall scenario before implementation.
- S03 keeps contextual recall at the `RelationshipMemoryStore` plus People-side view-model boundary with deterministic match metadata instead of view-local filtering.
- T04 closes S03 with passing targeted persistence/view-model proof while explicitly treating the 0-executed targeted UI-test selector as a verification caveat rather than silently claiming full UI proof.
- S04 T01 extends the existing UI-test seeding seam for sync scenarios (`syncLocalOnly`, `syncHealthy`, `syncNeedsAttention`) instead of inventing a parallel sync-specific harness.
- S04 T03 composes seeded mobile sync state through the real app-root session/coordinator/view-model stack and exposes diagnostics via a shipped Sync tab instead of a debug-only sync entrypoint.
- S04 T04 keeps the web companion behind shared authenticated read-model mappers and a Postgres-first schema contract, with deterministic local seed adapters standing in for the yet-to-be-wired hosted backend client.
- S04 closeout treats deterministic seeded sync continuity as the truthful local execution proof boundary until the hosted backend adapter is configured.

## Blockers
- Full-scheme verification is still red in `AllMyCirclesUITests/Capture/CaptureReviewFlowUITests`:
  - `testFixtureScanReviewRecoversDraftStateAfterRelaunch`
  - `testQuickAddReviewBlocksFinalizeUntilRequirementsPass`
- One existing contextual recall UI path is still red in full UI-suite execution:
  - `AllMyCirclesUITests/People/ContextualRecallUITests.testPeopleTabShowsRecentPeopleBeforeRecallQueryAndAllowsResultNavigation`
- Targeted `AllMyCirclesUITests/Sync/AccountSyncStatusUITests` selection still reports 0 executed tests in this environment even though the targeted S04 command succeeds.
- The web companion still uses deterministic synchronized seed data rather than a configured live hosted backend adapter.

## Next Action
Plan milestone-close follow-up work: reconcile the targeted UI-test selector issue, fix the existing full-suite UI regressions, and wire the real hosted backend adapter behind the established S04 schema/read-model seams.