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

enum DraftMatchConfidenceBand: String, Codable, CaseIterable, Sendable {
    case none
    case low
    case medium
    case high
}

enum DraftMatchAttentionState: String, Codable, CaseIterable, Sendable {
    case none
    case autoMergeReady
    case ambiguousCandidates
}

enum DraftMatchReviewState: String, Codable, CaseIterable, Sendable {
    case noCandidates
    case autoMergeEligible
    case needsDecision
}

enum DraftMatchDecision: Codable, Equatable, Sendable {
    case undecided
    case keepSeparate
    case mergeIntoExisting(contactID: UUID)

    private enum CodingKeys: String, CodingKey {
        case kind
        case contactID
    }

    private enum Kind: String, Codable {
        case undecided
        case keepSeparate
        case mergeIntoExisting
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(Kind.self, forKey: .kind)
        switch kind {
        case .undecided:
            self = .undecided
        case .keepSeparate:
            self = .keepSeparate
        case .mergeIntoExisting:
            self = .mergeIntoExisting(contactID: try container.decode(UUID.self, forKey: .contactID))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .undecided:
            try container.encode(Kind.undecided, forKey: .kind)
        case .keepSeparate:
            try container.encode(Kind.keepSeparate, forKey: .kind)
        case .mergeIntoExisting(let contactID):
            try container.encode(Kind.mergeIntoExisting, forKey: .kind)
            try container.encode(contactID, forKey: .contactID)
        }
    }
}

struct ContactMatchReason: Codable, Equatable, Sendable {
    enum Kind: String, Codable, CaseIterable, Sendable {
        case nameExact
        case emailExact
        case linkedInExact
        case phoneExact
        case organizationName
        case sharedEventName
        case sharedLocationName
        case importedContactReference
    }

    let kind: Kind
    let label: String
}

struct ContactMatchCandidateSummary: Codable, Equatable, Sendable, Identifiable {
    let contactID: UUID
    let contactFullName: String
    let organizationName: String
    let confidenceBand: DraftMatchConfidenceBand
    let autoMergeEligible: Bool
    let score: Int
    let reasons: [ContactMatchReason]

    var id: UUID { contactID }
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
    var matchCandidatesData: Data
    var matchConfidenceBandRawValue: String
    var matchDecisionData: Data
    var matchAttentionStateRawValue: String
    var matchReviewStateRawValue: String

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
        matchCandidates: [ContactMatchCandidateSummary] = [],
        matchConfidenceBand: DraftMatchConfidenceBand = .none,
        matchDecision: DraftMatchDecision = .undecided,
        matchAttentionState: DraftMatchAttentionState = .none,
        matchReviewState: DraftMatchReviewState = .noCandidates,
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
        self.matchCandidatesData = Self.encodeMatchCandidates(matchCandidates)
        self.matchConfidenceBandRawValue = matchConfidenceBand.rawValue
        self.matchDecisionData = Self.encodeMatchDecision(matchDecision)
        self.matchAttentionStateRawValue = matchAttentionState.rawValue
        self.matchReviewStateRawValue = matchReviewState.rawValue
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

    var matchCandidates: [ContactMatchCandidateSummary] {
        get { Self.decodeMatchCandidates(from: matchCandidatesData) }
        set { matchCandidatesData = Self.encodeMatchCandidates(newValue) }
    }

    var matchConfidenceBand: DraftMatchConfidenceBand {
        get { DraftMatchConfidenceBand(rawValue: matchConfidenceBandRawValue) ?? .none }
        set { matchConfidenceBandRawValue = newValue.rawValue }
    }

    var matchDecision: DraftMatchDecision {
        get { Self.decodeMatchDecision(from: matchDecisionData) }
        set { matchDecisionData = Self.encodeMatchDecision(newValue) }
    }

    var matchAttentionState: DraftMatchAttentionState {
        get { DraftMatchAttentionState(rawValue: matchAttentionStateRawValue) ?? .none }
        set { matchAttentionStateRawValue = newValue.rawValue }
    }

    var matchReviewState: DraftMatchReviewState {
        get { DraftMatchReviewState(rawValue: matchReviewStateRawValue) ?? .noCandidates }
        set { matchReviewStateRawValue = newValue.rawValue }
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

    private static func encodeMatchCandidates(_ value: [ContactMatchCandidateSummary]) -> Data {
        (try? JSONEncoder().encode(value)) ?? Data("[]".utf8)
    }

    private static func decodeMatchCandidates(from data: Data) -> [ContactMatchCandidateSummary] {
        (try? JSONDecoder().decode([ContactMatchCandidateSummary].self, from: data)) ?? []
    }

    private static func encodeMatchDecision(_ value: DraftMatchDecision) -> Data {
        (try? JSONEncoder().encode(value)) ?? Data()
    }

    private static func decodeMatchDecision(from data: Data) -> DraftMatchDecision {
        guard data.isEmpty == false else { return .undecided }
        return (try? JSONDecoder().decode(DraftMatchDecision.self, from: data)) ?? .undecided
    }
}
