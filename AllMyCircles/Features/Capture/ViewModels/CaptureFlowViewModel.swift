import Contacts
import Foundation
import Observation

struct QuickAddDraftInput: Equatable, Sendable {
    var fullName: String = ""
    var givenName: String = ""
    var familyName: String = ""
    var organizationName: String = ""
    var roleTitle: String = ""
    var emailAddress: String = ""
    var phoneNumber: String = ""
    var linkedInURL: String = ""
    var notes: String = ""
    var eventName: String = ""
    var locationName: String = ""
    var encounterNotes: String = ""
    var occurredAt: Date? = nil
}

struct CaptureFlowDiagnostics: Equatable {
    var phases: [String] = []
    var validationFailures: [DraftValidationFailure] = []
    var lastErrorCode: String?
    var lastErrorMessage: String?
    var lastErrorAt: Date?
}

@Observable
@MainActor
final class CaptureFlowViewModel {
    let store: RelationshipMemoryStore
    private let sourceAssetStore: SourceAssetStoring
    private let textExtractionService: TextExtractionServicing

    private(set) var currentDraft: ContactDraft?
    private(set) var diagnostics = CaptureFlowDiagnostics()
    private(set) var savedContacts: [Contact] = []
    private(set) var finalizedContact: Contact?
    private(set) var matchReviewState: DraftMatchReviewState = .noCandidates
    private(set) var availableMatchDecisions: [DraftMatchDecision] = []
    private(set) var matchCandidates: [ContactMatchCandidateSummary] = []
    private(set) var selectedMatchDecision: DraftMatchDecision = .undecided
    private(set) var matchAttentionState: DraftMatchAttentionState = .none
    private(set) var entitlementSummary: EntitlementProjectionSummary?

    var contactUsageSummary: ContactUsageSummary? {
        entitlementSummary?.contactUsageSummary
    }

    var blockedCreateReasonCode: String? {
        entitlementSummary?.blockedCreateReasonCode
    }

    init(
        store: RelationshipMemoryStore,
        sourceAssetStore: SourceAssetStoring,
        textExtractionService: TextExtractionServicing
    ) {
        self.store = store
        self.sourceAssetStore = sourceAssetStore
        self.textExtractionService = textExtractionService
        try? refreshState()
    }

    var draftValidationResult: DraftValidationResult? {
        guard let currentDraft else { return nil }
        return DraftFinalizeValidator.validate(currentDraft)
    }

    func refreshState() throws {
        savedContacts = try store.fetchRecentContacts(limit: 50)
        entitlementSummary = try store.fetchEntitlementSnapshot().projectionSummary
        currentDraft = try store.loadUnfinishedDrafts().first
        if let currentDraft {
            syncDiagnosticsFromDraft(currentDraft)
            try refreshMatchSurface(for: currentDraft.id)
        } else {
            diagnostics = CaptureFlowDiagnostics()
            matchReviewState = .noCandidates
            availableMatchDecisions = []
            matchCandidates = []
            selectedMatchDecision = .undecided
            matchAttentionState = .none
        }
    }

    func startQuickAdd(input: QuickAddDraftInput) throws {
        try discardCurrentDraftIfNeeded()

        let encounter = EncounterDraft(
            occurredAt: input.occurredAt,
            locationName: input.locationName,
            eventName: input.eventName,
            notes: input.encounterNotes
        )
        let sourceCapture = SourceCaptureDraft(captureKind: .manualQuickAdd)
        let draft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: input.fullName,
            givenName: input.givenName,
            familyName: input.familyName,
            organizationName: input.organizationName,
            roleTitle: input.roleTitle,
            emailAddress: input.emailAddress,
            phoneNumber: input.phoneNumber,
            linkedInURL: input.linkedInURL,
            notes: input.notes,
            encounterDrafts: [encounter],
            sourceCaptures: [sourceCapture]
        )
        currentDraft = draft
        finalizedContact = nil
        diagnostics.phases = ["draftCreated"]
        updateValidationSurface(for: draft)
        try refreshMatchSurface(for: draft.id)
    }

    func startScanImport(entryPoint: CaptureEntryPoint, imageData: Data) async throws {
        precondition(entryPoint != .quickAdd, "Quick add uses startQuickAdd")
        try discardCurrentDraftIfNeeded()
        let persistedAsset = try sourceAssetStore.persistImageAsset(for: entryPoint, imageData: imageData)
        try await performScanImport(entryPoint: entryPoint, persistedAsset: persistedAsset)
    }

    func startScanImport(entryPoint: CaptureEntryPoint, suggestedFilename: String? = nil) async throws {
        precondition(entryPoint != .quickAdd, "Quick add uses startQuickAdd")
        try discardCurrentDraftIfNeeded()
        let persistedAsset = try sourceAssetStore.persistAsset(for: entryPoint, suggestedFilename: suggestedFilename)
        try await performScanImport(entryPoint: entryPoint, persistedAsset: persistedAsset)
    }

    private func performScanImport(entryPoint: CaptureEntryPoint, persistedAsset: PersistedSourceAsset) async throws {
        let sourceCapture = SourceCaptureDraft(
            captureKind: sourceCaptureKind(for: entryPoint),
            assetReference: persistedAsset.assetReference,
            originalFilename: persistedAsset.originalFilename,
            mimeType: persistedAsset.mimeType
        )
        let draft = try store.createDraft(
            captureEntryPoint: entryPoint,
            processingState: .processing,
            sourceCaptures: [sourceCapture]
        )
        currentDraft = draft
        finalizedContact = nil
        diagnostics = CaptureFlowDiagnostics(phases: ["draftCreated", "ocrStarted"])

        do {
            let extraction = try await textExtractionService.extractText(from: persistedAsset, entryPoint: entryPoint)
            sourceCapture.extractedText = extraction.extractedText
            sourceCapture.confidenceScore = extraction.topConfidence
            let encounter = draft.encounterDrafts.first ?? EncounterDraft()
            if draft.encounterDrafts.isEmpty {
                encounter.contactDraft = draft
                draft.encounterDrafts.append(encounter)
            }
            encounter.eventName = extraction.encounter.eventName?.value ?? encounter.eventName
            encounter.locationName = extraction.encounter.locationName?.value ?? encounter.locationName
            encounter.notes = extraction.encounter.notes?.value ?? encounter.notes
            encounter.confidenceScore = [
                extraction.encounter.eventName?.confidence,
                extraction.encounter.locationName?.confidence,
                extraction.encounter.notes?.confidence,
            ].compactMap { $0 }.max()

            let updatedDraft = try store.updateDraft(
                id: draft.id,
                processingState: .readyForReview,
                fullName: extraction.fullName?.value,
                givenName: extraction.givenName?.value,
                familyName: extraction.familyName?.value,
                organizationName: extraction.organizationName?.value,
                roleTitle: extraction.roleTitle?.value,
                emailAddress: extraction.emailAddress?.value,
                phoneNumber: extraction.phoneNumber?.value,
                linkedInURL: extraction.linkedInURL?.value,
                confidenceScore: .some(extraction.topConfidence),
                lastProcessingErrorCode: .some(nil),
                lastProcessingErrorMessage: .some(nil),
                lastProcessingErrorAt: .some(nil)
            )
            currentDraft = updatedDraft
            diagnostics.phases.append("ocrCompleted")
            updateValidationSurface(for: updatedDraft)
            try refreshMatchSurface(for: updatedDraft.id)
        } catch {
            let failedDraft = try store.updateDraft(
                id: draft.id,
                processingState: .failed,
                lastProcessingErrorCode: .some("textExtractionFailed"),
                lastProcessingErrorMessage: .some(String(describing: error)),
                lastProcessingErrorAt: .some(.now)
            )
            currentDraft = failedDraft
            syncDiagnosticsFromDraft(failedDraft)
            try refreshMatchSurface(for: failedDraft.id)
            throw error
        }
    }

    func updateDraftIdentity(
        fullName: String,
        givenName: String,
        familyName: String,
        organizationName: String,
        roleTitle: String,
        emailAddress: String,
        phoneNumber: String,
        linkedInURL: String,
        notes: String
    ) throws {
        guard let currentDraft else { return }
        let updatedDraft = try store.updateDraft(
            id: currentDraft.id,
            fullName: fullName,
            givenName: givenName,
            familyName: familyName,
            organizationName: organizationName,
            roleTitle: roleTitle,
            emailAddress: emailAddress,
            phoneNumber: phoneNumber,
            linkedInURL: linkedInURL,
            notes: notes
        )
        self.currentDraft = updatedDraft
        updateValidationSurface(for: updatedDraft)
        try refreshMatchSurface(for: updatedDraft.id)
    }

    func updateEncounter(
        occurredAt: Date?,
        eventName: String,
        locationName: String,
        notes: String
    ) throws {
        guard let currentDraft else { return }
        let encounter = currentDraft.encounterDrafts.first ?? EncounterDraft(contactDraft: currentDraft)
        if currentDraft.encounterDrafts.isEmpty {
            currentDraft.encounterDrafts.append(encounter)
        }
        encounter.occurredAt = occurredAt
        encounter.eventName = eventName
        encounter.locationName = locationName
        encounter.notes = notes
        currentDraft.markUpdated()
        let refreshedDraft = try store.updateDraft(id: currentDraft.id)
        self.currentDraft = refreshedDraft
        updateValidationSurface(for: refreshedDraft)
        try refreshMatchSurface(for: refreshedDraft.id)
    }

    func finalizeCurrentDraft() throws {
        guard let currentDraft else { return }
        do {
            let contact = try store.finalizeDraft(id: currentDraft.id)
            finalizedContact = contact
            savedContacts = try store.fetchRecentContacts(limit: 50)
            entitlementSummary = try store.fetchEntitlementSnapshot().projectionSummary
            self.currentDraft = nil
            diagnostics.phases.append("finalized")
            diagnostics.validationFailures = []
            diagnostics.lastErrorCode = nil
            diagnostics.lastErrorMessage = nil
            diagnostics.lastErrorAt = nil
            matchReviewState = .noCandidates
            availableMatchDecisions = []
            matchCandidates = []
            selectedMatchDecision = .undecided
            matchAttentionState = .none
        } catch let error as RelationshipMemoryStore.StoreError {
            switch error {
            case let .finalizeBlocked(failures):
                let refreshedDraft = try store.fetchDraft(id: currentDraft.id)
                self.currentDraft = refreshedDraft
                diagnostics.validationFailures = failures
                diagnostics.lastErrorCode = failures.first?.rawValue ?? "finalizeBlocked"
                diagnostics.lastErrorMessage = failures.map(\.description).joined(separator: " ")
                diagnostics.lastErrorAt = .now
                if !diagnostics.phases.contains("validationBlocked") {
                    diagnostics.phases.append("validationBlocked")
                }
                entitlementSummary = try store.fetchEntitlementSnapshot().projectionSummary
                try refreshMatchSurface(for: currentDraft.id)
                throw error
            case let .entitlementBlocked(failure):
                let refreshedDraft = try store.fetchDraft(id: currentDraft.id)
                self.currentDraft = refreshedDraft
                diagnostics.validationFailures = []
                diagnostics.lastErrorCode = failure.code.rawValue
                diagnostics.lastErrorMessage = failure.message
                diagnostics.lastErrorAt = .now
                if !diagnostics.phases.contains("entitlementBlocked") {
                    diagnostics.phases.append("entitlementBlocked")
                }
                entitlementSummary = failure.snapshot.projectionSummary
                try refreshMatchSurface(for: currentDraft.id)
                throw error
            case .draftNotFound, .contactNotFound, .circleNotFound, .eventNotFound, .encounterNotFound:
                throw error
            }
        }
    }

    func selectSavedContact(_ contact: Contact) {
        finalizedContact = contact
    }

    private func discardCurrentDraftIfNeeded() throws {
        guard let currentDraft else { return }
        try store.deleteDraft(id: currentDraft.id)
        self.currentDraft = nil
        matchReviewState = .noCandidates
        availableMatchDecisions = []
        matchCandidates = []
        selectedMatchDecision = .undecided
        matchAttentionState = .none
    }

    private func updateValidationSurface(for draft: ContactDraft) {
        let validation = DraftFinalizeValidator.validate(draft)
        diagnostics.validationFailures = validation.failures
        diagnostics.lastErrorCode = draft.lastProcessingErrorCode
        diagnostics.lastErrorMessage = draft.lastProcessingErrorMessage
        diagnostics.lastErrorAt = draft.lastProcessingErrorAt
        if validation.isValid {
            draft.lastValidationFailureCodes = []
        } else {
            if !diagnostics.phases.contains("validationBlocked") {
                diagnostics.phases.append("validationBlocked")
            }
            draft.lastValidationFailureCodes = validation.failures.map(\.rawValue)
        }
    }

    private func syncDiagnosticsFromDraft(_ draft: ContactDraft) {
        diagnostics.validationFailures = draft.lastValidationFailureCodes.compactMap(DraftValidationFailure.init(rawValue:))
        diagnostics.lastErrorCode = draft.lastProcessingErrorCode
        diagnostics.lastErrorMessage = draft.lastProcessingErrorMessage
        diagnostics.lastErrorAt = draft.lastProcessingErrorAt

        var phases: [String] = ["draftCreated"]
        switch draft.processingState {
        case .processing:
            phases.append("ocrStarted")
        case .readyForReview:
            if draft.captureEntryPoint != .quickAdd { phases.append("ocrStarted") }
            if draft.captureEntryPoint != .quickAdd { phases.append("ocrCompleted") }
        case .blocked:
            if draft.captureEntryPoint != .quickAdd { phases.append("ocrStarted") }
            if draft.captureEntryPoint != .quickAdd { phases.append("ocrCompleted") }
            phases.append("validationBlocked")
        case .failed:
            if draft.captureEntryPoint != .quickAdd { phases.append("ocrStarted") }
        case .finalized:
            phases.append("finalized")
        case .idle:
            break
        }
        diagnostics.phases = phases
    }

    private func refreshMatchSurface(for draftID: UUID) throws {
        let result = try store.matchCandidates(forDraftID: draftID)
        let refreshedDraft = try store.fetchDraft(id: draftID)
        currentDraft = refreshedDraft
        matchReviewState = result.reviewState
        availableMatchDecisions = result.availableDecisions
        matchCandidates = refreshedDraft.matchCandidates
        selectedMatchDecision = refreshedDraft.matchDecision
        matchAttentionState = refreshedDraft.matchAttentionState
        updateValidationSurface(for: refreshedDraft)
    }

    func selectMatchDecision(_ decision: DraftMatchDecision) throws {
        guard let draftID = currentDraft?.id else { return }
        try store.setMatchDecision(decision, forDraftID: draftID)
        try refreshMatchSurface(for: draftID)
    }

    func startEmailSignatureImport(signature: String) throws {
        try discardCurrentDraftIfNeeded()
        let result = EmailSignatureImportService().normalize(signature: signature)
        let sourceCapture = SourceCaptureDraft(
            captureKind: .emailSignatureText,
            assetReference: result.source.rawSourceReference,
            originalFilename: "email-signature.txt",
            mimeType: "text/plain",
            extractedText: result.source.rawSourceText,
            rawSourceReference: result.source.rawSourceReference,
            importDiagnostics: result.source.diagnostics,
            confidenceScore: result.source.confidenceScore,
            importErrorCode: result.source.importErrorCode
        )
        let draft = try store.createDraft(
            captureEntryPoint: .emailSignature,
            processingState: .readyForReview,
            fullName: result.fullName,
            givenName: result.givenName,
            familyName: result.familyName,
            organizationName: result.organizationName,
            roleTitle: result.roleTitle,
            emailAddress: result.emailAddress,
            phoneNumber: result.phoneNumber,
            linkedInURL: result.linkedInURL,
            notes: result.notes,
            confidenceScore: result.source.confidenceScore,
            importProvenance: result.source.provenanceKind,
            importRawSourceText: result.source.rawSourceText,
            importRawSourceReference: result.source.rawSourceReference,
            importDiagnostics: result.source.diagnostics,
            importConfidenceScore: result.source.confidenceScore,
            importErrorCode: result.source.importErrorCode,
            sourceCaptures: [sourceCapture]
        )
        currentDraft = draft
        finalizedContact = nil
        diagnostics = CaptureFlowDiagnostics(phases: ["draftCreated", "importNormalized"])
        updateValidationSurface(for: draft)
        try refreshMatchSurface(for: draft.id)
    }

    func startLinkedInImport(url: String) throws {
        try discardCurrentDraftIfNeeded()
        let service = LinkedInImportService()

        if let result = service.normalize(rawURL: url) {
            let sourceCapture = SourceCaptureDraft(
                captureKind: .linkedInProfileURL,
                assetReference: url,
                originalFilename: "linkedin-url",
                mimeType: "text/uri-list",
                extractedText: result.canonicalURL,
                rawSourceReference: url,
                importDiagnostics: result.source.diagnostics,
                confidenceScore: result.source.confidenceScore,
                importErrorCode: result.source.importErrorCode
            )
            let draft = try store.createDraft(
                captureEntryPoint: .linkedInURL,
                processingState: .readyForReview,
                linkedInURL: result.canonicalURL,
                confidenceScore: result.source.confidenceScore,
                importProvenance: result.source.provenanceKind,
                importRawSourceText: result.source.rawSourceText,
                importRawSourceReference: result.source.rawSourceReference,
                importDiagnostics: result.source.diagnostics,
                importConfidenceScore: result.source.confidenceScore,
                importErrorCode: result.source.importErrorCode,
                sourceCaptures: [sourceCapture]
            )
            currentDraft = draft
            finalizedContact = nil
            diagnostics = CaptureFlowDiagnostics(phases: ["draftCreated", "importNormalized"])
            updateValidationSurface(for: draft)
            try refreshMatchSurface(for: draft.id)
            return
        }

        let sourceCapture = SourceCaptureDraft(
            captureKind: .linkedInProfileURL,
            assetReference: url,
            originalFilename: "linkedin-url",
            mimeType: "text/uri-list",
            extractedText: "",
            rawSourceReference: url,
            importDiagnostics: service.diagnostics(for: url),
            confidenceScore: nil,
            importErrorCode: service.failureCode(for: url)
        )
        let importDiagnostics = service.diagnostics(for: url)
        let failureCode = service.failureCode(for: url)
        let draft = try store.createDraft(
            captureEntryPoint: .linkedInURL,
            processingState: .readyForReview,
            linkedInURL: url.trimmingCharacters(in: .whitespacesAndNewlines),
            importProvenance: .linkedInURL,
            importRawSourceText: url.trimmingCharacters(in: .whitespacesAndNewlines),
            importRawSourceReference: url,
            importDiagnostics: importDiagnostics,
            importErrorCode: failureCode,
            sourceCaptures: [sourceCapture]
        )
        currentDraft = draft
        diagnostics = CaptureFlowDiagnostics(
            phases: ["draftCreated", "importFailed"],
            validationFailures: DraftFinalizeValidator.validate(draft).failures,
            lastErrorCode: service.failureCode(for: url),
            lastErrorMessage: nil,
            lastErrorAt: .now
        )
        updateValidationSurface(for: draft)
        try refreshMatchSurface(for: draft.id)
        struct LinkedInImportError: Error {}
        throw LinkedInImportError()
    }

    func startPhoneContactImport(contact: CNContact, identifier: String) throws {
        try discardCurrentDraftIfNeeded()
        let result = PhoneContactImportMapper().map(contact: contact, contactIdentifier: identifier)
        let sourceCapture = SourceCaptureDraft(
            captureKind: .phoneContactCard,
            assetReference: result.source.rawSourceReference,
            originalFilename: identifier,
            mimeType: "application/vnd.apple.contact",
            extractedText: result.source.rawSourceText,
            rawSourceReference: result.source.rawSourceReference,
            importDiagnostics: result.source.diagnostics,
            confidenceScore: result.source.confidenceScore,
            importErrorCode: result.source.importErrorCode
        )
        let draft = try store.createDraft(
            captureEntryPoint: .phoneContact,
            processingState: .readyForReview,
            fullName: result.fullName,
            givenName: result.givenName,
            familyName: result.familyName,
            organizationName: result.organizationName,
            roleTitle: result.roleTitle,
            emailAddress: result.emailAddress,
            phoneNumber: result.phoneNumber,
            linkedInURL: result.linkedInURL,
            notes: result.notes,
            confidenceScore: result.source.confidenceScore,
            importProvenance: result.source.provenanceKind,
            importRawSourceText: result.source.rawSourceText,
            importRawSourceReference: result.source.rawSourceReference,
            importContactIdentifier: result.source.contactIdentifier,
            importDiagnostics: result.source.diagnostics,
            importConfidenceScore: result.source.confidenceScore,
            importErrorCode: result.source.importErrorCode,
            sourceCaptures: [sourceCapture]
        )
        currentDraft = draft
        finalizedContact = nil
        diagnostics = CaptureFlowDiagnostics(phases: ["draftCreated", "importNormalized"])
        updateValidationSurface(for: draft)
        try refreshMatchSurface(for: draft.id)
    }

    private func sourceCaptureKind(for entryPoint: CaptureEntryPoint) -> SourceCaptureKind {
        switch entryPoint {
        case .businessCard:
            return .businessCardImage
        case .eventBadge:
            return .eventBadgeImage
        case .quickAdd:
            return .manualQuickAdd
        case .emailSignature:
            return .emailSignatureText
        case .linkedInURL:
            return .linkedInProfileURL
        case .phoneContact:
            return .phoneContactCard
        }
    }
}
