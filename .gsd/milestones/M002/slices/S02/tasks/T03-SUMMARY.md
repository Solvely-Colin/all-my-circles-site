---
id: T03
parent: S02
milestone: M002
provides:
  - Real capture entrypoints and shared review flows for email signature, LinkedIn URL, and phone-contact imports
key_files:
  - AllMyCircles/Features/Capture/Views/CaptureHomeView.swift
  - AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift
  - AllMyCircles/Features/Capture/Views/LinkedInImportView.swift
  - AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift
  - AllMyCircles/Features/Capture/Views/DraftReviewView.swift
  - AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift
  - project.yml
key_decisions:
  - Keep all three imported-source entrypoints inside the existing draft-review/finalize boundary instead of creating source-specific save paths
  - In UI-test mode, model phone-contact import with deterministic fixture contacts and forced authorized permission state so the review flow remains directly inspectable
patterns_established:
  - Imported-source entrypoints should expose stable accessibility identifiers and route into shared review UI with provenance, confidence, diagnostics, and encounter-context blockers visible in one place
  - When tests need app runtime types from the product target, include the app sources in the unit-test target generated project so runtime and test compilation stay aligned
observability_surfaces:
  - Stable accessibility identifiers for email signature, LinkedIn URL, and phone-contact entrypoints plus imported-source review cards and error text
  - Draft review provenance, confidence, diagnostics, source reference, and validation blocker surfaces
  - Targeted xcodebuild verification for CaptureFlowAdditionalSourcesTests and AdditionalIngestionSourcesUITests
duration: 1h 42m
verification_result: passed
completed_at: 2026-03-11T19:11:00-04:00
blocker_discovered: false
---

# T03: Wire mobile capture entrypoints and shared draft review for imported sources

**Added real mobile import entrypoints for email signatures, LinkedIn URLs, and phone contacts, all routed through the shared draft review flow with source-aware diagnostics and save blockers.**

## What Happened

I wired `CaptureHomeView` to expose three new real entrypoints alongside quick add, business card, and badge capture. I added dedicated lightweight views for pasted email signatures, LinkedIn URL entry, and phone-contact import, then routed each flow into the existing `DraftReviewView` instead of creating separate save behavior.

`CaptureFlowViewModel` already had source-specific start methods from T02, so the runtime work here was mainly to connect those methods to actual navigation/UI and tighten the invalid LinkedIn path behavior so failed imports still persist visible draft provenance and deterministic error state. For invalid LinkedIn input, the app now preserves the raw URL in the draft, exposes `unsupported_linkedin_url`, and shows the specific `/in/` guidance message expected by the review/import UI.

`DraftReviewView` now surfaces imported-source provenance, source reference, import confidence, conservative guidance, and import diagnostics in a dedicated review section while preserving the existing encounter-context gating. Imported drafts still land in the same review/edit/finalize experience as every other capture path, and save remains disabled until encounter context is added.

For phone contacts, I added a conservative permission state surface plus deterministic fixture contacts in UI-test mode so the entrypoint can be exercised end-to-end without depending on simulator contacts or manual permission setup. I also updated project generation so the test target compiles against the app runtime sources directly, which fixed the earlier type-resolution failures across these capture tests.

## Verification

- Ran:
  - `xcodebuild test -scheme AllMyCircles -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:AllMyCirclesTests/CaptureFlowAdditionalSourcesTests -only-testing:AllMyCirclesUITests/AdditionalIngestionSourcesUITests`
- Result: passed
  - `CaptureFlowAdditionalSourcesTests`: 3 tests passed
  - `AdditionalIngestionSourcesUITests`: 3 tests passed
- Verified behaviors covered by tests:
  - Capture home exposes Email Signature, LinkedIn URL, and Phone Contacts entrypoints
  - Email signature import reaches shared review flow and save is blocked without encounter context
  - Invalid LinkedIn URL shows deterministic visible error guidance/code
  - Phone-contact import reaches shared review flow with provenance/source reference visible and save blocked without encounter context

## Diagnostics

- Inspect `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` for the new entrypoint wiring and accessibility identifiers:
  - `emailSignatureEntryLink`
  - `linkedInURLImportEntryLink`
  - `phoneContactsEntryLink`
- Inspect `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` for imported-source review surfaces:
  - `draftSourceProvenanceTitle`
  - `draftSourceProvenanceValue`
  - `draftSourceConfidenceValue`
  - `draftSourceGuidanceText`
  - `draftSourceReferenceValue`
  - `draftImportDiagnosticsCard`
- Inspect `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` for deterministic invalid-URL messaging:
  - `linkedInImportErrorMessage`
  - `linkedInImportErrorCode`
- Inspect `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` for permission and fixture-contact state:
  - `phoneContactPermissionStatus`
  - `phoneContactPermissionMessage`
  - `phoneContactPermissionRequestButton`
  - `phoneContactFixtureRow_Priya-Shah`
- Re-run the targeted `xcodebuild` command above; unlike the earlier slice caveat, this targeted T03 verification now executes the selected tests successfully.

## Deviations

- Updated `project.yml` so the unit-test target includes app sources directly. This was not called out in the written task plan, but it was necessary to keep generated-project test compilation aligned with the runtime source model used by the new capture/review flows.

## Known Issues

- `NavigationLink(isActive:)` remains used in the new import entry views for parity with the surrounding capture flow and produces deprecation warnings on iOS 16+. It does not block behavior or verification, but the navigation style could be modernized later.

## Files Created/Modified

- `AllMyCircles/Features/Capture/Views/CaptureHomeView.swift` — added new import entrypoints and passed launch configuration into phone-contact import flow
- `AllMyCircles/Features/Capture/Views/EmailSignatureImportView.swift` — new pasted-signature entry screen that creates a draft and routes to review
- `AllMyCircles/Features/Capture/Views/LinkedInImportView.swift` — new LinkedIn URL entry screen with deterministic invalid-URL messaging and shared review routing
- `AllMyCircles/Features/Capture/Views/PhoneContactImportView.swift` — new phone-contact import screen with permission state, UI-test fixtures, and shared review routing
- `AllMyCircles/Features/Capture/Views/DraftReviewView.swift` — added imported-source provenance, confidence, guidance, diagnostics, and source reference surfaces
- `AllMyCircles/Features/Capture/ViewModels/CaptureFlowViewModel.swift` — tightened invalid LinkedIn draft/error preservation for UI review and deterministic messaging
- `AllMyCircles/App/RootView.swift` — passed launch configuration into capture home
- `AllMyCirclesTests/Capture/CaptureFlowAdditionalSourcesTests.swift` — aligned expectations with shared finalize behavior and optional confidence storage
- `AllMyCirclesTests/Capture/ImportNormalizationTests.swift` — adapted normalization assertions to the shipped imported-source snapshot shapes
- `AllMyCirclesTests/Persistence/ImportedSourcePersistenceTests.swift` — fixed optional confidence assertion to match runtime model
- `AllMyCirclesTests/Capture/TestSourceAssetStore.swift` — extracted shared test source-asset store helper for capture tests
- `AllMyCirclesTests/Capture/CaptureFlowViewModelTests.swift` — switched to shared test source-asset helper
- `project.yml` — included app sources in the test target to keep generated-project test compilation aligned
