# M003: Workspace workflows and monetization — Context

**Gathered:** 2026-03-11
**Status:** Ready for planning

## Project Description

M003 grows All My Circles from a strong mobile-first memory product with a continuity companion into a true multi-surface product with meaningful desktop workflows and monetization. This milestone introduces the web workspace capabilities called for in the PRD — bulk editing, advanced search, export, timeline/organization, and follow-up workflow depth — while also establishing the shared billing and entitlement model needed to support free and paid plans across iOS and web.

## Why This Milestone

The product's long-term viability depends on two things beyond the M002 quality foundation: users need richer desktop workflows so the web app is useful even without CRM integration, and the business needs coherent monetization so premium value can be sold without breaking the free habit loop. M003 is where the product starts to feel like a launchable business, not just a well-designed app.

## User-Visible Outcome

### When this milestone is complete, the user can:

- manage relationship-memory data from a real desktop workspace with bulk operations, export, advanced search, and stronger organization views
- use a meaningful follow-up inbox/reminder workflow tied to their remembered relationships
- see plan state and feature access enforced coherently across iPhone, web, and backend entitlements

### Entry point / environment

- Entry point: authenticated web workspace plus supporting iPhone upgrade/billing surfaces
- Environment: browser, mobile app, backend services, billing providers, and entitlement-aware product surfaces
- Live dependencies involved: backend database/auth, Stripe, StoreKit 2, entitlement store, web workspace routes, and follow-up scheduling logic

## Completion Class

- Contract complete means: the web workspace, follow-up workflow, pricing boundaries, and entitlement contracts are implemented and verifiable
- Integration complete means: billing and entitlement state propagate correctly across backend, web, and iOS, and the workspace operates on real synchronized product data
- Operational complete means: upgrades, limits, and premium-only workflows fail visibly and coherently rather than drifting across platforms

## Final Integrated Acceptance

To call this milestone complete, we must prove:

- a free user can hit the contact limit and still view existing data while correctly being blocked from creating more until upgrade
- a paid user can upgrade through a real billing path and see premium workspace/follow-up capabilities unlock coherently across web and iOS
- the web workspace can perform meaningful non-CRM desktop work such as bulk edit/export/advanced search on real synchronized data

## Risks and Unknowns

- Billing/entitlement drift across Stripe, StoreKit 2, and backend state can create serious trust and support problems
- The web workspace can easily sprawl into parity work unless the milestone stays focused on high-value desktop workflows
- Follow-up workflows must add real usefulness without dragging the product into generic CRM task-manager territory

## Existing Codebase / Prior Art

- `web-companion/` — starting point for workspace expansion
- `PRODUCT_PRD.md` — source of desktop workspace, follow-up, and monetization expectations
- `.gsd/REQUIREMENTS.md` — ownership for R009, R013, R022, and R023
- current mobile sync/account surfaces from M001/M002 — baseline for entitlement-aware UX

> See `.gsd/DECISIONS.md` for all architectural and pattern decisions — it is an append-only register; read it during planning, append to it during execution.

## Relevant Requirements

- R009 — pricing foundation with free habit loop and paid expansion
- R013 — follow-up reminders and inbox workflow
- R022 — web workspace for management, export, and bulk operations
- R023 — shared billing and entitlement model across iOS and web

## Scope

### In Scope

- web workspace growth for bulk editing, export, advanced search, and stronger management flows
- follow-up inbox/reminder workflows
- Stripe, StoreKit 2, and backend entitlement coordination
- free-tier limit behavior and paid unlock logic

### Out of Scope / Non-Goals

- HubSpot integration and conflict-resolution operations
- team sharing and analytics
- major AI enrichment expansion

## Technical Constraints

- Free-tier habit loop must remain useful even while enforcing limits
- Backend entitlement state must be authoritative across platforms
- Workspace additions should build on the existing relationship-memory model rather than invent parallel data semantics

## Integration Points

- Stripe, StoreKit 2, backend entitlements
- web workspace routes and read/write APIs
- mobile upgrade/paywall/settings flows
- follow-up scheduling and reminder state surfaces

## Open Questions

- How much reminder delivery is in-product only versus external notification channels in this milestone
- Whether export is file-based only at first or paired with richer workspace reporting views
