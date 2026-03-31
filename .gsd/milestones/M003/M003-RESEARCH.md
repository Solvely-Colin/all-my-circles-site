# M003 — Research

**Date:** 2026-03-14

## Summary

M003 should start by locking the **authoritative contracts** that the current codebase is missing, not by jumping straight into checkout UI or a larger web shell. The existing repo already has strong reusable seams: `RelationshipMemoryStore` owns authoritative save/finalize behavior, `CaptureFlowViewModel` funnels every create/import path through that store boundary, `SyncStatusViewModel` / `SyncStatusView` already show the preferred “premium but explicit” diagnostics pattern, and the web companion already has a server-side read-model seam in `web-companion/lib/data/people.ts` plus a live continuity seam in `web-companion/lib/data/live-people.ts`. The best first proof is therefore: **backend-authenticated entitlement snapshot + save-time free-tier enforcement + visible plan diagnostics on iOS and web**.

The biggest surprise is that the current “workspace” is still much thinner than the Bento shell makes it look. The web companion is an authored App Router shape, but the executable runtime is still plain Node (`web-companion/server.mjs`) with duplicated `.js` companions because the current harness does not run `.tsx` directly. More importantly, the live web path is still **recent-people-centric** and not truly workspace-grade: `searchLivePeople()` only searches `snapshot.recentPeople`, the default pages use hardcoded sessions, and the live auth seam currently sends `Authorization: Bearer <userId>` instead of using a real continuity bearer token. On mobile, `PeopleOrganizationViewModel.refresh()` only loads `fetchRecentContacts(limit: 20)`, which matches the free-plan cap by coincidence and is far too narrow for paid bulk management/export workflows.

Primary recommendation: sequence M003 as **(1) entitlement contract and over-limit proof, (2) workspace data/query contract expansion, (3) follow-up workflow on the existing relationship model, (4) real Stripe + StoreKit provider ingestion into the backend entitlement store**. Do not lead with Stripe Checkout or StoreKit screens. If the backend entitlement/user/account mapping is not authoritative first, M003 will produce attractive but operationally false progress.

## Recommendation

1. **Prove the entitlement contract first.**
   - Add a backend entitlement snapshot that is provider-neutral.
   - Make the backend snapshot authoritative for plan tier, usage, refresh state, and attention/failure codes.
   - Enforce the free 20-contact cap at the store-owned finalize/save boundary, not in views.
   - Mirror the existing sync diagnostics pattern for plan state on iOS and web.

2. **Upgrade the workspace data contract before building bulk/export/search UI.**
   - The current web/mobile organization layers are optimized for recent people, not all-contacts desktop workflows.
   - Add an all-contacts query/search/sort/filter/export boundary over the existing relationship-memory model.
   - Keep this model relationship-first; do not invent a parallel “CRM table” model for web.

3. **Build follow-up on top of relationship memory, not as a generic task manager.**
   - Reminders should attach to `Contact` and encounter context.
   - Inbox state, due-state queries, and reminder completion should stay tied to the relationship model.
   - Delivery-channel expansion should remain optional unless explicitly promoted into scope.

4. **Integrate Stripe Checkout/Portal and StoreKit 2 only after the entitlement store exists.**
   - Stripe and StoreKit should feed the backend entitlement snapshot.
   - iOS and web UI should read the normalized snapshot, not raw provider state.
   - Plan restore/refresh/reconciliation must be part of the contract, not a later support fix.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Web subscription purchase and billing management | Stripe Checkout + Billing Portal + subscription webhooks | Stripe already handles hosted checkout, customer self-serve billing changes, and lifecycle events like `checkout.session.completed` and `customer.subscription.updated`; hand-rolling this would create avoidable billing-state drift. |
| iOS purchase state, restore, and ongoing entitlement updates | StoreKit 2 `Transaction.currentEntitlements` + `Transaction.updates` + `appAccountToken` | This is the platform-native path for current access, out-of-app renewals, restore behavior, and account linkage back to your backend user. |
| Entitlement/failure visibility UI | Existing sync-status pattern (`SyncStatusViewModel`, `SyncStatusView`, web `syncPanel`) | The repo already has a strong premium diagnostic surface. Mirror it instead of inventing a second “status card” pattern for plans. |
| Advanced workspace search over real synchronized data | Backend Postgres query/search endpoint over the existing relationship model | Current live search only inspects `recentPeople`; advanced search, export, and bulk actions need a broader backend query contract, not a bigger client filter. |
| First export surface | File-based CSV export | CSV is a standard, low-risk first export target for desktop workflows and avoids building a premature reporting subsystem. |

## Existing Code and Patterns

### Reuse directly

- `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` — authoritative local persistence boundary for drafts, finalize/save, merge decisions, recall queries, circle membership, encounter history, and sync queue state. This is the right place for free-tier contact-limit enforcement because every create/import path already converges here.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — every create/import path (`startQuickAdd`, scan imports, email signature, LinkedIn URL, phone contact) funnels into `store.finalizeDraft`. Any plan gate that lives here instead of the store will be bypassable.
- `AllMyCircles/Features/Capture/Domain/DraftFinalizeValidator.swift` — good example of semantic validation vs operational failures. Use a separate entitlement/store failure for contact-limit blocking instead of pretending plan state is a draft-shape validation issue.
- `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` and `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` — the strongest existing pattern for visible operational state, attention codes, refresh actions, and “local data stays safe” messaging.
- `web-companion/lib/data/people.ts` — current server-side read-model boundary for recent people, circles, detail, recall, and sync panel. Extend this seam for workspace queries instead of pushing data logic into page files.
- `web-companion/src/support/renderPeopleSyncCompanion.ts` — useful proof seam for page-contract tests without coupling directly to route rendering.
- `AllMyCircles/Design/BentoTheme.swift` and `web-companion/app/globals.css` — authoritative visual system for touched M003 surfaces.
- `AllMyCircles/App/UITestSeeder.swift` — existing seeded-scenario pattern for truthful UI proof. Reuse it for free-at-limit, paid, stale entitlement, and follow-up states.
- `scripts/verify-m002-mobile-surfaces.sh`, `scripts/verify-m002-assembled.sh`, and `scripts/verify-s01-live-continuity.sh` — wrapper-first proof pattern that avoids false-green `Executed 0 tests` runs.

### Constraints hiding in current code

- `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` — `refresh()` currently calls `fetchRecentContacts(limit: 20)`. That is fine for mobile recency, but it is not a real workspace query model for paid desktop bulk/export workflows.
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — `savedContacts` is also recent-only (`limit: 50`), reinforcing that current surfaces are optimized for light memory browsing, not full management.
- `web-companion/lib/data/live-people.ts` — live search only maps over `snapshot.recentPeople`; “advanced search” will stay fake unless the backend snapshot/query contract expands beyond recents.
- `web-companion/lib/data/live-people.ts` — live HTTP auth currently sends `Authorization: Bearer ${input.session.userId}` and ignores `continuityBearerToken`. That asymmetry with mobile is a real drift risk for shared billing/entitlements.
- `web-companion/app/(app)/people/page.tsx` / `circles/page.tsx` / `[id]/page.tsx` — authored App Router structure exists, but executable runtime still depends on parallel `.js` files.
- `web-companion/scripts/run-tests.mjs` and `web-companion/package.json` — current web harness runs Node test files directly and rewrites `.contract.tsx` / `.integration.tsx` expectations onto `.test.js` files. Do not assume a full Next.js runtime/toolchain is already present.
- `web-companion/server.mjs` — actual local runtime is a plain Node server with hardcoded session + seed defaults, not a real authenticated web app runtime.
- `AllMyCircles/Features/Sync/Services/LiveSyncBackendClient.swift` + `SyncCoordinator.swift` — live sync currently only exercises contact/source-capture upload semantics. M003 workspace proof over “real synchronized data” will need backend coverage broader than the current narrow live contract.
- `backend/schema/sync-schema.sql` — backend schema is Postgres-first and sync-focused today. There are no billing, entitlement, reminder, inbox, or export tables/views yet.
- `project.yml` — Swift sources are project-generated; new models/tests/features should follow the existing generated-project discipline.

### Likely extension points for M003

- Add a new backend entitlement snapshot/view and mirror it into:
  - mobile runtime/bootstrap near `AppLaunchConfiguration.swift` and `AllMyCirclesApp.swift`
  - mobile status surfaces beside `SyncStatusViewModel.swift`
  - web data seam beside `web-companion/lib/data/people.ts`
- Add a workspace-oriented query boundary instead of stretching `PeopleOrganizationViewModel` further.
- Add a reminder/follow-up model linked to `Contact` / `Encounter`, not a standalone generic task subsystem.

## Constraints

- **The current web companion is not a full Next.js runtime yet.** Authored `.tsx` files exist, but the runnable truth is still Node + `.js` companions.
- **Workspace reads are recent-centric.** Both mobile and live web code are tuned for recency snapshots rather than full-table management.
- **Advanced search is not real on the live path yet.** `searchLivePeople()` only searches `recentPeople` in the fetched snapshot.
- **Live auth seams are asymmetric.** Mobile has a hosted bearer-token seam; web still authenticates live continuity with a user ID placeholder.
- **Sync breadth is narrower than the schema suggests.** The backend schema models circles, events, encounters, and source captures, but the current live sync runtime is much closer to “contacts + source captures” than “full workspace data.”
- **UI proof must stay wrapper-first.** The repo already has evidence that raw selector-based `xcodebuild -only-testing` can false-green with `Executed 0 tests`.
- **SwiftData model changes should stay additive unless proven otherwise.** The store constructs an explicit schema list in `RelationshipMemoryStore`; new follow-up/entitlement local models should be introduced carefully.

## Common Pitfalls

- **Putting plan gating in buttons or view-local disables only** — enforce the free-tier cap at `RelationshipMemoryStore.finalizeDraft` / save time so quick add, imports, review flows, and future web actions cannot bypass it.
- **Treating Stripe or StoreKit as the entitlement source of truth** — both providers should feed one backend entitlement snapshot; iOS and web should render the normalized backend view.
- **Blocking merge-into-existing when the free user is at the cap** — the cap should block only net-new contacts. Merging a new capture into an existing person should remain allowed.
- **Building workspace features on top of recent-only snapshots** — bulk edit, export, advanced search, and follow-up inboxes need an all-contacts query contract, not more client filtering on `recentPeople`.
- **Letting web and mobile auth/account seams diverge further** — before real billing, align how both platforms represent the app user, backend session, and provider identity.
- **Turning follow-up into a generic task manager** — keep reminders relationship-aware by tying them to contacts and encounter context rather than inventing a second product inside the milestone.
- **Over-claiming proof from current web surface files** — the authored App Router structure is helpful, but executable truth still lives in `server.mjs`, `.js` route companions, and Node tests.
- **Exporting internal/raw fields accidentally** — define the first export contract explicitly and exclude sync metadata, import diagnostics, raw source references, and asset IDs unless the user explicitly wants them.
- **Reintroducing proof drift on iOS** — keep using named wrapper scripts that fail on zero-executed test output instead of falling back to brittle selectors.

## Open Risks

- The repo has no representation yet for mapping **app user ↔ Stripe customer ↔ StoreKit `appAccountToken` / transaction history**. That identity contract is the highest-risk M003 billing seam.
- Reminder delivery is still open: in-product inbox state is straightforward, but push/email/SMS channels would expand scope quickly.
- The current web runtime duplication (`.tsx` + `.js`) will get more expensive as workspace complexity grows.
- Timeline/source attribution is still coarse in places; `PeopleOrganizationViewModel` currently applies the first source label across encounter rows, which could make richer timeline/export views misleading.
- It is easy to accidentally build CRM parity instead of the milestone’s intended “high-value desktop workflows” if search, bulk edit, and follow-up are not tightly scoped.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| React / Next.js | `vercel-react-best-practices` | installed |
| Stripe | `wshobson/agents@stripe-integration` | available — install with `npx skills add wshobson/agents@stripe-integration` |
| StoreKit 2 | `dpearson2699/swift-ios-skills@storekit` | available — install with `npx skills add dpearson2699/swift-ios-skills@storekit` |
| PostgreSQL | `wshobson/agents@postgresql-table-design` | available — install with `npx skills add wshobson/agents@postgresql-table-design` |

## Sources

- Stripe subscription integrations should treat Checkout and Billing Portal as hosted flows and rely on subscription webhooks for authoritative lifecycle updates (source: https://docs.stripe.com/billing/subscriptions/webhooks, https://docs.stripe.com/payments/checkout/build-subscriptions, https://docs.stripe.com/customer-management/integrate-customer-portal)
- StoreKit 2 provides the authoritative device-side streams for current purchase access and cross-device/out-of-app updates, while `appAccountToken` links transactions back to the app’s own account model (source: https://developer.apple.com/documentation/storekit/transaction/currententitlements, https://developer.apple.com/documentation/storekit/transaction/updates, https://developer.apple.com/documentation/storekit/transaction/appaccounttoken)
- SwiftData supports automatic migrations for additive schema evolution, but the container/schema boundary is explicit and larger changes may need a migration plan (source: Apple SwiftData docs via Context7: `ModelContainer` / `Schema` / `ModelConfiguration`)
- The iOS app’s authoritative save/finalize/recall/sync queue boundary is `AllMyCircles/Core/Persistence/RelationshipMemoryStore.swift` (source: repository file)
- All create/import flows already funnel through `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` (source: repository file)
- The current mobile people/workspace state is recent-centric and capped in `AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift` (source: repository file)
- The current premium diagnostic pattern is established in `AllMyCircles/Features/Sync/ViewModels/SyncStatusViewModel.swift` and `AllMyCircles/Features/Sync/Views/SyncStatusView.swift` (source: repository files)
- The backend schema is still sync-first and contains no billing/entitlement/reminder structures in `backend/schema/sync-schema.sql` (source: repository file)
- The executable web runtime and test harness are still plain Node in `web-companion/server.mjs`, `web-companion/scripts/run-tests.mjs`, and `web-companion/package.json` (source: repository files)
- The web data/live seams and current search/auth limitations are in `web-companion/lib/data/people.ts`, `web-companion/lib/data/live-people.ts`, and `web-companion/lib/auth/session.ts` (source: repository files)
- The current truthful lightweight web proof surface passed via `cd web-companion && npm test -- --runInBand src/__tests__/people-sync-continuity.test.js src/__tests__/people-live-continuity.test.js` (source: local command run on 2026-03-14)
