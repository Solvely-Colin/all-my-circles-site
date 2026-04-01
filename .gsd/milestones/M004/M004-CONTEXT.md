# M004: CRM integration and conflict-aware operations — Context

**Gathered:** 2026-03-11
**Status:** Ready for planning

## Project Description

M004 introduces paid CRM integration with HubSpot while preserving All My Circles as the relationship-memory system of record. This milestone covers bidirectional sync of relevant contact data, field mapping, webhook/job-backed synchronization, conflict detection, and explicit conflict-resolution workflows surfaced to the user.

## Why This Milestone

The PRD positions HubSpot as a meaningful paid integration for users who need CRM workflows, but explicitly rejects becoming a sync pipe. That means integration is not just a transport task: the milestone must prove that external CRM connectivity can coexist with circles, encounter history, context-rich memory, and explicit conflict handling without collapsing the product's identity.

## User-Visible Outcome

### When this milestone is complete, the user can:

- connect HubSpot as a paid integration and keep relevant contact fields synchronized in both directions
- see mapping, sync, and conflict state clearly inside the product and resolve ambiguous conflicts without silent overwrites
- keep using All My Circles as the primary relationship-memory layer even when CRM sync is active

### Entry point / environment

- Entry point: authenticated settings/integrations flows, sync/conflict surfaces, and contact detail/workspace routes
- Environment: browser, backend jobs/webhooks, and entitlement-aware product runtime
- Live dependencies involved: HubSpot OAuth, HubSpot APIs/webhooks, backend jobs, database sync state, entitlement checks

## Completion Class

- Contract complete means: field mapping, bidirectional sync contracts, conflict state, and resolution flows are implemented and verifiable
- Integration complete means: live HubSpot OAuth, webhook/job handling, and data round-trips work against a real HubSpot account/environment
- Operational complete means: sync drift, conflict load, and partial failures are diagnosable and recoverable by both users and future agents

## Final Integrated Acceptance

To call this milestone complete, we must prove:

- a paid user can connect HubSpot, sync relevant contact fields both ways, and see the expected updates on both sides
- ambiguous conflicting data does not get silently overwritten and instead appears in a visible resolution flow plus notifications/inbox surfaces
- relationship-memory-only constructs such as circles and encounter context continue to exist meaningfully even while HubSpot integration is active

## Risks and Unknowns

- External API and webhook behavior may pressure the local source-of-truth design in subtle ways
- Conflict resolution UX can become confusing if the product does not clearly separate CRM fields from relationship-memory-only context
- Field mapping scope can expand quickly if not sequenced deliberately

## Existing Codebase / Prior Art

- `PRODUCT_PRD.md` — source of HubSpot positioning, sync rules, and conflict-handling expectations
- prior sync/account/billing foundations from M001-M003
- `.gsd/REQUIREMENTS.md` — ownership for R014 and supporting failure-visibility expectations

> See `.gsd/DECISIONS.md` for all architectural and pattern decisions — it is an append-only register; read it during planning, append to it during execution.

## Relevant Requirements

- R014 — HubSpot bidirectional sync and conflict resolution
- R010 — preserve visible failure/conflict state as integrations deepen
- R023 — entitlement-aware premium access for paid integrations

## Scope

### In Scope

- HubSpot OAuth and connection management
- bidirectional sync for selected relevant fields
- mapping and conflict-resolution workflows
- webhook/job-based sync operations and visibility surfaces

### Out of Scope / Non-Goals

- making HubSpot the source of truth
- team-sharing/analytics expansion beyond what integration itself requires
- unrelated new capture-source expansion

## Technical Constraints

- Backend/Postgres remains the source of truth
- ambiguous conflicts must remain visible and user-resolved
- integration must fit the existing relationship-memory model instead of flattening it

## Integration Points

- HubSpot OAuth, APIs, and webhooks
- backend jobs and sync metadata
- web/mobile settings and conflict-resolution surfaces
- entitlement enforcement from M003

## Open Questions

- Which candidate fields belong in first-pass bidirectional sync versus later expansion
- How much mapping flexibility is needed at initial release versus defaults-only configuration
