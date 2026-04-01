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


### R009 — Pricing foundation with free habit loop and paid expansion
- Class: launchability
- Status: active
- Description: The product supports a free tier up to 20 contacts and a paid path for unlimited contacts plus premium capabilities.
- Why it matters: Packaging affects real launch behavior, upgrade pressure, and what value is preserved for habit formation.
- Source: user
- Primary owning slice: M003/S05
- Supporting slices: M003/S01, M003/S03, M003/S04
- Validation: mapped
- Notes: S01 proved authoritative 20-contact enforcement plus seeded paid/stale entitlement behavior; real upgrade and restore completion remains for S05.


### R013 — Follow-up reminders and inbox workflow
- Class: primary-user-loop
- Status: active
- Description: Users can manage reminders and follow-up actions from a dedicated workflow that turns remembered relationships into actual follow-through.
- Why it matters: Follow-up is part of the promised long-term value and a major candidate paid differentiator.
- Source: user
- Primary owning slice: M003/S04
- Supporting slices: M003/S01, M003/S05
- Validation: mapped
- Notes: S01 established the provider-neutral premium gate and entitlement diagnostics that the paid follow-up workflow will consume later.

### R014 — HubSpot bidirectional sync and conflict resolution
- Class: integration
- Status: active
- Description: Paid users can connect HubSpot, synchronize relevant contact fields both ways, map fields, and resolve conflicts explicitly instead of suffering silent overwrites.
- Why it matters: This is a major product expansion path for CRM-heavy users while preserving All My Circles as the relationship-memory source of truth.
- Source: user
- Primary owning slice: M004/S02
- Supporting slices: M003/S03, M004/S01, M004/S03
- Validation: mapped
- Notes: HubSpot remains an integration, not the system of record.

### R015 — Team sharing and analytics
- Class: admin/support
- Status: active
- Description: Teams can share relationship context, collaborate around people/events, and analyze network activity at broader scale.
- Why it matters: This unlocks the PRD's later audience expansion beyond solo professionals.
- Source: user
- Primary owning slice: M005/S02
- Supporting slices: M005/S01, M006/S02
- Validation: mapped
- Notes: Team sharing and analytics can sequence separately inside later milestones but belong in the long-term contract now.

### R016 — AI-assisted enrichment beyond extraction
- Class: differentiator
- Status: active
- Description: The product uses broader AI enrichment to infer, summarize, or enhance relationship context beyond direct source extraction.
- Why it matters: This is a plausible later differentiator once trust, quality, and source-of-truth boundaries are established.
- Source: user
- Primary owning slice: M006/S01
- Supporting slices: M005/S01, M006/S02
- Validation: mapped
- Notes: AI should deepen memory quality without reducing user trust or control.

### R022 — Web workspace for management, export, and bulk operations
- Class: launchability
- Status: active
- Description: The web app supports meaningful desktop workflows for contact management, bulk editing, advanced search, export, timeline visibility, and organization.
- Why it matters: The PRD explicitly positions the web app as more than a CRM companion, especially for non-HubSpot users.
- Source: user
- Primary owning slice: M003/S02
- Supporting slices: M003/S01, M003/S03
- Validation: mapped
- Notes: S01 proved entitlement-aware workspace continuity, plan diagnostics, and over-limit read access; S02 now proves truthful all-contacts workspace search/filter/sort/pagination, organization summaries, and selected-person timeline/context on synchronized data; S03 still closes bulk actions and curated export.

### R023 — Shared billing and entitlement model across iOS and web
- Class: operability
- Status: active
- Description: Billing and access rules are enforced coherently across Stripe on web, StoreKit 2 on iOS, and backend entitlements.
- Why it matters: Monetization only works if plan state and feature access stay coherent across surfaces.
- Source: user
- Primary owning slice: M003/S05
- Supporting slices: M003/S01
- Validation: mapped
- Notes: S01 proved the backend-authenticated entitlement snapshot and cross-surface diagnostics; live Stripe and StoreKit reconciliation remain for S05.

## Validated

### R001 — Mobile relationship capture loop
- Class: primary-user-loop
- Status: validated
- Description: Users can quickly create or review a person record from business cards, event badges, or quick add on iPhone, attach encounter context, and save a usable contact.
- Why it matters: This is the product's front-door behavior and the fastest path to the promise that valuable connections are not lost.
- Source: user
- Primary owning slice: M001/S01
- Supporting slices: M001/S02
- Validation: validated
- Notes: S01 proved the local iPhone draft-review-save loop across all three launch capture entrypoints.

### R002 — Offline-first continuity
- Class: continuity
- Status: validated
- Description: Users can capture contacts, encounters, source assets, and circles without connectivity, keep working locally, and sync later without losing work.
- Why it matters: Offline operation is product-defining and necessary for conferences, travel, and unreliable connectivity.
- Source: user
- Primary owning slice: M001/S01
- Supporting slices: M001/S04
- Validation: validated
- Notes: M001 validated the local-first continuity boundary and seeded later sync continuity.

### R003 — Context-first relationship memory model
- Class: core-capability
- Status: validated
- Description: The system models contacts, encounters, circles, events, and source captures so that encounter context remains first-class instead of being flattened into generic contact fields.
- Why it matters: The product is differentiated by preserving why someone matters, not just how to contact them.
- Source: user
- Primary owning slice: M001/S01
- Supporting slices: M001/S02, M001/S03
- Validation: validated
- Notes: The core model is proven and becomes the platform for later enrichment, workspace, and integration work.

### R004 — Contextual recall and search
- Class: core-capability
- Status: validated
- Description: Users can find people by event, location, notes, interests, circles, tags, company, and recent encounters, with core everyday recall available in the free product.
- Why it matters: If users cannot recall who they met and why, the product fails its core promise.
- Source: user
- Primary owning slice: M001/S03
- Supporting slices: M001/S02
- Validation: validated
- Notes: M001 shipped the real recall shell with an explicit mobile UI-test caveat that M002 must retire.

### R005 — Circles as a primary organizing layer
- Class: differentiator
- Status: validated
- Description: Circles feel like a first-class way to organize people through manual and smart grouping rather than a buried metadata system.
- Why it matters: Circles are one of the top v1 success features and a key part of product differentiation.
- Source: user
- Primary owning slice: M001/S02
- Supporting slices: M001/S03
- Validation: validated
- Notes: Tags remain supporting building blocks; circles are the main user-visible grouping concept.

### R006 — Baseline account-backed sync without blocking local use
- Class: launchability
- Status: validated
- Description: Users can start locally and later create or use an account so their data is backed up and synchronized as part of the real product experience.
- Why it matters: Launch readiness requires a durable path beyond a single device while preserving low-friction local onboarding.
- Source: user
- Primary owning slice: M001/S04
- Supporting slices: M001/S01
- Validation: validated
- Notes: M001 validated the baseline account-backed sync shape; M002 later wired the real hosted adapter without changing the local-first onboarding contract.

### R007 — Meaningful web companion for M001
- Class: launchability
- Status: validated
- Description: M001 includes a secondary web companion that supports meaningful contact management and continuity with the mobile product, without replacing the iPhone-led experience.
- Why it matters: The user explicitly wants app-first with a real cross-surface companion rather than app-only scope.
- Source: user
- Primary owning slice: M001/S04
- Supporting slices: M001/S03
- Validation: validated
- Notes: Later milestones expand this companion into a broader workspace.

### R010 — Failure visibility for sync and data confidence
- Class: failure-visibility
- Status: validated
- Description: Users can see when scan confidence is imperfect, when sync needs attention, and when data conflicts require review instead of experiencing silent failure.
- Why it matters: The product relies on imperfect real-world capture and later synchronization, so failures must be visible and recoverable.
- Source: inferred
- Primary owning slice: M001/S04
- Supporting slices: M002/S02, M002/S03, M004/S02
- Validation: validated
- Notes: Draft review, sync status, imported-source diagnostics, and later conflict surfaces are part of product trust.

### R011 — Email signature ingestion
- Class: core-capability
- Status: validated
- Description: Users can paste an email signature to create or enrich a contact.
- Why it matters: It expands capture coverage for non-card workflows.
- Source: user
- Primary owning slice: M002/S02
- Supporting slices: M002/S03
- Validation: validated
- Notes: S02 proved normalization, review, persistence, and UI flow for email-signature imports.

### R012 — LinkedIn URL and phone contact import
- Class: core-capability
- Status: validated
- Description: Users can create or enrich contacts from LinkedIn URLs and device contact imports.
- Why it matters: These broaden ingestion sources and help users backfill relationship memory from existing sources.
- Source: user
- Primary owning slice: M002/S02
- Supporting slices: M002/S03
- Validation: validated
- Notes: S02 proved canonicalization/mapping, real mobile entrypoints, visible diagnostics, and saved-source continuity for both import types. S03 extended that proof through ambiguous repeat-encounter review and merged-history preservation on saved people detail.

### R019 — Production-ready backend continuity
- Class: launchability
- Status: validated
- Description: The shipped mobile and web sync experience is backed by a real hosted backend adapter and real continuity path rather than deterministic seeded stand-ins.
- Why it matters: M001 proved the seams, but launch trust requires real end-to-end wiring.
- Source: execution
- Primary owning slice: M002/S01
- Supporting slices: M002/S04
- Validation: validated
- Notes: S01 shipped the live hosted seam and S04 closed the milestone with green hosted mobile/web/smoke continuity proof through `scripts/verify-s01-live-continuity.sh` and `scripts/verify-m002-assembled.sh`.

### R020 — Stable full-surface verification for capture, recall, and sync
- Class: quality-attribute
- Status: validated
- Description: Full-scheme and targeted mobile UI verification execute the intended tests reliably, and the known red UI regressions are resolved.
- Why it matters: Future milestones need trustworthy UI proof instead of caveated selectors and partially red full-suite runs.
- Source: execution
- Primary owning slice: M002/S01
- Supporting slices: M002/S04
- Validation: validated
- Notes: S04 replaced the false-green selector caveat with authoritative executed-test wrappers that run real capture relaunch, recall/detail, and sync attention phases and fail on `Executed 0 tests`.

### R008 — Conservative repeat-encounter matching
- Class: quality-attribute
- Status: validated
- Description: When a user meets the same person again, the system only auto-merges at high confidence and otherwise asks the user to confirm while preserving encounter history.
- Why it matters: Relationship memory is damaged by silent incorrect merges more than by occasional duplicate review.
- Source: user
- Primary owning slice: M002/S03
- Supporting slices: M002/S02
- Validation: validated
- Notes: S03 proved store-owned candidate ranking, explicit merge-vs-keep-separate review decisions, ambiguous finalize blocking, and append-only merged encounter/source history.

### R024 — Bento-guided premium UI refresh for M002 surfaces
- Class: differentiator
- Status: validated
- Description: M002 applies the root Bento design direction to the mobile and relevant web surfaces it touches so the product feels premium, calm, and intentional rather than generic.
- Why it matters: The user explicitly wants the Bento style guide used for the upcoming milestone work, and the visual system affects perceived quality and product identity.
- Source: user
- Primary owning slice: M002/S04
- Supporting slices: M002/S02, M002/S03
- Validation: validated
- Notes: S04 shipped shared Bento mobile/web styling seams, passed the premium shell/detail contract tests, and verified the refreshed local companion routes in-browser.

### R021 — Higher-quality capture review, enrichment, and draft confidence handling
- Class: core-capability
- Status: validated
- Description: Users get better extraction quality, clearer review flows, stronger draft diagnostics, and smarter enrichment so imperfect real-world inputs are faster to save correctly.
- Why it matters: Capture quality is one of the top success features and determines whether the product feels magical or tedious.
- Source: user
- Primary owning slice: M002/S03
- Supporting slices: M002/S02, M002/S04
- Validation: validated
- Notes: S03 proved separate import-vs-match trust presentation, persisted draft match diagnostics, explicit ambiguous-review controls, and richer saved-memory source/merge detail after finalize.

## Deferred

### R025 — QR code capture
- Class: core-capability
- Status: deferred
- Description: Users can capture relationship data from QR codes if that input becomes strategically important later.
- Why it matters: The PRD leaves this as a possible later addition without making it part of the current planned sequence.
- Source: user
- Primary owning slice: none
- Supporting slices: none
- Validation: unmapped
- Notes: Deferred unless explicitly promoted into scope.

### R026 — Exact production pricing optimization
- Class: operability
- Status: deferred
- Description: The product has finalized discount structure and pricing optimization such as the exact yearly discount percentage.
- Why it matters: Pricing details matter commercially but do not need to block milestone planning.
- Source: user
- Primary owning slice: none
- Supporting slices: none
- Validation: unmapped
- Notes: The PRD lists this as a later refinement question, not a planning blocker.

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
- Notes: Backend/Postgres remains the system of record.

### R018 — Scope reduction to a minimal-only product
- Class: anti-feature
- Status: out-of-scope
- Description: The roadmap will not artificially shrink the PRD vision into an MVP that cuts intended long-term capabilities such as workspace workflows, integrations, team features, or analytics.
- Why it matters: The user explicitly asked for the big PRD to be sequenced into milestones rather than reduced.
- Source: user
- Primary owning slice: none
- Supporting slices: none
- Validation: n/a
- Notes: Sequencing is the strategy; scope removal is not.

## Traceability

| ID | Class | Status | Primary owner | Supporting | Proof |
|---|---|---|---|---|---|
| R001 | primary-user-loop | validated | M001/S01 | M001/S02 | validated |
| R002 | continuity | validated | M001/S01 | M001/S04 | validated |
| R003 | core-capability | validated | M001/S01 | M001/S02, M001/S03 | validated |
| R004 | core-capability | validated | M001/S03 | M001/S02 | validated |
| R005 | differentiator | validated | M001/S02 | M001/S03 | validated |
| R006 | launchability | validated | M001/S04 | M001/S01 | validated |
| R007 | launchability | validated | M001/S04 | M001/S03 | validated |
| R008 | quality-attribute | validated | M002/S03 | M002/S02 | validated |
| R009 | launchability | active | M003/S05 | M003/S01, M003/S03, M003/S04 | mapped |
| R010 | failure-visibility | validated | M001/S04 | M002/S02, M002/S03, M004/S02 | validated |
| R011 | core-capability | validated | M002/S02 | M002/S03 | validated |
| R012 | core-capability | validated | M002/S02 | M002/S03 | validated |
| R013 | primary-user-loop | active | M003/S04 | M003/S01, M003/S05 | mapped |
| R014 | integration | active | M004/S02 | M003/S03, M004/S01, M004/S03 | mapped |
| R015 | admin/support | active | M005/S02 | M005/S01, M006/S02 | mapped |
| R016 | differentiator | active | M006/S01 | M005/S01, M006/S02 | mapped |
| R017 | anti-feature | out-of-scope | none | none | n/a |
| R018 | anti-feature | out-of-scope | none | none | n/a |
| R019 | launchability | validated | M002/S01 | M002/S04 | validated |
| R020 | quality-attribute | validated | M002/S01 | M002/S04 | validated |
| R021 | core-capability | validated | M002/S03 | M002/S02, M002/S04 | validated |
| R022 | launchability | active | M003/S02 | M003/S01, M003/S03 | mapped |
| R023 | operability | active | M003/S05 | M003/S01 | mapped |
| R024 | differentiator | validated | M002/S04 | M002/S02, M002/S03 | validated |
| R025 | core-capability | deferred | none | none | unmapped |
| R026 | operability | deferred | none | none | unmapped |

## Coverage Summary

- Active requirements: 7
- Mapped to slices: 7
- Validated: 15
- Unmapped active requirements: 0
