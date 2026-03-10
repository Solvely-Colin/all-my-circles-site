# All My Circles

## Product Brief

All My Circles is a mobile-first relationship memory system for people who meet others in the real world and do not want to lose the context that makes those connections valuable.

The product is designed for:

- solo founders
- conference attendees
- digital nomads
- mobile professionals who meet people across events, travel, coworking, coffee meetings, and referrals

Core promise:

`All My Circles helps people stay connected to the people they meet without losing the context that makes those relationships meaningful.`

Emotional outcome:

`I never lose a valuable connection.`

## Product Positioning

All My Circles is not just a contact app and not just a CRM sync layer.

It is differentiated by:

- mobile-first capture
- offline-first operation
- scanning messy real-world inputs
- preserving encounter context, not just contact fields
- organizing people into circles based on shared interests, tags, and events
- optional HubSpot sync for users who need CRM workflows

## Core Problem

Users meet people at events, during travel, at coworking spaces, in coffee meetings, and in day-to-day life.

What gets lost is not only the contact info, but the memory:

- where they met
- what they talked about
- what shared interests mattered
- why the connection was worth keeping

Existing systems fail because they are often:

- too rigid
- too sales-centric
- too dependent on internet connectivity
- too weak at preserving context from real-world encounters

## Primary Users

### Day One Target User

- solo founder
- conference attendee
- digital nomad

### Later Expansion

- sales teams
- event operators
- large conference organizers

## Product Principles

- mobile first
- offline first
- capture fast, enrich later
- preserve context as first-class data
- keep users in control when data confidence is low
- keep HubSpot as an integration, not the source of truth

## Core Object Model

The v1 primary model is:

- `Contact`
- `Encounter`
- `Circle`
- `Event`
- `Source Capture`

### Definitions

#### Contact

A person the user wants to remember and possibly follow up with.

#### Encounter

A specific time the user met or interacted with a contact. One contact can have multiple encounters over time, each with different notes, locations, events, and follow-up context.

#### Circle

A relationship grouping layer. In v1 circles can be driven by:

- tags
- shared interests
- events
- manual grouping

Circles should feel like a primary identity layer, not secondary metadata.

#### Event

A contextual grouping for encounters. In v1, events can be:

- manually created
- auto-suggested from location/time
- imported from calendar

#### Source Capture

The raw input used to create or enrich a contact:

- business card image
- badge image
- manual entry
- email signature paste
- LinkedIn URL
- phone contact import

## Launch Capture Priority

Priority order for launch:

1. business cards
2. event badges
3. manual entry
4. email signature paste
5. LinkedIn URL
6. phone contact import

`QR codes` can be considered a later addition unless explicitly promoted in scope.

## V1 Capture Flow

Ideal capture flow:

1. scan input
2. auto-create draft contact
3. attach source capture
4. create encounter
5. suggest event and circle
6. allow user review and edits
7. save finalized contact
8. optionally enrich later

### Save Rules

Before save, require:

- either a name or enough information to identify the person later
- plus at least one of:
  - note
  - company
  - email
  - phone
  - event
  - location

### Imperfect Scan UX

If scan confidence is imperfect:

- create a draft
- show extracted fields for user review
- allow edits before final save

## Contact Matching and Repeat Encounters

If the user meets the same person again:

- merge into the same contact automatically when confidence is high
- create a new encounter under that same contact

This allows one contact to accumulate:

- multiple meetings
- multiple notes
- multiple events
- evolving context over time

## Search and Recall

Search is a v1 success feature and must support contextual recall, not just field matching.

Examples:

- everyone from SXSW
- people interested in AI
- everyone I met in Austin
- people from Event B with Tag 1

Primary search dimensions:

- event
- location
- notes
- interests
- circles
- tags
- company
- recent encounter

## Circles Model

Circles should be a first-class organizing concept.

V1 circle behavior:

- circles can be manual
- circles can be smart
- circles can be driven by tags, interests, and events

Recommendation:

- default UX should make circles feel primary
- tags remain the lower-level building blocks

## Home and Navigation Priorities

After the home screen, the user’s priority views should be:

1. recent people
2. search
3. circles
4. follow-up inbox

This suggests v1 navigation should bias toward:

- recent activity
- rapid recall
- contextual grouping

## Quick Add Without Scan

If a person has no card and no badge:

- use a quick add form

This needs to be optimized for speed and low friction.

## Offline-First Requirement

Offline support is a product-defining requirement.

The mobile app must allow users to:

- capture contacts offline
- store draft contacts offline
- store encounters offline
- store source capture assets offline
- organize circles offline
- sync later when connectivity returns

## Web App Role

The web app is not only for CRM users.

For non-HubSpot users, the web app is for:

- desktop contact management
- bulk editing
- advanced search
- export
- timeline and organization
- follow-up management

For HubSpot users, the web app also supports:

- sync status visibility
- conflict resolution
- CRM field mapping

## HubSpot Positioning

HubSpot is a paid integration, not the primary product.

What remains unique to All My Circles for HubSpot users:

- circles
- event/location context
- encounter history
- mobile-first capture
- offline ingestion
- relationship memory layer

All My Circles should not reduce itself to a sync pipe for HubSpot.

## HubSpot Sync Rules

V1 sync should be bidirectional for relevant contact data.

Candidate fields:

- name
- email
- phone
- company
- title
- notes
- tags
- lifecycle stage
- owner
- custom properties

### Conflict Handling

If data conflicts between HubSpot and All My Circles:

- user resolves the conflict
- show an inline badge on the contact
- also show unresolved items in a notifications inbox

Recommended behavior:

- do not silently overwrite when ambiguity exists
- preserve both candidate values until resolution

## Free and Paid Packaging

### Free

- up to 20 contacts
- circles
- contact scan and capture
- offline use

When a free user hits the limit:

- they can still view existing contacts
- they cannot create additional contacts until upgrade

### Paid

Paid tiers:

- Pro Monthly
- Pro Yearly with a modest discount

Recommended launch pricing example:

- `Free`: up to 20 contacts
- `Pro Monthly`: $19/month
- `Pro Yearly`: $190/year

### Paid Feature Candidates

User-selected paid features include:

- HubSpot sync
- advanced search
- follow-up reminders
- team sharing
- analytics

Recommended top paid launch value:

1. unlimited contacts
2. HubSpot sync
3. advanced search
4. follow-up reminders

`team sharing` and `analytics` are strong roadmap items and may be deferred if needed.

### Reminder Access

- follow-up reminders are paid-only

## V1 Success Criteria

The top three v1 success features are:

1. scan and ingestion of different formats
2. search
3. circles

Interpretation:

- capture
- recall
- organize

If v1 fails at any of those three jobs, the product fails its core promise.

## Recommended Stack

### iOS

- Swift
- SwiftUI
- VisionKit / Vision for scan ingestion
- local-first offline storage and sync support
- StoreKit 2 for iOS subscriptions

### Web

- Next.js
- TypeScript

### Backend

- Supabase
- Postgres as source of truth
- background jobs for sync and processing

### Billing

- Stripe for web
- StoreKit 2 for iOS
- shared entitlement model in backend

### Monitoring

- Sentry

### CRM Integration

- HubSpot OAuth
- HubSpot webhooks
- sync jobs

## Data Ownership

System of record:

- All My Circles backend / Postgres

Not system of record:

- HubSpot

HubSpot is an external system that syncs with the product.

## Suggested V1 Screens

- Home
- Recent People
- Contact Detail
- Capture / Scan
- Draft Review
- Search
- Circles
- Event Detail
- Follow-Up Inbox
- Sync Notifications / Conflict Resolution
- Settings
- Billing / Upgrade

## Open Product Questions

These remain for later refinement:

- exact rules for automatic contact merge confidence
- whether QR code support should be brought back into v1
- how much AI enrichment belongs in launch scope
- whether yearly pricing should target 10%, 15%, or 20% effective discount
- whether team sharing belongs in v1 paid or v2

## Recommended V1 Scope Statement

Build a mobile-first, offline-first product that lets users capture people from business cards, badges, and quick entry, preserve encounter context, organize contacts into circles, search those relationships later, and optionally sync with HubSpot on paid plans.
