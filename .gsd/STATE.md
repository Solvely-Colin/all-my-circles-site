# GSD State

**Active Milestone:** M001 — Core relationship memory foundation
**Active Slice:** S02 — Relationship memory model and circles
**Active Task:** planning pending
**Phase:** S01 complete and verified; ready to begin S02 planning/execution

## Recent Decisions
- M001 is iPhone-led with a meaningful secondary web companion.
- Local-first capture comes before signup; account-backed sync is part of M001.
- M001 launch capture scope is cards, badges, and quick add.
- S01 will start with a real iPhone app plus unit/UI test targets and failing slice-specific tests before implementation.
- S01 capture paths will share one draft-first pipeline with persisted diagnostics and separate Contact/Encounter/SourceCapture finalization.
- T02 save validation accepts a name or alternate identifying field set, but always requires at least one encounter-context field before finalization.
- T03 keeps business card, badge, and quick add on one draft-first pipeline with persisted source staging, fixture-backed OCR, and stable capture phase diagnostics.
- T04 uses a disk-backed SwiftData store in Application Support, resettable via launch arguments, so unfinished drafts and finalized contacts can survive relaunch while tests can still start clean.

## Blockers
- none

## Next Action
Plan and begin S02 using the now-verified local `Contact`, `Encounter`, and `SourceCapture` model boundary plus the People tab as the navigation root for richer relationship-memory organization.
