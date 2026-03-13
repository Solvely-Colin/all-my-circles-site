# M002: Productionization, capture intelligence, and memory quality

**Vision:** Turn the verified-but-caveated M001 foundation into a more production-ready and materially better product by wiring the real backend continuity path, retiring known verification gaps, expanding capture inputs and memory quality, and refreshing the touched surfaces with the Bento design direction.

## Success Criteria

- A user can create or update relationship-memory data on iPhone, synchronize it through the real backend path, and see the same truth reflected in the web product without relying on deterministic seeded continuity stand-ins.
- Full-scheme and targeted verification for capture, recall, and sync run the intended tests reliably, and the specific M001 capture/recall UI regressions are no longer the standing proof caveat.
- A user can ingest at least the next-priority additional sources from the PRD, review improved extraction/enrichment output, and trust ambiguous repeat-contact handling because the product asks for confirmation instead of silently bad-merging.
- The mobile and web surfaces materially touched by M002 visibly follow the Bento design direction and feel more premium, calm, and intentional than the M001 baseline.

## Key Risks / Unknowns

- The real hosted backend adapter may reveal auth, schema, or sync assumptions hidden by the seeded continuity seam.
- The current UI-test instability may reflect deeper harness or runtime-state issues rather than selector-only problems.
- New ingestion inputs and smarter matching can degrade trust if data quality is weak or merges are too aggressive.
- The Bento refresh could devolve into cosmetic churn if it is not tied to real touched flows and reusable design tokens/components.

## Proof Strategy

- Real backend continuity risk → retire in S01 by proving live mobile-to-backend-to-web continuity on the existing sync/read-model seams instead of deterministic stand-ins.
- UI-test instability risk → retire in S01 by proving targeted and full-surface capture/recall/sync verification actually execute the intended UI tests and no longer depend on the 0-executed caveat.
- New-ingestion and matching trust risk → retire in S03 by proving additional input sources, conservative repeat-encounter handling, and stronger review/enrichment flows on real persisted relationship-memory data.
- Design-refresh risk → retire in S04 by proving the assembled M002 flows use a coherent Bento-guided visual system across both mobile and web surfaces touched in the milestone.

## Verification Classes

- Contract verification: xcodebuild test targets for capture, recall, persistence, sync, matching, and import flows; web tests for continuity/workspace routes; artifact checks for design-token/component wiring and backend adapter seams.
- Integration verification: real mobile/backend/web continuity through the hosted adapter, plus exercised ingestion flows for new source types and repeat-contact confirmation behavior.
- Operational verification: reconnect/resume behavior through real sync state, stable mobile UI-test execution, and visible attention-state handling for ambiguous matches or backend failures.
- UAT / human verification: premium-feel judgment on the Bento refresh, plus real-world usability judgment on review friction for additional input sources.

## Milestone Definition of Done

This milestone is complete only when all are true:

- all slice deliverables are complete
- the real hosted backend path is wired through the shipped mobile and web continuity surfaces
- the known M001 proof caveats around targeted/full-surface UI execution are retired or replaced by stronger truthful proof
- additional ingestion, review, enrichment, and repeat-contact behavior work on real persisted relationship-memory data
- the Bento-guided visual refresh is actually present in the updated user-facing surfaces, not just documented
- final integrated acceptance scenarios pass against live behavior, not only fixtures or seeded stand-ins

## Requirement Coverage

- Covers: R008, R011, R012, R019, R020, R021, R024
- Partially covers: R010
- Leaves for later: R009, R013, R014, R015, R016, R022, R023, R025, R026
- Orphan risks: none

## Slices

- [x] **S01: Live backend continuity and proof hardening** `risk:high` `depends:[]`
  > After this: the product can prove real mobile-to-backend-to-web continuity and the standing M001 UI-proof caveats are retired or truthfully replaced.
- [x] **S02: Additional ingestion sources and normalization** `risk:high` `depends:[S01]`
  > After this: users can bring in people from the next PRD input sources and see those drafts normalized into the existing relationship-memory model.
- [x] **S03: Review quality, conservative matching, and memory enrichment** `risk:high` `depends:[S01,S02]`
  > After this: users can review richer draft output, handle ambiguous repeat encounters safely, and save improved relationship-memory records with visible trust cues.
- [x] **S04: Bento refresh and assembled milestone proof** `risk:medium` `depends:[S01,S02,S03]`
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
  > After this: the assembled M002 flows feel materially more premium and are proven truthfully across the touched mobile and web surfaces, while the remaining mobile R020 caveat stays explicit.
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
  > After this: the assembled M002 flows feel materially more premium and are proven end-to-end across the touched mobile and web surfaces in a real environment.
>>>>>>> gsd/M002/S04

## Boundary Map

### S01 → S02

Produces:
- real hosted backend adapter and auth/session wiring behind the existing mobile sync and web read-model seams
- stable continuity verification path that exercises live mobile → backend → web data flow
- corrected or replaced UI-test harness/selector strategy for capture, recall, and sync verification
- trustworthy sync/continuity diagnostics that downstream ingestion and matching work can rely on during integration proof

Consumes:
- M001 local-first capture, recall, sync, and web continuity seams as the baseline runtime boundary

### S01 → S03

Produces:
- production-ready persistence/sync boundary that new review and matching behaviors can save through without reverting to seeded-only proof
- stable verification surfaces for persisted contact/encounter/source state after live backend round-trips

Consumes:
- M001 relationship-memory core model and draft-finalization path

### S02 → S03

Produces:
- normalized ingestion contracts for email signature paste, LinkedIn URL import, and phone-contact import into draft/contact enrichment flows
- source-type-specific parsing metadata and draft staging shapes that preserve provenance and confidence state
- import-specific diagnostics and validation surfaces for downstream review/matching logic

Consumes from S01:
- real backend continuity path and stable proof harness

### S03 → S04

Produces:
- improved draft-review contract with stronger enrichment/confidence presentation
- conservative repeat-encounter matching and confirmation workflow that preserves encounter history and prevents silent bad merges
- richer saved relationship-memory records and observability surfaces for ambiguous matches and enriched drafts

Consumes from S01:
- live continuity path and stable verification harness

Consumes from S02:
- normalized additional ingestion sources and draft staging contracts

### S01,S02,S03 → S04

Produces:
- Bento-aligned design tokens/components and updated touched screens across mobile and web
- final integrated proof for live backend continuity, additional ingestion, conservative matching, and refreshed UI quality
- milestone-close evidence that the M001 caveats are retired and the assembled M002 product works as one real system

Consumes from S01:
- real hosted backend continuity and stable proof surfaces

Consumes from S02:
- additional input-source ingestion contracts

Consumes from S03:
- improved review, enrichment, and matching behaviors
