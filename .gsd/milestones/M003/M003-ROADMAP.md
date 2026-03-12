# M003: Workspace workflows and monetization

**Vision:** Turn All My Circles into a real multi-surface product by shipping a desktop-grade web workspace, relationship-aware follow-up workflows, and backend-authoritative monetization that unlocks paid value coherently across web and iPhone without breaking the free habit loop.

## Success Criteria

- A free user can view and search existing relationship-memory data, but when they reach 20 contacts the product visibly blocks additional contact creation while explaining the limit and preserving access to existing contacts.
- A paid user can complete a real upgrade path, have the backend record authoritative entitlement state, and see premium workspace and follow-up capabilities unlock coherently across web and iOS.
- The web workspace supports meaningful non-CRM desktop work on synchronized product data, including advanced search/filtering, bulk organization actions, timeline-aware person management, and export.
- Follow-up stops being implicit memory work and becomes a real relationship workflow: the user can review due follow-ups, schedule or update them from relationship context, and act from a dedicated inbox without the product turning into a generic task manager.
- Billing, entitlement refresh, and premium gate failures are visible and diagnosable across backend, web, and iOS rather than degrading into silent drift.

## Key Risks / Unknowns

- Entitlement drift across Stripe, StoreKit 2, and backend state — this is the highest launch-risk path because trust breaks if different surfaces disagree about plan access or limits.
- Free-tier limit enforcement can easily damage the habit loop — the milestone must block new creation without hiding existing data or crippling the already-free recall/search contract.
- Workspace scope can sprawl into parity work — without disciplined slicing, bulk editing/export/search could become a broad admin rebuild instead of a focused high-value desktop workflow.
- Follow-up can drift into a generic CRM task system — reminders must stay anchored to contacts, encounters, circles, and recall context.

## Proof Strategy

- Entitlement drift across Stripe, StoreKit 2, and backend state → retire in S01 by proving a real backend-authenticated entitlement snapshot, visible over-limit blocking, and coherent premium gate surfaces on web and iOS before purchase-provider-specific launch paths are added.
- Free-tier limit enforcement can easily damage the habit loop → retire in S01 by proving a real free user can still browse/search existing data while blocked from creating the 21st contact with explicit explanation and preserved diagnostics.
- Follow-up can drift into a generic CRM task system → retire in S02 by proving a relationship-aware inbox and reminder flow built on existing people/timeline semantics, not a standalone tasks subsystem.
- Workspace scope can sprawl into parity work → retire in S03 by proving a narrow but real desktop workspace set: advanced search, bulk organization actions, and trustworthy CSV/JSON export on synchronized data.
- Final multi-runtime assembly can still fail even if slices are green in isolation → retire in S04 by proving real upgrade, entitlement propagation, over-limit gating, and premium workflow unlock behavior end-to-end across backend, web, and iOS entrypoints.

## Verification Classes

- Contract verification: backend entitlement/limit/export/reminder tests, shared type and payload validation, web data-contract tests, mobile view-model/store tests, and targeted shell verifiers for entitlement and workspace flows.
- Integration verification: real backend-authenticated web workspace reads/writes, real entitlement refresh against backend state, real Stripe web path, real StoreKit test path, and synchronized premium-gate behavior across web and iOS.
- Operational verification: webhook or purchase-event reconciliation, stale-entitlement attention states, limit-enforcement visibility, and restart/reload-safe entitlement snapshot behavior across app and web sessions.
- UAT / human verification: browser verification of workspace and upgrade surfaces, and truthful iOS/manual or executed StoreKit-path verification where direct automation coverage remains limited.

## Milestone Definition of Done

This milestone is complete only when all are true:

- All slices below are complete with their stated demo outcomes, including visible product surfaces rather than backend-only plumbing.
- Backend entitlement truth, follow-up workflow, and workspace operations are wired together rather than existing as disconnected verticals.
- The real user entrypoints exist and are exercised: authenticated web workspace, iPhone entitlement-aware upgrade/paywall surfaces, and backend-authenticated entitlement propagation.
- Success criteria are re-checked against live behavior, not only fixtures, isolated tests, or mocked billing states.
- Final integrated acceptance scenarios pass: over-limit free use remains useful, paid upgrade unlocks premium behavior coherently, and the web workspace performs real synchronized desktop management work.

## Requirement Coverage

- Covers: R009, R013, R022, R023
- Partially covers: R020 (only insofar as M003 proof must remain truthful on mobile/web verification surfaces; this roadmap does not claim to retire the pre-existing mobile proof caveat unless direct execution does so during slice work)
- Leaves for later: R014, R015, R016, R025, R026
- Orphan risks: none for M003-active requirements; reminder delivery channel breadth and final export scope remain planning-time open edges to resolve inside slice execution without changing the requirement contract

## Slices

- [ ] **S01: Entitlement truth and over-limit access contract** `risk:high` `depends:[]`
  > After this: a signed-in free user can hit the 20-contact limit, keep browsing/searching existing data, and see explicit blocked-create plus plan-status surfaces on web and iOS backed by one backend entitlement snapshot.
- [ ] **S02: Relationship-aware follow-up inbox and premium gates** `risk:high` `depends:[S01]`
  > After this: a paid-entitled user can schedule, review, and manage follow-ups from real relationship context through a dedicated inbox on web and entitlement-aware entry points on iPhone, with visible attention state when entitlement or reminder refresh is stale.
- [ ] **S03: Desktop workspace bulk actions, advanced search, and export** `risk:medium` `depends:[S01,S02]`
  > After this: the web workspace supports advanced filtering, bulk organization changes, timeline-aware management views, and CSV/JSON export on synchronized data, with premium-only actions gated by the same backend entitlement contract.
- [ ] **S04: Real billing paths and assembled cross-surface unlock proof** `risk:high` `depends:[S01,S02,S03]`
  > After this: real Stripe and StoreKit purchase flows feed the backend entitlement store, premium capabilities unlock coherently across web and iOS, and the assembled over-limit, upgrade, and workspace/follow-up acceptance paths are executed end-to-end.

## Boundary Map

### S01 → S02

Produces:
- Backend-authoritative entitlement snapshot contract with plan tier, source-of-truth state, limit counters, refresh metadata, and stable attention/error codes
- Enforced contact-limit invariant for create/finalize paths that preserves read/search access to existing contacts while over limit
- Shared entitlement-aware gate model consumable by web workspace routes and iOS paywall/settings surfaces
- Visible plan-status / entitlement-diagnostics surface patterned after existing sync-status observability

Consumes:
- Existing `RelationshipMemoryStore` create/finalize seams
- Existing web live snapshot and structured error patterns
- Existing mobile and web Bento UI vocabulary for premium/status surfaces

### S01 → S03

Produces:
- Stable workspace entitlement checks for premium-only search depth, bulk actions, export, and follow-up entry points
- Authoritative over-limit semantics for what free users may still view/search/export versus what requires upgrade
- Backend and snapshot fields needed to show counts, plan state, and blocked actions in workspace routes

Consumes:
- Existing people/circles/detail read-model seams and live web snapshot transport

### S02 → S03

Produces:
- Follow-up record shape tied to contacts/encounters/circles rather than standalone generic tasks
- Inbox/query projections and timeline-visible reminder metadata reusable inside people/detail/workspace views
- Premium follow-up access rules and stale-reminder attention states aligned with S01 entitlement diagnostics

Consumes:
- S01 entitlement snapshot and gate model
- Existing relationship-memory and people-organization query seams

### S03 → S04

Produces:
- Real web workspace management surfaces whose premium gates and exports can be exercised after upgrade
- Export contract (at minimum CSV/JSON) and bulk-action semantics on synchronized product data
- Advanced search/filter behavior built on the existing recall/search model rather than web-only semantics

Consumes:
- S01 entitlement truth and S02 follow-up/inbox projections

### S04 → Milestone Closeout

Produces:
- Verified Stripe checkout/portal and StoreKit purchase-entry paths feeding one backend entitlement source
- End-to-end acceptance proof for free-tier limit blocking, paid upgrade propagation, and premium workspace/follow-up unlock behavior across web and iOS
- Final truthful operational diagnostics for stale entitlement, reconciliation lag, and premium gate mismatch scenarios

Consumes:
- S01 entitlement contract
- S02 follow-up premium workflows
- S03 workspace operations and export surfaces
