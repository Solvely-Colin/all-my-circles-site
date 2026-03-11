# M001 / S01 — Research

**Date:** 2026-03-11

## Summary

Slice S01 owns the proof path for **R001 Mobile relationship capture loop**, **R002 Offline-first continuity**, and **R003 Context-first relationship memory model**. It also materially supports **R006 Baseline account-backed sync without blocking local use** because the local draft/finalized record shape established here becomes the sync boundary later. The codebase does not yet contain an iPhone app implementation; what exists today is product-definition material (`PRODUCT_PRD.md`, `DESIGN_DIRECTION.md`) plus concept artifacts (`prototype/`, `screens/`). That means S01 research needs to define the implementation constraints and recommended shape rather than align with an existing mobile architecture.

The strongest implementation direction for S01 is an **iPhone-first SwiftUI app using SwiftData for local-first persistence, Vision/VisionKit-adjacent capture and OCR, and an explicit draft pipeline rather than direct-to-contact writes**. The product materials consistently emphasize “capture fast, enrich later,” draft review before final save when confidence is imperfect, attached source captures, encounter-first context, and conservative trust behavior. Those requirements strongly argue against a flat `Contact`-only model or a scan flow that commits records immediately.

The main risk for S01 is not whether Apple’s stack can technically capture images and persist data offline — it can — but whether the slice preserves enough structure now to avoid repainting later. In particular, the local model must distinguish **drafts vs finalized entities**, **contact identity vs encounter context**, and **source asset metadata vs heavy binary/image storage**. If S01 collapses those separations, S02–S04 will inherit migration pain around circles, repeat encounters, sync metadata, and confidence review.

## Recommendation

Build S01 around a **draft-first capture architecture**:

1. **Three capture entrypoints**: `businessCard`, `eventBadge`, `quickAdd`
2. **Three local draft entities**: `ContactDraft`, `EncounterDraft`, `SourceCaptureDraft`
3. **One explicit finalize step** that validates the save rule before producing stable `Contact` + `Encounter` + `SourceCapture` records
4. **SwiftData-backed local persistence** from the first usable build, including offline-safe draft recovery across relaunches
5. **Image/file persistence separated from OCR/extraction results** so source captures survive review and later sync

Why this approach:
- It directly matches the roadmap boundary contract for S01.
- It protects the product’s trust model: fast capture, calm review, no fake certainty.
- It keeps S02 free to layer circles/event organization onto stable saved entities instead of retrofitting a bad base.
- It gives S04 a clean future sync boundary: drafts remain local attention-state records; finalized entities become sync candidates.

## Don’t Hand-Roll

| Problem | Existing Solution | Why Use It |
|---------|------------------|------------|
| Local-first iPhone persistence for app data | SwiftData | Native Apple persistence with model relationships, observation, and schema evolution support is sufficient for M001 local-first work. |
| OCR from captured card/badge images | Vision text recognition (`VNRecognizeTextRequest` / `RecognizeTextRequest`) | Native OCR avoids external service dependency, supports offline processing, and fits the product’s offline-first promise. |
| Draft review forms and modal editing flow | SwiftUI `Form`, `sheet` / `fullScreenCover`, validation-driven actions | Native controls are faster to build, accessible, and align with the calm premium design direction. |
| Large image persistence inside local model graph | SwiftData `@Attribute(.externalStorage)` or filesystem-adjacent file storage with metadata in models | Avoids bloating the main store and keeps source assets durable for later review/sync. |

## Existing Code and Patterns

- `PRODUCT_PRD.md` — Defines the required S01 behavior: launch capture inputs are business cards, event badges, and quick add; save requires a name or enough identifying info plus one qualifying context field; imperfect scans must stay editable before final save.
- `PRODUCT_PRD.md` — Establishes the core object model (`Contact`, `Encounter`, `Circle`, `Event`, `Source Capture`) and explicitly says encounter context must not be flattened away.
- `PRODUCT_PRD.md` — Recommends the implementation stack: SwiftUI + Vision/VisionKit + local-first offline storage.
- `DESIGN_DIRECTION.md` — Sets a calm, premium, Apple-semantic visual direction. This implies S01 review UI should favor restrained forms, semantic states, and one clear primary action rather than noisy badges everywhere.
- `prototype/index.html` — Reinforces the exact product story S01 must prove: offline-first capture, draft review, source capture attachment, repeat-encounter awareness, and circles/event context as first-class data.
- `screens/bento-scan-review-screen.svg` — Shows the expected emotional shape of the draft-review flow: “Fast capture. Calm review. Final save only when it looks right.”

## Requirements Targeted by This Slice

### Primary owners
- **R001 — Mobile relationship capture loop**
- **R002 — Offline-first continuity**
- **R003 — Context-first relationship memory model**

### Supporting impact
- **R006 — Baseline account-backed sync without blocking local use**
  - S01 sets the future local/sync boundary and must avoid making signup or network required for first capture.

## Technical Findings

### 1) Repo state: no mobile implementation yet

Targeted repo exploration found only product docs, prototype HTML, and SVG concept screens. There is no current SwiftUI app target, Xcode project, Swift package, or existing model layer in the repository.

Implication:
- S01 planning/execution will be greenfield on mobile.
- There are no existing storage, capture, or navigation patterns to preserve.
- Early architecture choices in S01 will have outsized downstream cost.

### 2) SwiftData is viable for S01 local-first persistence

Apple docs confirm SwiftData supports:
- `@Model` classes for persistent entities
- explicit `ModelContainer` configuration
- property options such as `@Attribute(.unique)`
- `@Attribute(.externalStorage)` for binary payloads

Implication for S01:
- SwiftData is a reasonable default for local drafts and finalized records.
- Store structured metadata in the model graph; store large images with `externalStorage` or file URLs referenced by the graph.
- Avoid putting the whole app behind transient in-memory state or custom JSON blobs.

### 3) OCR should be local and asynchronous

Vision docs show Apple’s text recognition API supports:
- accurate vs fast recognition levels
- optional language correction
- explicit language lists
- processing image data directly

Implication for S01:
- Business card and badge ingestion can run locally without network.
- OCR outputs should be treated as **proposals**, not truth.
- The model should preserve raw recognized text and/or field candidates for later review, debugging, and future extraction improvements.

### 4) Draft editing should use standard SwiftUI form flows

SwiftUI docs confirm native support for:
- `Form`-based editing UIs
- modal presentation (`fullScreenCover`, sheets)
- dismissal confirmation for unsaved changes
- Photos picker integration for image import fallback flows

Implication for S01:
- Quick add and review/edit flows can be standard form-driven SwiftUI.
- Unsaved draft edits can be protected with dismissal confirmation rather than custom navigation hacks.
- A lightweight import flow from library can complement camera capture for testing and user recovery.

## Recommended Local Data Shape for S01

The roadmap boundary already names the required draft surface. Research recommendation:

### Draft-layer entities
- `ContactDraft`
  - draft id
  - capture type: `businessCard | eventBadge | quickAdd`
  - extracted/proposed fields: name, company, title, email, phone
  - editable canonical fields
  - confidence summary / field confidence
  - state: `inProgress | needsReview | readyToFinalize | finalized | abandoned`
  - created/updated timestamps
- `EncounterDraft`
  - draft id
  - location text
  - event reference or lightweight event text
  - notes
  - tags/interests seed values
  - timestamp of encounter
- `SourceCaptureDraft`
  - draft id
  - source type
  - asset reference(s)
  - OCR raw text blob / extracted candidate fields
  - processing status
  - processing error if any

### Finalized-layer entities produced by save
- `Contact`
- `Encounter`
- `SourceCapture`

Critical boundary:
- **Do not finalize directly from scan success.** Finalization should be a deliberate action gated by validation.
- **Do not collapse encounter data into the contact record.** Encounter context must stay separately queryable and repeatable.

## Save Rule / Validation Implications

The preloaded roadmap and PRD align on a strict save rule:
- a draft can finalize only when it has **a name or enough identifying information**
- plus **at least one qualifying context field** such as note, company, email, phone, event, or location

Research implication:
- Save enablement needs a single shared validator, not view-local duplicated checks.
- Quick add, card, and badge flows should all funnel through the same validation logic.
- Review UI should explain *why save is disabled* in plain language.

## Source Capture Storage Constraints

S01 must preserve source captures offline. The safest constraint set is:
- Persist original image assets independently from OCR results.
- Keep a durable asset reference on `SourceCaptureDraft` / `SourceCapture`.
- Avoid recomputing OCR as the only way to recover a draft.
- Expect multiple assets per draft eventually, even if S01 starts with one primary image.

Why this matters:
- Later users may reopen a draft with improved extraction logic.
- S04 sync will likely need asset upload retry state separate from local record state.
- Diagnostics are easier if the original capture survives.

## Recommended Flow Contract for S01

### Business card / badge capture
1. Capture image
2. Persist source asset locally immediately
3. Create `SourceCaptureDraft`
4. Run OCR asynchronously
5. Create/update `ContactDraft` + `EncounterDraft` with proposed values
6. Present draft review screen
7. Validate save rule
8. Finalize into stable entities

### Quick add
1. Open lightweight form immediately
2. Create local draft as soon as the user begins meaningful input
3. Collect minimum identity + one context field
4. Finalize into stable entities

Shared rule:
- App termination, dismissal, or offline state must not silently lose draft progress.

## Constraints

- S01 is greenfield: there is no existing iOS project structure to lean on.
- Offline-first is not optional; capture and persistence cannot depend on backend reachability.
- Draft review is part of the slice contract, not polish for later.
- QR capture is explicitly out of scope for M001.
- Email signature, LinkedIn URL, and phone contact import are deferred and should not leak into S01 architecture as if they are launch-critical entrypoints.
- Event handling in M001 stays light but real; S01 should allow encounter context to reference lightweight event information without building a heavy event subsystem yet.

## Common Pitfalls

- **Writing directly to finalized contacts from OCR** — This breaks the trust model and makes imperfect extraction feel careless. Always land scans as editable drafts first.
- **Flattening encounter fields onto contact** — This undermines R003 and makes repeat encounters, event history, and contextual recall harder later.
- **Storing large images naïvely in the main persistence graph** — This can bloat the local store and complicate sync/export later. Keep asset storage deliberate.
- **Treating confidence as cosmetic UI** — Confidence affects whether draft review is required and how save friction is communicated. It should influence flow state, not just labels.
- **Making quick add a separate model path** — Quick add should use the same draft/finalization rules as card/badge capture to avoid divergent behavior.
- **Coupling first-use capture to auth/sync concerns** — S01 must produce a valuable local-only loop even before S04 exists.

## Open Risks

- OCR quality on event badges may be materially worse than on business cards; badge layout variability could force more manual review than expected.
- If source asset persistence is not designed cleanly in S01, S04 sync/upload work will be painful.
- If field confidence is modeled too loosely now, M002+ review and merge behavior may require disruptive schema changes.
- Greenfield mobile setup means there is hidden execution risk around initial project scaffolding, testing setup, and simulator verification even before product logic starts.

## Skills Discovered

| Technology | Skill | Status |
|------------|-------|--------|
| SwiftUI | `swiftui` | installed |
| SwiftUI | `avdlee/swiftui-agent-skill@swiftui-expert-skill` | available |
| SwiftUI | `twostraws/swiftui-agent-skill@swiftui-pro` | available |
| SwiftData | `vanab/swiftdata-agent-skill@swiftdata-expert-skill` | available |
| SwiftData | `dpearson2699/swift-ios-skills@swiftdata` | available |
| OCR / text recognition | `aidenwu0209/paddleocr-skills@paddleocr-text-recognition` | available but tangential for this iPhone-native slice |

Suggested install commands if later needed:
- `npx skills add avdlee/swiftui-agent-skill@swiftui-expert-skill`
- `npx skills add twostraws/swiftui-agent-skill@swiftui-pro`
- `npx skills add vanab/swiftdata-agent-skill@swiftdata-expert-skill`
- `npx skills add dpearson2699/swift-ios-skills@swiftdata`

## Sources

- Product contract for capture inputs, save rules, offline-first behavior, and object model (source: local repo `PRODUCT_PRD.md`)
- Visual/product behavior expectations for premium, calm, Apple-like implementation (source: local repo `DESIGN_DIRECTION.md`)
- Product-story and flow expectations for offline drafts, review, circles, and source capture (source: local repo `prototype/index.html`)
- Scan review and memory-screen concept cues (source: local repo `screens/bento-scan-review-screen.svg`, `screens/bento-contact-memory-screen.svg`, `screens/bento-home-screen.svg`)
- SwiftData model/container/attribute docs including external storage (source: Apple docs via Context7 `/websites/developer_apple_swiftdata`)
- Vision text-recognition request configuration and OCR tradeoffs (source: Apple docs via Context7 `/websites/developer_apple_vision`)
- SwiftUI modal/form/photos picker patterns for draft editing flows (source: Apple docs via Context7 `/websites/developer_apple_swiftui`)
