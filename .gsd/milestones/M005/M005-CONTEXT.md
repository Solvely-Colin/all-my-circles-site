# M005: Team collaboration and event operations — Context

**Gathered:** 2026-03-11
**Status:** Ready for planning

## Project Description

M005 extends All My Circles beyond solo use into shared workflows, stronger event-oriented operations, and broader relationship-network management. This milestone starts the path from individual memory product to collaborative product for teams, event operators, and larger organizational use cases described in the PRD's later audience expansion.

## Why This Milestone

Once the core product, monetization, and CRM integration layers are working, the next meaningful expansion is collaborative and operational scale. The PRD names sales teams, event operators, and large conference organizers as later audiences. M005 exists to translate that ambition into concrete shared workflows rather than leaving the product permanently optimized only for solo users.

## User-Visible Outcome

### When this milestone is complete, the user can:

- share selected relationship context or workflows with teammates instead of operating only alone
- work with richer event-driven relationship organization and operating views at larger scale
- manage broader relationship networks without losing the product's context-first identity

### Entry point / environment

- Entry point: authenticated workspace/team/event flows across web and selected mobile surfaces
- Environment: browser-first collaborative product runtime with backend role/access controls
- Live dependencies involved: backend auth/roles, shared data models, event operations views, workspace collaboration surfaces

## Completion Class

- Contract complete means: team-sharing and event-operations capabilities are implemented with explicit roles, shared surfaces, and verifiable behavior
- Integration complete means: shared/team state, event workflows, and existing relationship-memory features operate coherently together
- Operational complete means: access boundaries, ownership semantics, and collaborative conflict/failure visibility are inspectable

## Final Integrated Acceptance

To call this milestone complete, we must prove:

- multiple authorized users can collaborate around the same relationship/event context with clear access boundaries
- event-oriented workflows support larger real-world operating scenarios than the lightweight single-user M001 event model
- the product still preserves circles, encounters, and context-rich memory rather than collapsing into generic team CRM tables

## Risks and Unknowns

- Team semantics can destabilize data ownership and privacy assumptions built for solo use
- Event-operations scope can sprawl quickly if not sequenced into focused slices
- Shared context and collaboration demand stronger role and failure visibility patterns than earlier milestones

## Existing Codebase / Prior Art

- existing relationship-memory core model, circles, events, sync, workspace, and integration layers from M001-M004
- `PRODUCT_PRD.md` later-expansion user segments and event-oriented framing
- `.gsd/REQUIREMENTS.md` ownership for R015 and supporting requirements

> See `.gsd/DECISIONS.md` for all architectural and pattern decisions — it is an append-only register; read it during planning, append to it during execution.

## Relevant Requirements

- R015 — team sharing and analytics
- R003/R005 — preserve context-rich memory and circles while expanding to team workflows
- R014 — integrate cleanly with existing CRM pathways where relevant

## Scope

### In Scope

- first meaningful team-sharing/collaboration model
- stronger event operations and larger-scale relationship organization
- access/ownership boundaries for shared workflows

### Out of Scope / Non-Goals

- late-stage AI enrichment and analytics-heavy product intelligence beyond what sharing/operations require
- unrelated billing/platform work already owned by earlier milestones

## Technical Constraints

- Shared workflows must respect clear access boundaries and preserve source-of-truth semantics
- Event expansion should build on the existing event/context model rather than replacing it wholesale

## Integration Points

- backend roles/access control
- shared workspace/event surfaces
- existing sync/integration/entitlement systems as needed

## Open Questions

- Whether team sharing should start from circles, events, or contact workspaces as the primary collaboration object
- How deep event-operator workflows should go before analytics is layered on later
