---
estimated_steps: 4
estimated_files: 5
---

# T04: Enrich saved-memory detail surfaces and close slice verification

**Slice:** S03 — Review quality, conservative matching, and memory enrichment
**Milestone:** M002

## Description

Project merged outcomes back into saved-memory surfaces so users can verify preserved encounter/source continuity after save, and close the slice with truthful people-detail plus hosted-boundary regression proof.

## Steps

1. Update `PeopleOrganizationViewModel` so person detail snapshots project per-encounter source attribution, multiple saved source captures, and any merge outcome summary needed for inspection.
2. Update `PersonDetailView` to render merged source continuity and richer saved-memory trust cues without collapsing everything to the first source label.
3. Extend `PeopleOrganizationViewModelTests.swift` and any needed persistence assertions so merged-contact detail projections are proven, not inferred.
4. Rerun the full slice verification set, including `scripts/verify-s01-live-continuity.sh`, to confirm S03 changes stay within the supported hosted contact/source-capture boundary.

## Must-Haves

- [ ] Saved person detail truthfully shows merged encounter/source continuity rather than one misleading first-source label.
- [ ] Slice closeout includes both feature verification and a regression check for the supported S01 hosted continuity boundary.

## Verification

- `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/People/PeopleOrganizationViewModelTests -only-testing:AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests -only-testing:AllMyCirclesUITests/Capture/AdditionalIngestionSourcesUITests`
- `bash scripts/verify-s01-live-continuity.sh`

## Observability Impact

- Signals added/changed: Saved detail snapshots gain inspectable merged-history projection instead of flattening to one source label.
- How a future agent inspects this: Use `PeopleOrganizationViewModelTests`, person detail UI, and the continuity script for quick localization of post-save or hosted-regression issues.
- Failure state exposed: If merged history is lost or mislabeled, projection tests and detail UI assertions fail explicitly.

## Inputs

- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — current detail projection that assigns one first-source label to all encounters.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — current detail UI that lightly surfaces only the first source capture.
- S01/S02 summaries — the supported live regression boundary remains contact/source-capture continuity and must stay green.

## Expected Output

- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — enriched person detail projection for merged source and encounter continuity.
- `AllMyCircles/Features/People/Views/PersonDetailView.swift` — saved-memory UI showing richer merged-history trust cues.
- `AllMyCirclesTests/People/PeopleOrganizationViewModelTests.swift` — passing detail-projection proof for merged records.
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — final persistence assertions aligned with saved detail behavior.
- `scripts/verify-s01-live-continuity.sh` — rerun as slice-close regression check on the supported hosted boundary.
