import Foundation
import SwiftData

enum CaptureEntryPoint: String, Codable, CaseIterable, Sendable {
    case businessCard
    case eventBadge
    case quickAdd
    case emailSignature
    case linkedInURL
    case phoneContact
}

enum DraftProcessingState: String, Codable, CaseIterable, Sendable {
    case idle
    case processing
    case readyForReview
    case blocked
    case failed
    case finalized
}

@Model
final class ContactDraft {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var updatedAt: Date
    var finalizedAt: Date?
    var captureEntryPointRawValue: String
    var processingStateRawValue: String
    var fullName: String
    var givenName: String
    var familyName: String
    var organizationName: String
    var roleTitle: String
    var emailAddress: String
    var phoneNumber: String
    var linkedInURL: String
    var notes: String
    var confidenceScore: Double?
    var importProvenanceRawValue: String?
    var importRawSourceText: String
    var importRawSourceReference: String
    var importContactIdentifier: String?
    var importDiagnosticCodes: [String]
    var importConfidenceScore: Double?
    var importErrorCode: String?
    var lastValidationFailureCodes: [String]
    var lastProcessingErrorCode: String?
    var lastProcessingErrorMessage: String?
    var lastProcessingErrorAt: Date?

    @Relationship(deleteRule: .cascade, inverse: \EncounterDraft.contactDraft)
    var encounterDrafts: [EncounterDraft]

    @Relationship(deleteRule: .cascade, inverse: \SourceCaptureDraft.contactDraft)
    var sourceCaptures: [SourceCaptureDraft]

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        updatedAt: Date = .now,
        finalizedAt: Date? = nil,
        captureEntryPoint: CaptureEntryPoint,
        processingState: DraftProcessingState = .idle,
        fullName: String = "",
        givenName: String = "",
        familyName: String = "",
        organizationName: String = "",
        roleTitle: String = "",
        emailAddress: String = "",
        phoneNumber: String = "",
        linkedInURL: String = "",
        notes: String = "",
        confidenceScore: Double? = nil,
        importProvenance: ImportedSourceProvenanceKind? = nil,
        importRawSourceText: String = "",
        importRawSourceReference: String = "",
        importContactIdentifier: String? = nil,
        importDiagnostics: [ImportDiagnostic] = [],
        importConfidenceScore: Double? = nil,
        importErrorCode: String? = nil,
        lastValidationFailureCodes: [String] = [],
        lastProcessingErrorCode: String? = nil,
        lastProcessingErrorMessage: String? = nil,
        lastProcessingErrorAt: Date? = nil,
        encounterDrafts: [EncounterDraft] = [],
        sourceCaptures: [SourceCaptureDraft] = []
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.finalizedAt = finalizedAt
        self.captureEntryPointRawValue = captureEntryPoint.rawValue
        self.processingStateRawValue = processingState.rawValue
        self.fullName = fullName
        self.givenName = givenName
        self.familyName = familyName
        self.organizationName = organizationName
        self.roleTitle = roleTitle
        self.emailAddress = emailAddress
        self.phoneNumber = phoneNumber
        self.linkedInURL = linkedInURL
        self.notes = notes
        self.confidenceScore = confidenceScore
        self.importProvenanceRawValue = importProvenance?.rawValue
        self.importRawSourceText = importRawSourceText
        self.importRawSourceReference = importRawSourceReference
        self.importContactIdentifier = importContactIdentifier
        self.importDiagnosticCodes = importDiagnostics.map(\.rawValue)
        self.importConfidenceScore = importConfidenceScore
        self.importErrorCode = importErrorCode
        self.lastValidationFailureCodes = lastValidationFailureCodes
        self.lastProcessingErrorCode = lastProcessingErrorCode
        self.lastProcessingErrorMessage = lastProcessingErrorMessage
        self.lastProcessingErrorAt = lastProcessingErrorAt
        self.encounterDrafts = encounterDrafts
        self.sourceCaptures = sourceCaptures
    }

    var captureEntryPoint: CaptureEntryPoint {
        get { CaptureEntryPoint(rawValue: captureEntryPointRawValue) ?? .quickAdd }
        set { captureEntryPointRawValue = newValue.rawValue }
    }

    var processingState: DraftProcessingState {
        get { DraftProcessingState(rawValue: processingStateRawValue) ?? .idle }
        set { processingStateRawValue = newValue.rawValue }
    }

    var importProvenance: ImportedSourceProvenanceKind? {
        get { importProvenanceRawValue.flatMap(ImportedSourceProvenanceKind.init(rawValue:)) }
        set { importProvenanceRawValue = newValue?.rawValue }
    }

    var importDiagnostics: [ImportDiagnostic] {
        get { importDiagnosticCodes.compactMap(ImportDiagnostic.init(rawValue:)) }
        set { importDiagnosticCodes = newValue.map(\.rawValue) }
    }

    var trimmedFullName: String { fullName.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedGivenName: String { givenName.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedFamilyName: String { familyName.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedOrganizationName: String { organizationName.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedRoleTitle: String { roleTitle.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedEmailAddress: String { emailAddress.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedPhoneNumber: String { phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedLinkedInURL: String { linkedInURL.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedNotes: String { notes.trimmingCharacters(in: .whitespacesAndNewlines) }

    var hasAnyEncounterContext: Bool {
        encounterDrafts.contains { $0.hasMeaningfulContext }
    }

    func markUpdated(at date: Date = .now) {
        updatedAt = date
    }
}
