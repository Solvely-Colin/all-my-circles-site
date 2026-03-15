# M003: Workspace workflows and monetization

**Vision:** Turn All My Circles into a real multi-surface product by expanding the web companion into a meaningful desktop workspace, introducing relationship-aware follow-up workflows, and making paid access real through one authoritative entitlement model across backend, web, and iOS.

## Success Criteria

- A free user can browse, search, and manage existing relationship-memory data across web and iPhone, but once they reach 20 contacts any net-new save is blocked at the authoritative finalize/save boundary with clear plan status and upgrade messaging.
- A paid user can complete a real upgrade or restore path and see premium workspace and follow-up capabilities unlock coherently across backend, web, and iOS without manual reconciliation.
- The web workspace operates on all synchronized contacts rather than recent-only snapshots and supports advanced search, timeline visibility, bulk updates, and curated CSV export on real product data.
- A user can create, review, snooze, and complete relationship-linked follow-ups from a dedicated inbox workflow that stays tied to contacts and encounter context rather than becoming a generic task manager.

## Key Risks / Unknowns

- Entitlement drift across backend state, Stripe, StoreKit 2, iOS UI, and web UI could create false locks or false unlocks.
- The current workspace data/runtime seams are still recent-centric and thin; advanced search, bulk edit, and export will be fake unless they move onto a broader backend query contract.
- Follow-up scope can sprawl into a generic task product or external notification program unless the slice stays attached to the relationship model.
- The repo does not yet represent the identity/reconciliation path between app user, Stripe customer, StoreKit `appAccountToken`, and backend entitlement ownership.

## Proof Strategy

- Entitlement drift risk → retire in S01 by proving a backend-authenticated entitlement snapshot, save-time over-limit enforcement, and visible plan diagnostics on both iOS and web for free-at-limit, paid, and stale states.
- Recent-only workspace risk → retire in S02 by proving all-contacts workspace queries, advanced search, and timeline views operate on synchronized backend data rather than client filtering over `recentPeople`.
- Desktop-workflow value risk → retire in S03 by proving paid users can bulk edit real records and export a curated CSV from the live workspace boundary while free users receive coherent upgrade gating.
- Follow-up scope risk → retire in S04 by proving reminders are created, queried, and completed through contact-linked inbox flows on real product data with in-product workflow first.
- Provider reconciliation risk → retire in S05 by proving Stripe Checkout/Billing Portal and StoreKit 2 purchase/restore feed one backend entitlement snapshot and unlock premium workspace/follow-up behavior across web and iOS in the assembled product.

## Verification Classes

- Contract verification: xcodebuild unit/UI tests for store entitlement gates, paywall/plan-state UI, reminder models/view models, and StoreKit client wiring; Node/web tests for entitlement snapshot/render contracts, workspace query/render contracts, bulk/export routes, follow-up inbox routes, and billing normalization/webhook handling; schema and CSV artifact checks.
- Integration verification: backend-authenticated entitlement refresh, all-contacts workspace queries against synchronized data, real CSV export download, Stripe webhook-driven plan transitions, StoreKit purchase/restore/reconciliation, and cross-surface unlock after refresh.
- Operational verification: over-limit create attempts preserve drafts and existing browse/search flows, stale entitlement attention states remain visible, restore/refresh actions recover from drift, webhook retries/reconciliation are inspectable, and named wrapper scripts fail on zero-executed mobile/web phases.
- UAT / human verification: desktop workspace usefulness, clarity of limit/upgrade messaging, premium unlock coherence across surfaces, and reminder inbox usefulness relative to relationship context.

## Milestone Definition of Done

This milestone is complete only when all are true:

- all slice deliverables are complete
- backend entitlement state is the authoritative plan/access contract for the product, with Stripe and StoreKit feeding that normalized snapshot rather than bypassing it
- the web workspace performs meaningful desktop work on real synchronized data, including advanced search, bulk edit, export, and timeline/organization views
- free-tier enforcement blocks only net-new creation over the 20-contact limit while preserving browse/search/view access to existing relationship memory
- real upgrade or restore entrypoints exist and are exercised through the shipped web and iOS surfaces
- final integrated acceptance scenarios pass against live behavior across backend, web, billing providers, and iOS rather than only fixtures or seeded stand-ins

## Requirement Coverage

- Covers: R009, R013, R022, R023
- Partially covers: R010
- Leaves for later: R014, R015, R016, R025, R026
- Orphan risks: none
- Slice ownership:
  - R022 → S02 primary; supporting S03, S05
  - R013 → S04 primary; supporting S01, S05
  - R009 → S05 primary; supporting S01, S03, S04
  - R023 → S05 primary; supporting S01
  - R010 → supported by S01 and S05 through entitlement diagnostics and reconciliation visibility

## Slices

- [x] **S01: Authoritative entitlement contract and free-tier limit enforcement** `risk:high` `depends:[]`
  > After this: seeded free-at-limit and paid accounts can browse/search existing data on web and iOS, while net-new saves enforce the 20-contact cap at the authoritative store boundary with visible plan diagnostics and upgrade entrypoints.
- [x] **S02: All-contacts workspace search, organization, and timeline** `risk:high` `depends:[S01]`
  > After this: the web workspace runs on all synchronized relationship-memory data and can show advanced search, filters, and timeline/organization views instead of recent-only snapshots.
- [ ] **S03: Bulk edit, CSV export, and premium workspace actions** `risk:medium` `depends:[S01,S02]`
  > After this: a paid workspace user can select real contacts, apply supported bulk updates, and export a curated CSV, while free users see coherent upgrade gating instead of silent no-ops.
- [ ] **S04: Relationship-linked follow-up inbox** `risk:medium` `depends:[S01,S02]`
  > After this: a paid user can create reminders tied to contacts and encounters, work a due/upcoming inbox, and complete or snooze follow-ups on real synchronized product data.
- [ ] **S05: Stripe + StoreKit entitlement ingestion and assembled launch proof** `risk:medium` `depends:[S01,S02,S03,S04]`
  > After this: real upgrade and restore paths unlock premium workspace and follow-up capabilities coherently across backend, web, and iOS, and the milestone is proven end-to-end in a live environment.

## Boundary Map

### S01 → S02

Produces:
- provider-neutral entitlement snapshot contract with `planTier`, `contactLimit`, `contactCount`, `isOverLimit`, `featureFlags`, `attentionCode`, `authority`, `refreshedAt`, and per-provider status fields
- authoritative `RelationshipMemoryStore.finalizeDraft` invariant that blocks only net-new contacts over limit and still permits merge/update paths
- mobile/web plan-status surfaces and refresh actions that downstream workspace flows can reuse for gating and diagnostics

Consumes:
- M002 relationship-memory finalize/save boundary
- M002 sync-status diagnostic pattern on iOS and web

### S01 → S03

Produces:
- feature-access decision contract for premium workspace actions such as `canBulkEdit`, `canExport`, `upgradeCta`, and stable blocking reasons
- seeded entitlement scenarios for free-at-limit, paid, stale, and reconciliation-needed states

Consumes:
- M002 continuity auth/session seams and saved-people read surfaces

### S02 → S03

Produces:
- backend workspace query/read-model over all contacts with search, filter, sort, pagination, and person-timeline projection
- stable result-row identity and selection contract that bulk actions can target without inventing a second web-only data model
- web workspace organization views that expose circles, company/context, recent encounter metadata, and timeline detail on synchronized data

Consumes from S01:
- entitlement snapshot and plan-status gating surface

### S02 → S04

Produces:
- all-contacts person detail and timeline hooks that can display reminder context next to encounter history
- query/filter surfaces that follow-up inbox views can reuse for linked contact context and due-state navigation

Consumes from S01:
- authenticated-user and entitlement snapshot contract

### S03 → S05

Produces:
- paid-only workspace action contracts for bulk edit and CSV export, including curated export columns and stable blocking/upgrade entrypoints
- workspace proof surfaces that can be re-run after live billing upgrades

Consumes from S01:
- entitlement gate, diagnostics, and plan refresh actions

Consumes from S02:
- all-contacts workspace query and selection contracts

### S04 → S05

Produces:
- reminder record shape with linked `contactId`, optional `encounterId`, `dueAt`, `status`, `completedAt`, `snoozedUntil`, and note/context fields
- inbox queries and mutations for due, upcoming, completed, snooze, and complete flows tied to relationship context
- follow-up upgrade entrypoints and entitlement-aware gating surfaces

Consumes from S01:
- premium entitlement decisions and attention codes

Consumes from S02:
- workspace person/timeline context and all-contacts query boundary

### S01,S02,S03,S04 → S05

Produces:
- Stripe webhook and StoreKit reconciliation endpoints/jobs that normalize provider events into the backend entitlement snapshot
- real web checkout/portal and iOS purchase/restore entrypoints wired to the same account/entitlement ownership model
- final verification scripts for free-at-limit enforcement, web/iOS upgrade or restore, cross-surface unlock, workspace bulk/export, and follow-up inbox behavior
- milestone-close evidence that workspace workflows, follow-up, and monetization operate as one coherent product across backend, web, and iOS

Consumes from S01:
- authoritative entitlement snapshot and save-time limit invariant

Consumes from S02:
- all-contacts workspace query/timeline contract

Consumes from S03:
- premium workspace actions and curated CSV export contract

Consumes from S04:
- relationship-linked follow-up inbox and reminder state contract
