---
estimated_steps: 4
estimated_files: 6
---

# T04: Persist imported-source records, surface saved provenance, and close slice verification

**Slice:** S02 — Additional ingestion sources and normalization
**Milestone:** M002

## Description

Finish S02 by ensuring imported drafts finalize into the existing saved-record model, remain visible with correct provenance in people/detail surfaces, and do not break the hosted continuity boundary proven in S01.

## Steps

1. Extend `RelationshipMemoryStore.finalizeDraft` and related saved-source mapping so imported-source drafts persist through the existing `Contact` / `Encounter` / `SourceCapture` path with stable capture kinds, raw source text/reference, and confidence.
2. Update people/detail read-model surfaces to display imported-source labels and remain tolerant of the new capture kinds without introducing a parallel import-only detail architecture.
3. Keep the web live-read mapping compatible with the new source kinds so the supported S01 contact/source-capture continuity boundary remains truthful for imported saved records.
4. Run the targeted persistence/UI suite and `bash scripts/verify-s01-live-continuity.sh` to close the slice with both imported-source proof and continuity regression coverage.

## Must-Haves

- [ ] Finalized imported drafts save through the existing relationship-memory model and remain visible with truthful imported-source provenance in saved detail surfaces.
- [ ] The supported S01 hosted contact/source-capture continuity proof still passes after the new capture kinds are introduced.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
- `bash scripts/verify-s01-live-continuity.sh`

## Observability Impact

- Signals added/changed: Persisted imported-source capture kinds and provenance display labels in saved-record/detail surfaces; continued continuity proof output from the existing S01 script.
- How a future agent inspects this: Run persistence tests, inspect person-detail imported-source summaries, and use the continuity script for mobile/web regression diagnosis.
- Failure state exposed: Any loss of imported-source provenance or unsupported new capture kind in hosted continuity becomes visible through deterministic tests or the existing phase-by-phase continuity script.

## Inputs

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — authoritative draft-finalize boundary that must stay shared.
- `T03` working imported-source draft/review flows — saved-record persistence and detail display depend on these entrypoints creating valid drafts.

## Expected Output

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift`, `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift`, `AllMyCircles/Features/People/Views/PersonDetailView.swift`, and `web-companion/lib/data/live-people.ts` — persisted imported-source compatibility across mobile save, detail, and supported hosted continuity reads.
