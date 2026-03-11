# Requirements

This file is the explicit capability and coverage contract for the project.

Use it to track what is actively in scope, what has been validated by completed work, what is intentionally deferred, and what is explicitly out of scope.

Guidelines:
- Keep requirements capability-oriented, not a giant feature wishlist.
- Requirements should be atomic, testable, and stated in plain language.
- Every **Active** requirement should be mapped to a slice, deferred, blocked with reason, or moved out of scope.
- Each requirement should have one accountable primary owner and may have supporting slices.
- Research may suggest requirements, but research does not silently make them binding.
- Validation means the requirement was actually proven by completed work and verification, not just discussed.

## Active

### R001 — Mobile relationship capture loop
- Class: primary-user-loop
- Status: validated
- Description: Users can quickly create or review a person record from business cards, event badges, or quick add on iPhone, attach encounter context, and save a usable contact.
- Why it matters: This is the product's front-door behavior and the fastest path to the promise that valuable connections are not lost.
- Source: user
- Primary owning slice: M001/S01
- Supporting slices: M001/S02
- Validation: mapped
- Notes: M001 is app-first; capture must remain fast and resilient in real-world conditions.

### R002 — Offline-first continuity
- Class: continuity
- Status: validated
- Description: Users can capture contacts, encounters, source assets, and circles without connectivity, keep working locally, and sync later without losing work.
- Why it matters: Offline operation is product-defining and necessary for conferences, travel, and unreliable connectivity.
- Source: user
- Primary owning slice: M001/S01
- Supporting slices: M001/S04
- Validation: mapped
- Notes: Local-first behavior comes before network dependency; account-backed sync exists but does not block immediate use.

### R003 — Context-first relationship memory model
- Class: core-capability
- Status: validated
- Description: The system models contacts, encounters, circles, events, and source captures so that encounter context remains first-class instead of being flattened into generic contact fields.
- Why it matters: The product is differentiated by preserving why someone matters, not just how to contact them.
- Source: user
- Primary owning slice: M001/S01
- Supporting slices: M001/S02, M001/S03
- Validation: mapped
- Notes: Encounters must accumulate over time under a contact.

### R004 — Contextual recall and search
- Class: core-capability
- Status: active
- Description: Users can find people by event, location, notes, interests, circles, tags, company, and recent encounters, with core everyday recall available in the free product.
- Why it matters: If users cannot recall who they met and why, the product fails its core promise.
- Source: user
- Primary owning slice: M001/S03
- Supporting slices: M001/S02
- Validation: mapped
- Notes: Advanced search depth may expand later, but core recall cannot be paywalled away.

### R005 — Circles as a primary organizing layer
- Class: differentiator
- Status: active
- Description: Circles feel like a first-class way to organize people through manual and smart grouping rather than a buried metadata system.
- Why it matters: Circles are one of the top v1 success features and a key part of product differentiation.
- Source: user
- Primary owning slice: M001/S02
- Supporting slices: M001/S03
- Validation: mapped
- Notes: Tags are supporting building blocks; circles are the main user-visible grouping concept.

### R006 — Baseline account-backed sync without blocking local use
- Class: launchability
- Status: active
- Description: Users can start locally and later create or use an account so their data is backed up and synchronized as part of the real product experience.
- Why it matters: Launch readiness requires a durable path beyond a single device while preserving low-friction local onboarding.
- Source: user
- Primary owning slice: M001/S04
- Supporting slices: M001/S01
- Validation: mapped
- Notes: Account creation cannot be a prerequisite for first meaningful capture.

### R007 — Meaningful web companion for M001
- Class: launchability
- Status: active
- Description: M001 includes a secondary web companion that supports meaningful contact management and continuity with the mobile product, without replacing the iPhone-led experience.
- Why it matters: The user explicitly wants app-first with a real cross-surface companion rather than app-only scope.
- Source: user
- Primary owning slice: M001/S04
- Supporting slices: M001/S03
- Validation: mapped
- Notes: Companion scope should stay secondary to the iPhone core loop in M001.

### R008 — Conservative repeat-encounter matching
- Class: quality-attribute
- Status: active
- Description: When a user meets the same person again, the system only auto-merges at high confidence and otherwise asks the user to confirm while preserving encounter history.
- Why it matters: Relationship memory is damaged by silent incorrect merges more than by occasional duplicate review.
- Source: user
- Primary owning slice: M002/S02
- Supporting slices: M002/S01
- Validation: mapped
- Notes: Early versions should bias toward trust and reversibility.

### R009 — Pricing foundation with free habit loop and paid expansion
- Class: launchability
- Status: active
- Description: The product supports a free tier up to 20 contacts and a paid path for unlimited contacts plus premium capabilities.
- Why it matters: Packaging affects real launch behavior, upgrade pressure, and what value is preserved for habit formation.
- Source: user
- Primary owning slice: M003/S02
- Supporting slices: M003/S01
- Validation: mapped
- Notes: Current pricing values are working contract assumptions and may be refined later.

### R010 — Failure visibility for sync and data confidence
- Class: failure-visibility
- Status: active
- Description: Users can see when scan confidence is imperfect, when sync needs attention, and when data conflicts require review instead of experiencing silent failure.
- Why it matters: The product relies on imperfect real-world capture and later synchronization, so failures must be visible and recoverable.
- Source: inferred
- Primary owning slice: M001/S04
- Supporting slices: M002/S01, M003/S03
- Validation: mapped
- Notes: Draft review, sync status, and conflict surfaces are part of trust.

## Validated

### R001 — Mobile relationship capture loop
- Class: primary-user-loop
- Status: validated
- Description: Users can quickly create or review a person record from business cards, event badges, or quick add on iPhone, attach encounter context, and save a usable contact.
- Why it matters: This is the product's front-door behavior and the fastest path to the promise that valuable connections are not lost.
- Source: user
- Primary owning slice: M001/S01
- Supporting slices: M001/S02
- Validation: proven by passing unit tests, passing UI tests, full-scheme simulator verification, and manual simulator smoke check for quick add plus fixture-backed scan flows.
- Notes: S01 proved the local iPhone draft-review-save loop across all three launch capture entrypoints.

### R002 — Offline-first continuity
- Class: continuity
- Status: validated
- Description: Users can capture contacts, encounters, source assets, and circles without connectivity, keep working locally, and sync later without losing work.
- Why it matters: Offline operation is product-defining and necessary for conferences, travel, and unreliable connectivity.
- Source: user
- Primary owning slice: M001/S01
- Supporting slices: M001/S04
- Validation: proven at the S01 local layer by persistence/recovery tests, relaunch UI recovery verification, and manual relaunch smoke check for drafts and finalized local records.
- Notes: S01 validates local-first continuity for drafts, source assets, encounters, and finalized records; later sync continuity still belongs to S04.

### R003 — Context-first relationship memory model
- Class: core-capability
- Status: validated
- Description: The system models contacts, encounters, circles, events, and source captures so that encounter context remains first-class instead of being flattened into generic contact fields.
- Why it matters: The product is differentiated by preserving why someone matters, not just how to contact them.
- Source: user
- Primary owning slice: M001/S01
- Supporting slices: M001/S02, M001/S03
- Validation: proven by finalization tests and runtime detail flow showing separate local Contact, Encounter, and SourceCapture entities after save.
- Notes: Circles/events depth still expands later, but S01 proved the core separation of contact vs encounter/source data.

## Deferred

### R011 — Email signature ingestion
- Class: core-capability
- Status: deferred
- Description: Users can paste an email signature to create or enrich a contact.
- Why it matters: It expands capture coverage for non-card workflows.
- Source: user
- Primary owning slice: M002/S01
- Supporting slices: none
- Validation: unmapped
- Notes: Explicitly deferred behind cards, badges, and quick add for M001.

### R012 — LinkedIn URL and phone contact import
- Class: core-capability
- Status: deferred
- Description: Users can create or enrich contacts from LinkedIn URLs and device contact imports.
- Why it matters: These broaden ingestion sources and backfill relationship memory.
- Source: user
- Primary owning slice: M002/S01
- Supporting slices: none
- Validation: unmapped
- Notes: Not part of launch capture scope.

### R013 — Follow-up reminders and inbox workflow
- Class: primary-user-loop
- Status: deferred
- Description: Users can manage reminders and follow-up actions from a dedicated workflow.
- Why it matters: Follow-up is valuable monetizable behavior layered on top of strong capture and recall.
- Source: user
- Primary owning slice: M003/S01
- Supporting slices: none
- Validation: unmapped
- Notes: Deliberately treated as later paid layer, not M001 core promise.

### R014 — HubSpot bidirectional sync and conflict resolution
- Class: integration
- Status: deferred
- Description: Paid users can connect HubSpot, synchronize relevant contact fields both ways, and resolve conflicts explicitly.
- Why it matters: This is a meaningful expansion path for CRM-heavy users without making HubSpot the source of truth.
- Source: user
- Primary owning slice: M003/S03
- Supporting slices: M003/S01, M003/S02
- Validation: unmapped
- Notes: HubSpot is phased after the core relationship-memory product proves itself.

### R015 — Team sharing and analytics
- Class: admin/support
- Status: deferred
- Description: Teams can share relationship context and analyze network activity at broader scale.
- Why it matters: These support later expansion beyond solo professionals.
- Source: user
- Primary owning slice: M004/S02
- Supporting slices: M004/S01
- Validation: unmapped
- Notes: Explicit expansion milestone material.

### R016 — AI-assisted enrichment beyond extraction
- Class: differentiator
- Status: deferred
- Description: The product uses broader AI enrichment to infer or enhance relationship context beyond direct capture extraction.
- Why it matters: It could deepen differentiation if it improves memory quality without reducing trust.
- Source: user
- Primary owning slice: M004/S01
- Supporting slices: none
- Validation: unmapped
- Notes: Deferred because early roadmap should prove fundamentals first.

## Out of Scope

### R017 — HubSpot as source of truth
- Class: anti-feature
- Status: out-of-scope
- Description: The product will not reduce itself to a HubSpot sync pipe or defer ownership of relationship memory to HubSpot.
- Why it matters: This preserves the product's identity and protects the differentiated context model.
- Source: user
- Primary owning slice: none
- Supporting slices: none
- Validation: n/a
- Notes: Postgres/backend remains system of record.

### R018 — QR code support in M001
- Class: constraint
- Status: out-of-scope
- Description: QR code capture is not part of the M001 launch contract unless later explicitly promoted.
- Why it matters: This prevents scope drift away from the prioritized launch capture inputs.
- Source: user
- Primary owning slice: none
- Supporting slices: none
- Validation: n/a
- Notes: May be reconsidered in a later milestone.

## Traceability

| ID | Class | Status | Primary owner | Supporting | Proof |
|---|---|---|---|---|---|
| R001 | primary-user-loop | validated | M001/S01 | M001/S02 | proven |
| R002 | continuity | validated | M001/S01 | M001/S04 | proven |
| R003 | core-capability | validated | M001/S01 | M001/S02, M001/S03 | proven |
| R004 | core-capability | active | M001/S03 | M001/S02 | mapped |
| R005 | differentiator | active | M001/S02 | M001/S03 | mapped |
| R006 | launchability | active | M001/S04 | M001/S01 | mapped |
| R007 | launchability | active | M001/S04 | M001/S03 | mapped |
| R008 | quality-attribute | active | M002/S02 | M002/S01 | mapped |
| R009 | launchability | active | M003/S02 | M003/S01 | mapped |
| R010 | failure-visibility | active | M001/S04 | M002/S01, M003/S03 | mapped |
| R011 | core-capability | deferred | M002/S01 | none | unmapped |
| R012 | core-capability | deferred | M002/S01 | none | unmapped |
| R013 | primary-user-loop | deferred | M003/S01 | none | unmapped |
| R014 | integration | deferred | M003/S03 | M003/S01, M003/S02 | unmapped |
| R015 | admin/support | deferred | M004/S02 | M004/S01 | unmapped |
| R016 | differentiator | deferred | M004/S01 | none | unmapped |
| R017 | anti-feature | out-of-scope | none | none | n/a |
| R018 | constraint | out-of-scope | none | none | n/a |

## Coverage Summary

- Active requirements: 10
- Mapped to slices: 10
- Validated: 0
- Unmapped active requirements: 0
