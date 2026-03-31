import Foundation
import SwiftData

struct ContactRecallQuery: Equatable {
    let text: String

    static func text(_ value: String) -> ContactRecallQuery {
        ContactRecallQuery(text: value)
    }

    var normalizedText: String {
        Self.normalize(text)
    }

    var terms: [String] {
        normalizedText
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
            .filter { !$0.isEmpty }
    }

    static func normalize(_ value: String) -> String {
        value
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

enum ContactRecallFilter: Equatable {
    case circleIDs([UUID])
    case eventIDs([UUID])
}

enum ContactRecallMatchDimension: String, Equatable, CaseIterable {
    case company
    case circle
    case event
    case location
    case notes
    case interest

    var label: String {
        switch self {
        case .company: return "Company"
        case .circle: return "Circle"
        case .event: return "Event"
        case .location: return "Location"
        case .notes: return "Notes"
        case .interest: return "Interest"
        }
    }

    var priority: Int {
        switch self {
        case .event: return 0
        case .interest: return 1
        case .circle: return 2
        case .company: return 3
        case .location: return 4
        case .notes: return 5
        }
    }
}

struct ContactRecallMatchReason: Equatable {
    let dimension: ContactRecallMatchDimension
    let label: String
    let matchedTerms: [String]
}

struct ContactRecallResult: Equatable, Identifiable {
    let id: UUID
    let contact: Contact
    let matchReasons: [ContactRecallMatchReason]
    let matchedTerms: [String]
    let recencyAnchor: Date?
}

enum ContactRecallEmptyStateReason: Equatable {
    case noMatches
}

enum ContactRecallSuggestedFallback: Equatable {
    case adjustFilters
    case recentPeople
}

struct ContactRecallDiagnostics: Equatable {
    let normalizedQuery: String
    let appliedFilters: [ContactRecallFilter]
    let emptyStateReason: ContactRecallEmptyStateReason
    let suggestedFallback: ContactRecallSuggestedFallback
}

enum ContactWorkspaceSort: String, Equatable {
    case lastEncounterDesc
    case nameAsc
}

struct ContactWorkspaceAppliedFilters: Equatable {
    let circleIDs: [UUID]
    let eventIDs: [UUID]
}

struct ContactWorkspaceQuery: Equatable {
    let text: String
    let appliedFilters: ContactWorkspaceAppliedFilters
    let sort: ContactWorkspaceSort
    let page: Int
    let pageSize: Int
    let selectedPersonID: UUID?

    init(
        text: String = "",
        circleIDs: [UUID] = [],
        eventIDs: [UUID] = [],
        sort: ContactWorkspaceSort = .lastEncounterDesc,
        page: Int = 1,
        pageSize: Int = 20,
        selectedPersonID: UUID? = nil
    ) {
        self.text = text
        self.appliedFilters = ContactWorkspaceAppliedFilters(circleIDs: circleIDs, eventIDs: eventIDs)
        self.sort = sort
        self.page = max(page, 1)
        self.pageSize = max(pageSize, 1)
        self.selectedPersonID = selectedPersonID
    }

    var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var recallFilters: [ContactRecallFilter] {
        var filters: [ContactRecallFilter] = []
        if appliedFilters.circleIDs.isEmpty == false {
            filters.append(.circleIDs(appliedFilters.circleIDs))
        }
        if appliedFilters.eventIDs.isEmpty == false {
            filters.append(.eventIDs(appliedFilters.eventIDs))
        }
        return filters
    }
}

struct ContactWorkspaceRow: Equatable, Identifiable {
    let id: UUID
    let displayName: String
    let organizationName: String
    let lastEncounterSummary: String
    let circleNames: [String]
    let matchReasons: [ContactRecallMatchReason]
    let matchedTerms: [String]
    let sortValue: Date?
}

struct ContactWorkspaceQuerySummary: Equatable {
    let query: String
    let appliedFilters: ContactWorkspaceAppliedFilters
    let sort: ContactWorkspaceSort
    let page: Int
    let pageSize: Int
    let totalCount: Int
    let selectedPersonID: UUID?
}

struct ContactWorkspacePagination: Equatable {
    let page: Int
    let pageSize: Int
    let totalCount: Int
    let totalPages: Int
    let hasPreviousPage: Bool
    let hasNextPage: Bool
}

enum ContactWorkspaceEmptyStateReasonCode: String, Equatable {
    case noMatches = "workspace.query.no_matches"
}

struct ContactWorkspaceEmptyState: Equatable {
    let reasonCode: ContactWorkspaceEmptyStateReasonCode
    let summary: String
    let appliedFilters: ContactWorkspaceAppliedFilters
}

struct ContactWorkspaceTimelineEntry: Equatable, Identifiable {
    let id: UUID
    let occurredAt: Date?
    let locationName: String
    let eventName: String
    let linkedEventName: String?
    let notes: String
    let sourceLabel: String?
    let sourceLabels: [String]
}

struct ContactWorkspaceSourceCaptureSummary: Equatable, Identifiable {
    let id: UUID
    let originalFilename: String
    let kind: SourceCaptureKind
    let remoteAssetID: String?
}

struct ContactWorkspaceContinuityProjection: Equatable {
    let sourceCaptures: [ContactWorkspaceSourceCaptureSummary]
}

struct ContactWorkspaceResult: Equatable {
    let rows: [ContactWorkspaceRow]
    let querySummary: ContactWorkspaceQuerySummary
    let pagination: ContactWorkspacePagination
    let emptyState: ContactWorkspaceEmptyState?
    let selectedPersonID: UUID?
    let selectedPersonTimeline: [ContactWorkspaceTimelineEntry]
    let selectedPersonContinuity: ContactWorkspaceContinuityProjection
}

enum ContactWorkspaceBulkCircleMembershipOperation: String, Equatable {
    case add
    case remove

    var isMember: Bool {
        switch self {
        case .add:
            return true
        case .remove:
            return false
        }
    }
}

struct ContactWorkspaceBulkCircleMembershipResult: Equatable {
    let updatedCount: Int
    let skippedCount: Int
    let circleID: UUID
    let operation: ContactWorkspaceBulkCircleMembershipOperation
}

struct ContactWorkspaceCSVExportRow: Equatable {
    static let headers = [
        "Full Name",
        "Organization",
        "Role Title",
        "Circles",
        "Last Encounter Date",
        "Last Encounter Event",
        "Last Encounter Location",
        "Notes"
    ]

    let fullName: String
    let organization: String
    let roleTitle: String
    let circles: String
    let lastEncounterDate: String
    let lastEncounterEvent: String
    let lastEncounterLocation: String
    let notes: String

    var values: [String] {
        [
            fullName,
            organization,
            roleTitle,
            circles,
            lastEncounterDate,
            lastEncounterEvent,
            lastEncounterLocation,
            notes
        ]
    }
}

struct ContactWorkspaceCSVExportArtifact: Equatable {
    let filename: String
    let headers: [String]
    let rows: [ContactWorkspaceCSVExportRow]
    let csv: String

    var rowCount: Int { rows.count }
    var columnCount: Int { headers.count }
}

struct DraftMatchCandidatesResult: Equatable {
    let candidates: [DraftMatchCandidate]
    let confidenceBand: DraftMatchConfidenceBand
    let suggestedDecision: DraftMatchDecision
    let availableDecisions: [DraftMatchDecision]
    let reviewState: DraftMatchReviewState
    let attentionState: DraftMatchAttentionState
}

struct DraftMatchCandidate: Equatable, Identifiable {
    let contact: Contact
    let confidenceBand: DraftMatchConfidenceBand
    let autoMergeEligible: Bool
    let reasons: [ContactMatchReason]
    let score: Int

    var id: UUID { contact.id }
}

@MainActor
final class RelationshipMemoryStore {
    struct EntitlementGateFailure: Error, Equatable {
        let code: EntitlementFailureCode
        let message: String
        let snapshot: EntitlementSnapshot
    }

    enum StoreError: Error, Equatable {
        case draftNotFound(UUID)
        case finalizeBlocked([DraftValidationFailure])
        case entitlementBlocked(EntitlementGateFailure)
        case contactNotFound(UUID)
        case circleNotFound(UUID)
        case eventNotFound(UUID)
        case encounterNotFound(UUID)
    }

    private let container: ModelContainer
    private let context: ModelContext
    private var entitlementSnapshotOverride: EntitlementSnapshot?

    init(inMemory: Bool = false, resetOnLaunch: Bool = false) throws {
        let schema = Schema([
            ContactDraft.self,
            EncounterDraft.self,
            SourceCaptureDraft.self,
            Contact.self,
            Encounter.self,
            SourceCapture.self,
            Circle.self,
            Event.self,
        ])

        if inMemory {
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            container = try ModelContainer(for: schema, configurations: [configuration])
        } else {
            let configuration = try Self.diskConfiguration(schema: schema, resetOnLaunch: resetOnLaunch)
            container = try ModelContainer(for: schema, configurations: [configuration])
        }

        context = ModelContext(container)
        context.autosaveEnabled = false
    }

    func setEntitlementSnapshot(_ snapshot: EntitlementSnapshot?) {
        entitlementSnapshotOverride = snapshot
    }

    func fetchEntitlementSnapshot() throws -> EntitlementSnapshot {
        try effectiveEntitlementSnapshot()
    }

    func createDraft(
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
        encounterDrafts: [EncounterDraft] = [],
        sourceCaptures: [SourceCaptureDraft] = []
    ) throws -> ContactDraft {
        let draft = ContactDraft(
            captureEntryPoint: captureEntryPoint,
            processingState: processingState,
            fullName: fullName,
            givenName: givenName,
            familyName: familyName,
            organizationName: organizationName,
            roleTitle: roleTitle,
            emailAddress: emailAddress,
            phoneNumber: phoneNumber,
            linkedInURL: linkedInURL,
            notes: notes,
            confidenceScore: confidenceScore,
            importProvenance: importProvenance,
            importRawSourceText: importRawSourceText,
            importRawSourceReference: importRawSourceReference,
            importContactIdentifier: importContactIdentifier,
            importDiagnostics: importDiagnostics,
            importConfidenceScore: importConfidenceScore,
            importErrorCode: importErrorCode
        )

        encounterDrafts.forEach {
            $0.contactDraft = draft
            draft.encounterDrafts.append($0)
        }

        sourceCaptures.forEach {
            $0.contactDraft = draft
            draft.sourceCaptures.append($0)
        }

        context.insert(draft)
        let result = try refreshMatchState(forDraftID: draft.id)
        try persistDecisionIfNeeded(for: draft, using: result)
        try save()
        return draft
    }

    func updateDraft(
        id: UUID,
        processingState: DraftProcessingState? = nil,
        fullName: String? = nil,
        givenName: String? = nil,
        familyName: String? = nil,
        organizationName: String? = nil,
        roleTitle: String? = nil,
        emailAddress: String? = nil,
        phoneNumber: String? = nil,
        linkedInURL: String? = nil,
        notes: String? = nil,
        confidenceScore: Double?? = nil,
        lastProcessingErrorCode: String?? = nil,
        lastProcessingErrorMessage: String?? = nil,
        lastProcessingErrorAt: Date?? = nil,
        validationFailures: [DraftValidationFailure]? = nil
    ) throws -> ContactDraft {
        let draft = try fetchDraft(id: id)

        if let processingState { draft.processingState = processingState }
        if let fullName { draft.fullName = fullName }
        if let givenName { draft.givenName = givenName }
        if let familyName { draft.familyName = familyName }
        if let organizationName { draft.organizationName = organizationName }
        if let roleTitle { draft.roleTitle = roleTitle }
        if let emailAddress { draft.emailAddress = emailAddress }
        if let phoneNumber { draft.phoneNumber = phoneNumber }
        if let linkedInURL { draft.linkedInURL = linkedInURL }
        if let notes { draft.notes = notes }
        if let confidenceScore { draft.confidenceScore = confidenceScore }
        if let lastProcessingErrorCode { draft.lastProcessingErrorCode = lastProcessingErrorCode }
        if let lastProcessingErrorMessage { draft.lastProcessingErrorMessage = lastProcessingErrorMessage }
        if let lastProcessingErrorAt { draft.lastProcessingErrorAt = lastProcessingErrorAt }
        if let validationFailures { draft.lastValidationFailureCodes = validationFailures.map(\.rawValue) }

        draft.markUpdated()
        let result = try refreshMatchState(forDraftID: id)
        try persistDecisionIfNeeded(for: draft, using: result)
        try save()
        return draft
    }

    func loadUnfinishedDrafts() throws -> [ContactDraft] {
        try fetchAllDrafts().filter { $0.finalizedAt == nil }
    }

    func matchCandidates(forDraftID id: UUID) throws -> DraftMatchCandidatesResult {
        let draft = try fetchDraft(id: id)
        let contacts = try fetchContacts().filter { $0.id != draft.id }
        let candidates = contacts
            .compactMap { contact -> DraftMatchCandidate? in
                let evaluation = evaluateMatch(for: draft, against: contact)
                guard evaluation.score > 0 else { return nil }
                return DraftMatchCandidate(
                    contact: contact,
                    confidenceBand: evaluation.confidenceBand,
                    autoMergeEligible: evaluation.autoMergeEligible,
                    reasons: evaluation.reasons,
                    score: evaluation.score
                )
            }
            .sorted(by: sortMatchCandidate)

        let topBand = candidates.first?.confidenceBand ?? .none
        let reviewState: DraftMatchReviewState
        let attentionState: DraftMatchAttentionState
        let suggestedDecision: DraftMatchDecision

        if candidates.isEmpty {
            reviewState = .noCandidates
            attentionState = .none
            suggestedDecision = draft.matchDecision == .keepSeparate ? .keepSeparate : .undecided
        } else if candidates.count == 1, candidates[0].autoMergeEligible {
            reviewState = .autoMergeEligible
            attentionState = .autoMergeReady
            suggestedDecision = .mergeIntoExisting(contactID: candidates[0].contact.id)
        } else if candidates.count > 1 {
            reviewState = .needsDecision
            attentionState = .ambiguousCandidates
            suggestedDecision = .undecided
        } else {
            reviewState = .noCandidates
            attentionState = .none
            suggestedDecision = .undecided
        }

        let availableDecisions = availableDecisions(for: candidates)
        let summaryCandidates = candidates.map(summary(for:))
        draft.matchCandidates = summaryCandidates
        draft.matchConfidenceBand = topBand
        draft.matchReviewState = reviewState
        draft.matchAttentionState = attentionState
        draft.markUpdated()

        if reviewState == .autoMergeEligible, draft.matchDecision == .undecided {
            draft.matchDecision = suggestedDecision
        } else if reviewState == .noCandidates, draft.matchDecision != .keepSeparate {
            draft.matchDecision = .undecided
        } else if reviewState == .needsDecision,
                  case .mergeIntoExisting(let contactID) = draft.matchDecision,
                  availableDecisions.contains(.mergeIntoExisting(contactID: contactID)) == false {
            draft.matchDecision = .undecided
        }

        try save()
        return DraftMatchCandidatesResult(
            candidates: candidates,
            confidenceBand: topBand,
            suggestedDecision: suggestedDecision,
            availableDecisions: availableDecisions,
            reviewState: reviewState,
            attentionState: attentionState
        )
    }

    func setMatchDecision(_ decision: DraftMatchDecision, forDraftID id: UUID) throws {
        let draft = try fetchDraft(id: id)
        let result = try matchCandidates(forDraftID: id)
        guard result.availableDecisions.contains(decision) || decision == .undecided else {
            draft.matchDecision = .undecided
            draft.markUpdated()
            try save()
            return
        }
        draft.matchDecision = decision
        draft.markUpdated()
        try save()
    }

    func finalizeDraft(id: UUID) throws -> Contact {
        let draft = try fetchDraft(id: id)
        let result = try matchCandidates(forDraftID: id)
        try persistDecisionIfNeeded(for: draft, using: result)
        let validation = DraftFinalizeValidator.validate(draft)

        guard validation.isValid else {
            draft.processingState = .blocked
            draft.lastValidationFailureCodes = validation.failures.map(\.rawValue)
            if validation.failures.contains(.ambiguousMatchDecisionRequired) {
                draft.lastProcessingErrorCode = DraftValidationFailure.ambiguousMatchDecisionRequired.rawValue
                draft.lastProcessingErrorMessage = DraftValidationFailure.ambiguousMatchDecisionRequired.description
                draft.lastProcessingErrorAt = .now
            }
            draft.markUpdated()
            try save()
            throw StoreError.finalizeBlocked(validation.failures)
        }

        if case .keepSeparate = draft.matchDecision {
            let snapshot = try effectiveEntitlementSnapshot()
            if let failure = entitlementGateFailure(for: snapshot) {
                try persistEntitlementBlock(failure, for: draft)
                throw StoreError.entitlementBlocked(failure)
            }
        } else if case .undecided = draft.matchDecision {
            let snapshot = try effectiveEntitlementSnapshot()
            if let failure = entitlementGateFailure(for: snapshot) {
                try persistEntitlementBlock(failure, for: draft)
                throw StoreError.entitlementBlocked(failure)
            }
        }

        let finalizedContact: Contact
        switch draft.matchDecision {
        case .mergeIntoExisting(let contactID):
            finalizedContact = try mergeDraft(draft, into: requireContact(id: contactID))
        case .keepSeparate, .undecided:
            finalizedContact = try createContact(from: draft, mergeDiagnostics: ContactMergeDiagnostics(
                outcome: .keptSeparate,
                mergedDraftID: nil,
                matchedContactID: result.candidates.first?.contact.id,
                recordedAt: .now
            ))
        }

        draft.processingState = .finalized
        draft.finalizedAt = .now
        draft.lastValidationFailureCodes = []
        draft.lastProcessingErrorCode = nil
        draft.lastProcessingErrorMessage = nil
        draft.lastProcessingErrorAt = nil
        draft.markUpdated()
        try save()
        return finalizedContact
    }

    private func createContact(from draft: ContactDraft, mergeDiagnostics: ContactMergeDiagnostics?) throws -> Contact {
        let contact = Contact(
            id: draft.id,
            createdAt: draft.createdAt,
            updatedAt: .now,
            fullName: resolvedFullName(for: draft),
            givenName: draft.trimmedGivenName,
            familyName: draft.trimmedFamilyName,
            organizationName: draft.trimmedOrganizationName,
            roleTitle: draft.trimmedRoleTitle,
            emailAddress: draft.trimmedEmailAddress,
            phoneNumber: draft.trimmedPhoneNumber,
            linkedInURL: draft.trimmedLinkedInURL,
            notes: draft.trimmedNotes,
            syncMetadata: SyncRecordMetadata(
                recordID: draft.id,
                entityType: .contact,
                remoteRecordID: nil,
                state: .pendingUpload,
                pendingAssetCount: draft.sourceCaptures.count,
                lastAttemptedAt: nil,
                lastSyncedAt: nil,
                retryCount: 0,
                lastFailure: nil
            ),
            interestTags: Self.extractInterestTags(from: draft.trimmedNotes),
            mergeDiagnostics: mergeDiagnostics
        )
        context.insert(contact)
        try appendDraftHistory(draft, to: contact)
        return contact
    }

    private func mergeDraft(_ draft: ContactDraft, into contact: Contact) throws -> Contact {
        if contact.organizationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            contact.organizationName = draft.trimmedOrganizationName
        }
        if contact.roleTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            contact.roleTitle = draft.trimmedRoleTitle
        }
        if contact.emailAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            contact.emailAddress = draft.trimmedEmailAddress
        }
        if contact.phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            contact.phoneNumber = draft.trimmedPhoneNumber
        }
        if contact.linkedInURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            contact.linkedInURL = draft.trimmedLinkedInURL
        }
        if contact.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            contact.notes = draft.trimmedNotes
        }

        try appendDraftHistory(draft, to: contact)
        contact.interestTags = Array(Set(contact.interestTags + Self.extractInterestTags(from: draft.trimmedNotes))).sorted()
        contact.mergeDiagnostics = ContactMergeDiagnostics(
            outcome: .mergedIntoExisting,
            mergedDraftID: draft.id,
            matchedContactID: contact.id,
            recordedAt: .now
        )
        contact.updatedAt = .now
        return contact
    }

    private func appendDraftHistory(_ draft: ContactDraft, to contact: Contact) throws {
        for encounterDraft in draft.encounterDrafts {
            let linkedEvent = try resolveEventForFinalize(from: encounterDraft)
            let encounter = Encounter(
                occurredAt: encounterDraft.occurredAt,
                locationName: encounterDraft.trimmedLocationName,
                eventName: encounterDraft.trimmedEventName,
                notes: encounterDraft.trimmedNotes,
                contact: contact,
                eventRecord: linkedEvent,
                interestTags: Self.extractInterestTags(from: encounterDraft.trimmedNotes)
            )
            context.insert(encounter)
            contact.encounters.append(encounter)
            linkedEvent?.encounters.append(encounter)
        }

        for sourceCaptureDraft in draft.sourceCaptures {
            let sourceCapture = SourceCapture(
                id: sourceCaptureDraft.id,
                createdAt: sourceCaptureDraft.createdAt,
                captureKind: sourceCaptureDraft.captureKind,
                assetReference: sourceCaptureDraft.assetReference,
                originalFilename: sourceCaptureDraft.originalFilename,
                mimeType: sourceCaptureDraft.mimeType,
                extractedText: sourceCaptureDraft.extractedText,
                rawSourceReference: sourceCaptureDraft.rawSourceReference,
                importDiagnostics: sourceCaptureDraft.importDiagnostics,
                confidenceScore: sourceCaptureDraft.confidenceScore,
                importErrorCode: sourceCaptureDraft.importErrorCode,
                contact: contact
            )
            context.insert(sourceCapture)
            contact.sourceCaptures.append(sourceCapture)
        }

        contact.syncMetadata = makeInitialSyncMetadata(for: contact)
    }

    private func persistDecisionIfNeeded(for draft: ContactDraft, using result: DraftMatchCandidatesResult) throws {
        if result.reviewState == .autoMergeEligible, draft.matchDecision == .undecided {
            draft.matchDecision = result.suggestedDecision
        }
        if result.reviewState == .noCandidates {
            draft.matchDecision = .undecided
        }
        draft.lastValidationFailureCodes = DraftFinalizeValidator.validate(draft).failures.map(\.rawValue)
        draft.markUpdated()
        try save()
    }

    private func summary(for candidate: DraftMatchCandidate) -> ContactMatchCandidateSummary {
        ContactMatchCandidateSummary(
            contactID: candidate.contact.id,
            contactFullName: candidate.contact.fullName,
            organizationName: candidate.contact.organizationName,
            confidenceBand: candidate.confidenceBand,
            autoMergeEligible: candidate.autoMergeEligible,
            score: candidate.score,
            reasons: candidate.reasons
        )
    }

    private func availableDecisions(for candidates: [DraftMatchCandidate]) -> [DraftMatchDecision] {
        var decisions = [DraftMatchDecision.keepSeparate]
        decisions.append(contentsOf: candidates.map { .mergeIntoExisting(contactID: $0.contact.id) })
        return decisions
    }

    private func sortMatchCandidate(lhs: DraftMatchCandidate, rhs: DraftMatchCandidate) -> Bool {
        if lhs.score != rhs.score { return lhs.score > rhs.score }
        if lhs.reasons.count != rhs.reasons.count { return lhs.reasons.count > rhs.reasons.count }
        if lhs.contact.mostRecentEncounterAt != rhs.contact.mostRecentEncounterAt {
            return (lhs.contact.mostRecentEncounterAt ?? .distantPast) > (rhs.contact.mostRecentEncounterAt ?? .distantPast)
        }
        return lhs.contact.fullName.localizedCaseInsensitiveCompare(rhs.contact.fullName) == .orderedAscending
    }

    private func evaluateMatch(for draft: ContactDraft, against contact: Contact) -> (score: Int, confidenceBand: DraftMatchConfidenceBand, autoMergeEligible: Bool, reasons: [ContactMatchReason]) {
        var score = 0
        var reasons: [ContactMatchReason] = []

        func add(_ kind: ContactMatchReason.Kind, _ label: String, score delta: Int) {
            guard reasons.contains(where: { $0.kind == kind }) == false else { return }
            reasons.append(ContactMatchReason(kind: kind, label: label))
            score += delta
        }

        let draftEmail = normalizeIdentifier(draft.trimmedEmailAddress)
        let contactEmail = normalizeIdentifier(contact.emailAddress)
        if !draftEmail.isEmpty, draftEmail == contactEmail {
            add(.emailExact, "Email exact", score: 120)
        }

        let draftLinkedIn = normalizeURL(draft.trimmedLinkedInURL)
        let contactLinkedIn = normalizeURL(contact.linkedInURL)
        if !draftLinkedIn.isEmpty, draftLinkedIn == contactLinkedIn {
            add(.linkedInExact, "LinkedIn exact", score: 110)
        }

        let draftPhone = normalizePhone(draft.trimmedPhoneNumber)
        let contactPhone = normalizePhone(contact.phoneNumber)
        if !draftPhone.isEmpty, draftPhone == contactPhone {
            add(.phoneExact, "Phone exact", score: 100)
        }

        if let reference = draft.importContactIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines), !reference.isEmpty,
           contact.sourceCaptures.contains(where: { $0.assetReference.caseInsensitiveCompare("contacts://\(reference)") == .orderedSame }) {
            add(.importedContactReference, "Imported contact reference", score: 100)
        }

        if namesLikelyMatch(draft: draft, contact: contact) {
            add(.nameExact, "Name exact", score: 45)
        }

        let organizationName = ContactRecallQuery.normalize(draft.trimmedOrganizationName)
        if !organizationName.isEmpty, organizationName == ContactRecallQuery.normalize(contact.organizationName) {
            add(.organizationName, "Organization", score: 20)
        }

        let draftEventNames = Set(draft.encounterDrafts.map { ContactRecallQuery.normalize($0.trimmedEventName) }.filter { !$0.isEmpty })
        let contactEventNames = Set(contact.encounters.map { ContactRecallQuery.normalize($0.eventName) }.filter { !$0.isEmpty })
        if draftEventNames.isEmpty == false, draftEventNames.intersection(contactEventNames).isEmpty == false {
            add(.sharedEventName, "Shared event", score: 12)
        }

        let draftLocations = Set(draft.encounterDrafts.map { ContactRecallQuery.normalize($0.trimmedLocationName) }.filter { !$0.isEmpty })
        let contactLocations = Set(contact.encounters.map { ContactRecallQuery.normalize($0.locationName) }.filter { !$0.isEmpty })
        if draftLocations.isEmpty == false, draftLocations.intersection(contactLocations).isEmpty == false {
            add(.sharedLocationName, "Shared location", score: 8)
        }

        let confidenceBand: DraftMatchConfidenceBand
        let autoMergeEligible: Bool
        if score >= 150 {
            confidenceBand = .high
            autoMergeEligible = reasons.contains(where: { [.emailExact, .linkedInExact, .phoneExact, .importedContactReference].contains($0.kind) })
        } else if score >= 55 {
            confidenceBand = .medium
            autoMergeEligible = false
        } else if score > 0 {
            confidenceBand = .low
            autoMergeEligible = false
        } else {
            confidenceBand = .none
            autoMergeEligible = false
        }

        return (score, confidenceBand, autoMergeEligible, reasons)
    }

    private func namesLikelyMatch(draft: ContactDraft, contact: Contact) -> Bool {
        let draftName = ContactRecallQuery.normalize(resolvedFullName(for: draft))
        let contactName = ContactRecallQuery.normalize(contact.fullName)
        return !draftName.isEmpty && draftName == contactName
    }

    private func normalizeIdentifier(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func normalizePhone(_ value: String) -> String {
        value.filter(\.isNumber)
    }

    private func normalizeURL(_ value: String) -> String {
        value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: "http://", with: "https://")
            .replacingOccurrences(of: "www.", with: "")
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    func fetchContact(id: UUID) throws -> Contact? {
        try fetchContacts().first(where: { $0.id == id })
    }

    func syncMetadata(forDraftID id: UUID) throws -> SyncRecordMetadata? {
        _ = try fetchDraft(id: id)
        return nil
    }

    func syncMetadata(forContactID id: UUID) throws -> SyncRecordMetadata? {
        try requireContact(id: id).syncMetadata
    }

    func pendingSyncRecords() throws -> [SyncQueueRecord] {
        let circlesByID = try circleLookupByID()
        return try fetchContacts()
            .compactMap { try makeSyncQueueRecord(for: $0, circlesByID: circlesByID) }
            .filter { record in
                switch record.metadata.state {
                case .pendingUpload, .uploadingAssets, .uploadingRecord:
                    return true
                case .synced, .needsAttention:
                    return false
                }
            }
            .sorted { lhs, rhs in
                let leftDate = lhs.metadata.lastAttemptedAt ?? .distantPast
                let rightDate = rhs.metadata.lastAttemptedAt ?? .distantPast
                if leftDate != rightDate { return leftDate < rightDate }
                return lhs.recordID.uuidString < rhs.recordID.uuidString
            }
    }

    func failedSyncRecords() throws -> [SyncQueueRecord] {
        let circlesByID = try circleLookupByID()
        return try fetchContacts()
            .compactMap { try makeSyncQueueRecord(for: $0, circlesByID: circlesByID) }
            .filter { $0.metadata.state == .needsAttention }
    }

    func latestSuccessfulSyncAt() throws -> Date? {
        try fetchContacts()
            .compactMap { $0.syncMetadata?.lastSyncedAt }
            .max()
    }

    func markSyncPhase(
        recordID: UUID,
        entityType: SyncEntityType,
        state: SyncRecordState,
        phase: SyncPhase,
        attemptedAt: Date
    ) throws {
        try updateSyncMetadata(for: recordID, entityType: entityType) { metadata in
            metadata.state = state
            metadata.lastAttemptedAt = attemptedAt
            if phase == .assetUpload {
                metadata.pendingAssetCount = metadata.pendingAssetCount
            }
        }
    }

    func recordSyncFailure(
        for recordID: UUID,
        entityType: SyncEntityType,
        phase: SyncPhase,
        code: String,
        message: String,
        at failedAt: Date
    ) throws {
        try updateSyncMetadata(for: recordID, entityType: entityType) { metadata in
            metadata.state = .needsAttention
            metadata.lastAttemptedAt = failedAt
            metadata.retryCount += 1
            metadata.lastFailure = SyncFailureSummary(phase: phase, code: code, message: message, failedAt: failedAt)
        }
    }

    func markSyncSuccess(
        for recordID: UUID,
        entityType: SyncEntityType,
        remoteRecordID: String,
        syncedAt: Date
    ) throws {
        if entityType == .contact {
            let contact = try requireContact(id: recordID)
            for sourceCapture in contact.sourceCaptures where (sourceCapture.remoteAssetID ?? "").isEmpty {
                sourceCapture.remoteAssetID = "uploaded-\(sourceCapture.id.uuidString.lowercased())"
            }
        }
        try updateSyncMetadata(for: recordID, entityType: entityType) { metadata in
            metadata.state = .synced
            metadata.remoteRecordID = remoteRecordID
            metadata.lastAttemptedAt = syncedAt
            metadata.lastSyncedAt = syncedAt
            metadata.pendingAssetCount = 0
            metadata.lastFailure = nil
        }
    }

    func syncPayload(for recordID: UUID, assetRemoteIDs: [String]) throws -> SyncRecordPayload {
        let contact = try requireContact(id: recordID)
        let metadata = contact.syncMetadata ?? makeInitialSyncMetadata(for: contact)
        return try makeSyncRecordPayload(
            for: contact,
            metadata: metadata,
            assetRemoteIDs: assetRemoteIDs,
            circlesByID: circleLookupByID()
        )
    }

    func save(circle: Circle) throws {
        context.insert(circle)
        circle.markUpdated()
        try save()
    }

    func save(event: Event) throws {
        context.insert(event)
        event.markUpdated()
        try save()
    }

    func fetchCircles() throws -> [Circle] {
        let descriptor = FetchDescriptor<Circle>()
        return try context.fetch(descriptor).sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    func fetchEvents() throws -> [Event] {
        let descriptor = FetchDescriptor<Event>()
        return try context.fetch(descriptor).sorted {
            $0.updatedAt > $1.updatedAt
        }
    }

    func addContact(_ contact: Contact, to circle: Circle) throws {
        try setMembership(contactID: contact.id, circleID: circle.id, isMember: true)
    }

    func setMembership(contactID: UUID, circleID: UUID, isMember: Bool) throws {
        let persistedContact = try requireContact(id: contactID)
        let persistedCircle = try requireCircle(id: circleID)
        _ = try updateMembership(for: persistedContact, circle: persistedCircle, isMember: isMember)
        persistedCircle.markUpdated()
        try save()
    }

    func updateCircle(id: UUID, name: String, emoji: String, notes: String) throws {
        let circle = try requireCircle(id: id)
        circle.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        circle.emoji = emoji.trimmingCharacters(in: .whitespacesAndNewlines)
        circle.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        circle.markUpdated()
        try save()
    }

    func deleteCircle(id: UUID) throws {
        let circle = try requireCircle(id: id)
        let members = try fetchMembers(in: id)
        for member in members {
            _ = try updateMembership(for: member, circle: circle, isMember: false)
        }
        context.delete(circle)
        try save()
    }

    func applyBulkCircleMembership(
        selectedContactIDs: [UUID],
        circleID: UUID,
        operation: ContactWorkspaceBulkCircleMembershipOperation
    ) throws -> ContactWorkspaceBulkCircleMembershipResult {
        let persistedCircle = try requireCircle(id: circleID)
        let persistedContacts = try selectedContactIDs.map(requireContact(id:))

        var updatedCount = 0
        var skippedCount = 0
        for contact in persistedContacts {
            let didUpdate = try updateMembership(for: contact, circle: persistedCircle, isMember: operation.isMember)
            if didUpdate {
                updatedCount += 1
            } else {
                skippedCount += 1
            }
        }

        if updatedCount > 0 {
            persistedCircle.markUpdated()
            try save()
        }

        return ContactWorkspaceBulkCircleMembershipResult(
            updatedCount: updatedCount,
            skippedCount: skippedCount,
            circleID: persistedCircle.id,
            operation: operation
        )
    }

    func linkMostRecentEncounter(for contact: Contact, to event: Event) throws {
        let persistedContact = try requireContact(id: contact.id)
        guard let encounter = persistedContact.encounters.sorted(by: Self.encounterSortDescending).first else {
            throw StoreError.encounterNotFound(contact.id)
        }
        let persistedEvent = try requireEvent(id: event.id)
        encounter.eventRecord = persistedEvent
        if encounter.eventName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            encounter.eventName = persistedEvent.name
        }
        if persistedEvent.encounters.contains(where: { $0.id == encounter.id }) == false {
            persistedEvent.encounters.append(encounter)
        }
        persistedEvent.markUpdated()
        persistedContact.updatedAt = .now
        try save()
    }

    func recordEncounter(
        for contactID: UUID,
        occurredAt: Date?,
        locationName: String,
        eventName: String,
        notes: String,
        eventID: UUID? = nil
    ) throws {
        let contact = try requireContact(id: contactID)
        let linkedEvent = try eventID.map(requireEvent(id:))
        let encounter = Encounter(
            occurredAt: occurredAt,
            locationName: locationName.trimmingCharacters(in: .whitespacesAndNewlines),
            eventName: eventName.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            contact: contact,
            eventRecord: linkedEvent,
            interestTags: Self.extractInterestTags(from: notes)
        )
        context.insert(encounter)
        contact.encounters.append(encounter)
        contact.interestTags = Array(Set(contact.interestTags + encounter.interestTags)).sorted()
        if let linkedEvent {
            linkedEvent.encounters.append(encounter)
            linkedEvent.markUpdated()
        }
        contact.updatedAt = .now
        try save()
    }

    func fetchRecentContacts(limit: Int) throws -> [Contact] {
        let contacts = try fetchContacts()
        return contacts
            .sorted(by: Self.contactRecencySort)
            .prefix(limit)
            .map { $0 }
    }

    func fetchMembers(in circleID: UUID) throws -> [Contact] {
        let members = try fetchContacts().filter { $0.circleIDs.contains(circleID) }
        return members.sorted { lhs, rhs in
            lhs.fullName.localizedCaseInsensitiveCompare(rhs.fullName) == .orderedAscending
        }
    }

    func fetchCircleSummaries() throws -> [CircleSummary] {
        try fetchCircles().map { circle in
            CircleSummary(
                id: circle.id,
                name: circle.name,
                emoji: circle.emoji,
                notes: circle.notes,
                memberCount: try fetchMembers(in: circle.id).count,
                smartRuleSeedSummary: Self.smartRuleSeedSummary(from: circle.smartRuleSeedMetadata)
            )
        }
    }

    func deleteDraft(id: UUID) throws {
        let draft = try fetchDraft(id: id)
        context.delete(draft)
        try save()
    }

    private func save() throws {
        try context.save()
    }

    private func fetchAllDrafts() throws -> [ContactDraft] {
        let descriptor = FetchDescriptor<ContactDraft>()
        return try context.fetch(descriptor).sorted {
            $0.updatedAt > $1.updatedAt
        }
    }

    func fetchDraft(id: UUID) throws -> ContactDraft {
        guard let draft = try fetchAllDrafts().first(where: { $0.id == id }) else {
            throw StoreError.draftNotFound(id)
        }
        return draft
    }

    func fetchContacts() throws -> [Contact] {
        let descriptor = FetchDescriptor<Contact>()
        return try context.fetch(descriptor).sorted {
            $0.createdAt > $1.createdAt
        }
    }

    private func effectiveEntitlementSnapshot() throws -> EntitlementSnapshot {
        let finalizedContactCount = (try fetchContacts()).count
        let baseSnapshot = entitlementSnapshotOverride ?? EntitlementSnapshot.defaultFreeTier(usedContacts: finalizedContactCount)
        return baseSnapshot.projectingContactUsage(usedCount: finalizedContactCount)
    }

    private func entitlementGateFailure(for snapshot: EntitlementSnapshot) -> EntitlementGateFailure? {
        guard let code = snapshot.blockedCreationFailureCode,
              let message = snapshot.blockedCreateMessage else {
            return nil
        }

        return EntitlementGateFailure(code: code, message: message, snapshot: snapshot)
    }

    private func persistEntitlementBlock(_ failure: EntitlementGateFailure, for draft: ContactDraft) throws {
        draft.processingState = .blocked
        draft.lastValidationFailureCodes = []
        draft.lastProcessingErrorCode = failure.code.rawValue
        draft.lastProcessingErrorMessage = failure.message
        draft.lastProcessingErrorAt = .now
        draft.markUpdated()
        try save()
    }

    func fetchContacts(matching query: ContactRecallQuery, filters: [ContactRecallFilter] = []) throws -> [ContactRecallResult] {
        let circlesByID = Dictionary(uniqueKeysWithValues: try fetchCircles().map { ($0.id, $0) })
        let eventsByID = Dictionary(uniqueKeysWithValues: try fetchEvents().map { ($0.id, $0) })
        let normalizedTerms = query.terms

        return try fetchContacts()
            .filter { contact in Self.matches(filters: filters, for: contact) }
            .compactMap { contact in
                self.makeRecallResult(for: contact, normalizedTerms: normalizedTerms, circlesByID: circlesByID, eventsByID: eventsByID)
            }
            .sorted(by: Self.recallResultSort)
    }

    func recallDiagnostics(for query: ContactRecallQuery, filters: [ContactRecallFilter] = []) throws -> ContactRecallDiagnostics? {
        let results = try fetchContacts(matching: query, filters: filters)
        guard results.isEmpty else { return nil }
        return ContactRecallDiagnostics(
            normalizedQuery: query.normalizedText,
            appliedFilters: filters,
            emptyStateReason: .noMatches,
            suggestedFallback: .adjustFilters
        )
    }

    func fetchWorkspace(query: ContactWorkspaceQuery = ContactWorkspaceQuery()) throws -> ContactWorkspaceResult {
        let circlesByID = try circleLookupByID()
        let filteredContacts = try fetchContacts().filter { Self.matches(filters: query.recallFilters, for: $0) }

        let matchedContacts: [(contact: Contact, matchReasons: [ContactRecallMatchReason], matchedTerms: [String])]
        if query.trimmedText.isEmpty {
            matchedContacts = filteredContacts.map { ($0, [], []) }
        } else {
            let recallResults = try fetchContacts(matching: .text(query.trimmedText), filters: query.recallFilters)
            let recallByID = Dictionary(uniqueKeysWithValues: recallResults.map { ($0.id, $0) })
            matchedContacts = filteredContacts.compactMap { contact in
                guard let recallResult = recallByID[contact.id] else { return nil }
                return (contact, recallResult.matchReasons, recallResult.matchedTerms)
            }
        }

        let sortedMatches = matchedContacts.sorted { lhs, rhs in
            Self.workspaceContactSort(lhs: lhs.contact, rhs: rhs.contact, sort: query.sort)
        }

        let allRows = sortedMatches.map {
            self.makeWorkspaceRow(
                for: $0.contact,
                matchReasons: $0.matchReasons,
                matchedTerms: $0.matchedTerms,
                circlesByID: circlesByID
            )
        }

        let totalCount = allRows.count
        let pagination = Self.makeWorkspacePagination(page: query.page, pageSize: query.pageSize, totalCount: totalCount)
        let pageStart = max((pagination.page - 1) * pagination.pageSize, 0)
        let pageEnd = min(pageStart + pagination.pageSize, totalCount)
        let pageRows = pageStart < pageEnd ? Array(allRows[pageStart..<pageEnd]) : []

        let selectedContact = query.selectedPersonID.flatMap { selectedID in
            sortedMatches.first(where: { $0.contact.id == selectedID })?.contact
        }

        let querySummary = ContactWorkspaceQuerySummary(
            query: query.trimmedText,
            appliedFilters: query.appliedFilters,
            sort: query.sort,
            page: pagination.page,
            pageSize: pagination.pageSize,
            totalCount: totalCount,
            selectedPersonID: selectedContact?.id
        )

        return ContactWorkspaceResult(
            rows: pageRows,
            querySummary: querySummary,
            pagination: pagination,
            emptyState: totalCount == 0
                ? ContactWorkspaceEmptyState(
                    reasonCode: .noMatches,
                    summary: "No contacts matched the current all-contacts workspace filters.",
                    appliedFilters: query.appliedFilters
                )
                : nil,
            selectedPersonID: selectedContact?.id,
            selectedPersonTimeline: selectedContact.map(makeWorkspaceTimeline(for:)) ?? [],
            selectedPersonContinuity: selectedContact.map(makeWorkspaceContinuity(for:)) ?? ContactWorkspaceContinuityProjection(sourceCaptures: [])
        )
    }

    func curatedWorkspaceCSVExport(
        selectedContactIDs: [UUID],
        query: ContactWorkspaceQuery = ContactWorkspaceQuery()
    ) throws -> ContactWorkspaceCSVExportArtifact {
        let workspace = try fetchWorkspace(query: query)
        let visibleRowsByID = Dictionary(uniqueKeysWithValues: workspace.rows.map { ($0.id, $0) })
        let circlesByID = try circleLookupByID()

        let deduplicatedSelectedContactIDs = selectedContactIDs.reduce(into: [UUID]()) { partialResult, contactID in
            if partialResult.contains(contactID) == false {
                partialResult.append(contactID)
            }
        }

        let rows = deduplicatedSelectedContactIDs.compactMap { selectedID -> ContactWorkspaceCSVExportRow? in
            guard let workspaceRow = visibleRowsByID[selectedID] else {
                return nil
            }

            guard let contact = try? requireContact(id: selectedID) else {
                return nil
            }

            let latestEncounter = contact.encounters.sorted(by: Self.encounterSortDescending).first
            let circleNames = contact.circleIDs
                .compactMap { circlesByID[$0]?.name }
                .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }

            return ContactWorkspaceCSVExportRow(
                fullName: workspaceRow.displayName,
                organization: workspaceRow.organizationName,
                roleTitle: contact.roleTitle,
                circles: circleNames.joined(separator: "; "),
                lastEncounterDate: latestEncounter?.occurredAt.map(Self.csvDateString(from:)) ?? "",
                lastEncounterEvent: latestEncounter?.eventName ?? "",
                lastEncounterLocation: latestEncounter?.locationName ?? "",
                notes: contact.notes
            )
        }

        let headers = ContactWorkspaceCSVExportRow.headers
        let csv = ([headers] + rows.map { $0.values })
            .map { values in
                values.map(Self.escapeCSVCell).joined(separator: ",")
            }
            .joined(separator: "\n")

        return ContactWorkspaceCSVExportArtifact(
            filename: Self.workspaceCSVFilename(),
            headers: headers,
            rows: rows,
            csv: csv
        )
    }

    private func makeSyncQueueRecord(for contact: Contact, circlesByID: [UUID: Circle]) throws -> SyncQueueRecord? {
        guard let metadata = contact.syncMetadata else { return nil }
        let pendingAssets = contact.sourceCaptures
            .filter { ($0.remoteAssetID ?? "").isEmpty }
            .map {
                SyncAssetPayload(
                    assetID: $0.id,
                    localReference: $0.assetReference,
                    originalFilename: $0.originalFilename,
                    mimeType: $0.mimeType
                )
            }

        return SyncQueueRecord(
            recordID: contact.id,
            entityType: .contact,
            pendingAssetCount: pendingAssets.count,
            metadata: metadata,
            assetPayloads: pendingAssets,
            payload: try makeSyncRecordPayload(
                for: contact,
                metadata: metadata,
                assetRemoteIDs: contact.sourceCaptures.compactMap(\.remoteAssetID),
                circlesByID: circlesByID
            )
        )
    }

    private func makeSyncRecordPayload(
        for contact: Contact,
        metadata: SyncRecordMetadata,
        assetRemoteIDs: [String],
        circlesByID: [UUID: Circle]
    ) throws -> SyncRecordPayload {
        let resolvedRemoteAssetIDs = resolvedSourceCaptureRemoteIDs(for: contact, pendingRemoteAssetIDs: assetRemoteIDs)
        let circleMemberships = contact.circleIDs
            .compactMap { circlesByID[$0] }
            .sorted { lhs, rhs in
                lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
            .map { circle in
                let summary = Self.smartRuleSeedSummary(from: circle.smartRuleSeedMetadata)
                return SyncCircleMembershipPayload(
                    circleID: circle.id,
                    circleName: circle.name,
                    circleEmoji: circle.emoji,
                    notes: circle.notes,
                    smartRuleSeedSummary: summary.isEmpty ? nil : summary
                )
            }

        let encounterContext = contact.encounters
            .sorted(by: Self.encounterSortDescending)
            .map { encounter in
                let linkedEventName = encounter.eventRecord?.name.trimmingCharacters(in: .whitespacesAndNewlines)
                let primaryEventName = encounter.eventName.trimmingCharacters(in: .whitespacesAndNewlines)
                return SyncEncounterContextPayload(
                    encounterID: encounter.id,
                    occurredAt: encounter.occurredAt,
                    eventID: encounter.eventRecord?.id,
                    eventName: primaryEventName.isEmpty ? (linkedEventName ?? "") : primaryEventName,
                    linkedEventName: linkedEventName?.isEmpty == true ? nil : linkedEventName,
                    locationName: encounter.locationName.trimmingCharacters(in: .whitespacesAndNewlines),
                    notes: encounter.notes.trimmingCharacters(in: .whitespacesAndNewlines),
                    interestTags: encounter.interestTags.sorted()
                )
            }

        let sourceCaptureReferences = contact.sourceCaptures
            .sorted { lhs, rhs in
                if lhs.createdAt != rhs.createdAt { return lhs.createdAt > rhs.createdAt }
                return lhs.id.uuidString < rhs.id.uuidString
            }
            .map { sourceCapture in
                SyncSourceCaptureReferencePayload(
                    sourceCaptureID: sourceCapture.id,
                    captureKind: sourceCapture.captureKind.rawValue,
                    assetReference: sourceCapture.assetReference,
                    originalFilename: sourceCapture.originalFilename,
                    remoteAssetID: resolvedRemoteAssetIDs[sourceCapture.id] ?? sourceCapture.remoteAssetID,
                    createdAt: sourceCapture.createdAt
                )
            }

        return SyncRecordPayload(
            recordID: contact.id,
            entityType: .contact,
            displayName: contact.fullName,
            givenName: contact.givenName,
            familyName: contact.familyName,
            organizationName: contact.organizationName,
            roleTitle: contact.roleTitle,
            emailAddress: contact.emailAddress,
            phoneNumber: contact.phoneNumber,
            linkedInURL: contact.linkedInURL,
            notes: contact.notes,
            interestTags: contact.interestTags.sorted(),
            circleMemberships: circleMemberships,
            encounterContext: encounterContext,
            sourceCaptureReferences: sourceCaptureReferences,
            createdAt: contact.createdAt,
            updatedAt: contact.updatedAt,
            metadata: metadata,
            assetRemoteIDs: assetRemoteIDs
        )
    }

    private func circleLookupByID() throws -> [UUID: Circle] {
        Dictionary(uniqueKeysWithValues: try fetchCircles().map { ($0.id, $0) })
    }

    private func resolvedSourceCaptureRemoteIDs(
        for contact: Contact,
        pendingRemoteAssetIDs: [String]
    ) -> [UUID: String] {
        var resolved: [UUID: String] = Dictionary(uniqueKeysWithValues: contact.sourceCaptures.compactMap { sourceCapture in
            guard let remoteAssetID = sourceCapture.remoteAssetID, remoteAssetID.isEmpty == false else {
                return nil
            }
            return (sourceCapture.id, remoteAssetID)
        })

        let pendingCaptures = contact.sourceCaptures.filter { ($0.remoteAssetID ?? "").isEmpty }
        for (index, sourceCapture) in pendingCaptures.enumerated() where index < pendingRemoteAssetIDs.count {
            resolved[sourceCapture.id] = pendingRemoteAssetIDs[index]
        }

        return resolved
    }

    private func makeInitialSyncMetadata(for contact: Contact) -> SyncRecordMetadata {
        SyncRecordMetadata(
            recordID: contact.id,
            entityType: .contact,
            remoteRecordID: nil,
            state: .pendingUpload,
            pendingAssetCount: contact.sourceCaptures.filter { ($0.remoteAssetID ?? "").isEmpty }.count,
            lastAttemptedAt: nil,
            lastSyncedAt: nil,
            retryCount: 0,
            lastFailure: nil
        )
    }

    private func updateSyncMetadata(
        for recordID: UUID,
        entityType: SyncEntityType,
        mutate: (inout SyncRecordMetadata) -> Void
    ) throws {
        switch entityType {
        case .contact:
            let contact = try requireContact(id: recordID)
            var metadata = contact.syncMetadata ?? makeInitialSyncMetadata(for: contact)
            metadata.pendingAssetCount = contact.sourceCaptures.filter { ($0.remoteAssetID ?? "").isEmpty }.count
            mutate(&metadata)
            metadata.pendingAssetCount = contact.sourceCaptures.filter { ($0.remoteAssetID ?? "").isEmpty }.count
            contact.syncMetadata = metadata
        case .circle, .event, .encounter, .sourceCapture:
            break
        }
        try save()
    }

    func recordUploadedAsset(recordID: UUID, assetID: UUID, remoteAssetID: String) throws {
        let contact = try requireContact(id: recordID)
        guard let sourceCapture = contact.sourceCaptures.first(where: { $0.id == assetID }) else {
            throw StoreError.contactNotFound(recordID)
        }
        sourceCapture.remoteAssetID = remoteAssetID
        try updateSyncMetadata(for: recordID, entityType: .contact) { metadata in
            metadata.state = .pendingUpload
            metadata.lastFailure = nil
        }
    }

    private func resolvedFullName(for draft: ContactDraft) -> String {
        if !draft.trimmedFullName.isEmpty { return draft.trimmedFullName }

        let joined = [draft.trimmedGivenName, draft.trimmedFamilyName]
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        if !joined.isEmpty { return joined }
        if !draft.trimmedOrganizationName.isEmpty { return draft.trimmedOrganizationName }
        return draft.trimmedEmailAddress
    }

    private func resolveEventForFinalize(from encounterDraft: EncounterDraft) throws -> Event? {
        let eventName = encounterDraft.trimmedEventName
        guard !eventName.isEmpty else { return nil }

        if let existing = try fetchEvent(named: eventName, venueName: encounterDraft.trimmedLocationName) {
            existing.markUpdated()
            return existing
        }

        let event = Event(
            name: eventName,
            venueName: encounterDraft.trimmedLocationName,
            notes: encounterDraft.trimmedNotes
        )
        context.insert(event)
        return event
    }

    private func fetchEvent(named name: String, venueName: String) throws -> Event? {
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedVenue = venueName.trimmingCharacters(in: .whitespacesAndNewlines)
        let descriptor = FetchDescriptor<Event>()
        return try context.fetch(descriptor).first {
            $0.name.caseInsensitiveCompare(normalizedName) == .orderedSame &&
            $0.venueName.caseInsensitiveCompare(normalizedVenue) == .orderedSame
        }
    }

    private func requireContact(id: UUID) throws -> Contact {
        guard let contact = try fetchContact(id: id) else {
            throw StoreError.contactNotFound(id)
        }
        return contact
    }

    private func requireCircle(id: UUID) throws -> Circle {
        guard let circle = try fetchCircles().first(where: { $0.id == id }) else {
            throw StoreError.circleNotFound(id)
        }
        return circle
    }

    private func requireEvent(id: UUID) throws -> Event {
        guard let event = try fetchEvents().first(where: { $0.id == id }) else {
            throw StoreError.eventNotFound(id)
        }
        return event
    }

    @discardableResult
    private func updateMembership(for contact: Contact, circle: Circle, isMember: Bool) throws -> Bool {
        let wasMember = contact.circleIDs.contains(circle.id)
        guard wasMember != isMember else {
            return false
        }

        var circleIDs = contact.circleIDs
        if isMember {
            circleIDs.append(circle.id)
        } else {
            circleIDs.removeAll { $0 == circle.id }
        }

        contact.circleIDs = circleIDs
        let interestUnion = circleIDs
            .compactMap { try? requireCircle(id: $0) }
            .flatMap(Self.extractInterestTags(from:))
        contact.interestTags = Array(Set(contact.interestTags + interestUnion)).sorted()
        contact.updatedAt = .now
        return true
    }

    private func makeRecallResult(
        for contact: Contact,
        normalizedTerms: [String],
        circlesByID: [UUID: Circle],
        eventsByID: [UUID: Event]
    ) -> ContactRecallResult? {
        let matches = Self.collectMatches(for: contact, normalizedTerms: normalizedTerms, circlesByID: circlesByID, eventsByID: eventsByID)
        guard matches.isEmpty == false else { return nil }

        let reasons = matches
            .sorted { lhs, rhs in
                if lhs.value.count != rhs.value.count { return lhs.value.count > rhs.value.count }
                if lhs.key.priority != rhs.key.priority { return lhs.key.priority < rhs.key.priority }
                return lhs.key.label < rhs.key.label
            }
            .map { dimension, terms in
                ContactRecallMatchReason(dimension: dimension, label: dimension.label, matchedTerms: terms.sorted())
            }

        return ContactRecallResult(
            id: contact.id,
            contact: contact,
            matchReasons: reasons,
            matchedTerms: Array(Set(matches.values.flatMap { $0 })).sorted(),
            recencyAnchor: contact.mostRecentEncounterAt
        )
    }

    private static func collectMatches(
        for contact: Contact,
        normalizedTerms: [String],
        circlesByID: [UUID: Circle],
        eventsByID: [UUID: Event]
    ) -> [ContactRecallMatchDimension: [String]] {
        guard normalizedTerms.isEmpty == false else { return [:] }

        var matches: [ContactRecallMatchDimension: Set<String>] = [:]

        func record(_ dimension: ContactRecallMatchDimension, ifMatches haystacks: [String]) {
            let normalizedHaystacks = haystacks.map(ContactRecallQuery.normalize)
            let matched = normalizedTerms.filter { term in normalizedHaystacks.contains(where: { $0.contains(term) }) }
            guard matched.isEmpty == false else { return }
            matches[dimension, default: []].formUnion(matched)
        }

        record(.company, ifMatches: [contact.organizationName])
        let contactNotesMatches = normalizedTerms.filter { term in
            ContactRecallQuery.normalize(contact.notes).contains(term)
        }
        if contactNotesMatches.isEmpty == false {
            matches[.notes, default: []].formUnion(contactNotesMatches)
        }
        let encounterNoteMatches = normalizedTerms.filter { term in
            contact.encounters.contains(where: { ContactRecallQuery.normalize($0.notes).contains(term) })
        }
        let noteOnlyTerms = encounterNoteMatches.filter { term in
            contact.interestTags.contains(where: { ContactRecallQuery.normalize($0) == term }) == false
        }
        if noteOnlyTerms.isEmpty == false {
            matches[.notes, default: []].formUnion(noteOnlyTerms)
        }
        record(.location, ifMatches: contact.encounters.map(\.locationName))
        record(.event, ifMatches: contact.encounters.flatMap { encounter in
            [encounter.eventName, encounter.eventRecord?.name].compactMap { $0 }
        })
        let directInterestMatches = normalizedTerms.filter { term in
            contact.interestTags.contains(where: { ContactRecallQuery.normalize($0).contains(term) }) ||
            contact.circleIDs.compactMap { circlesByID[$0] }.flatMap(Self.extractInterestTags(from:)).contains(where: { ContactRecallQuery.normalize($0).contains(term) })
        }
        if directInterestMatches.isEmpty == false {
            matches[.interest, default: []].formUnion(directInterestMatches)
        }
        record(.circle, ifMatches: contact.circleIDs.compactMap { circlesByID[$0]?.name })

        return matches.mapValues { Array($0).sorted() }
    }

    private static func matches(filters: [ContactRecallFilter], for contact: Contact) -> Bool {
        filters.allSatisfy { filter in
            switch filter {
            case .circleIDs(let ids):
                return ids.allSatisfy { contact.circleIDs.contains($0) }
            case .eventIDs(let ids):
                let contactEventIDs = Set(contact.encounters.compactMap { $0.eventRecord?.id })
                return ids.allSatisfy { contactEventIDs.contains($0) }
            }
        }
    }

    private static func recallResultSort(lhs: ContactRecallResult, rhs: ContactRecallResult) -> Bool {
        let lhsPrimary = lhs.matchReasons.first?.dimension.priority ?? .max
        let rhsPrimary = rhs.matchReasons.first?.dimension.priority ?? .max
        if lhsPrimary != rhsPrimary { return lhsPrimary < rhsPrimary }

        let lhsTermCoverage = lhs.matchReasons.first?.matchedTerms.count ?? 0
        let rhsTermCoverage = rhs.matchReasons.first?.matchedTerms.count ?? 0
        if lhsTermCoverage != rhsTermCoverage { return lhsTermCoverage > rhsTermCoverage }

        let lhsScore = lhs.matchReasons.count
        let rhsScore = rhs.matchReasons.count
        if lhsScore != rhsScore { return lhsScore > rhsScore }
        if lhs.matchedTerms.count != rhs.matchedTerms.count { return lhs.matchedTerms.count > rhs.matchedTerms.count }

        switch (lhs.recencyAnchor, rhs.recencyAnchor) {
        case let (left?, right?):
            if left != right { return left > right }
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        case (nil, nil):
            break
        }

        return lhs.contact.fullName.localizedCaseInsensitiveCompare(rhs.contact.fullName) == .orderedAscending
    }

    private static func contactRecencySort(lhs: Contact, rhs: Contact) -> Bool {
        switch (lhs.mostRecentEncounterAt, rhs.mostRecentEncounterAt) {
        case let (left?, right?):
            if left != right { return left > right }
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        case (nil, nil):
            break
        }

        if lhs.updatedAt != rhs.updatedAt { return lhs.updatedAt > rhs.updatedAt }
        return lhs.fullName.localizedCaseInsensitiveCompare(rhs.fullName) == .orderedAscending
    }

    private static func encounterSortDescending(lhs: Encounter, rhs: Encounter) -> Bool {
        switch (lhs.occurredAt, rhs.occurredAt) {
        case let (left?, right?):
            if left != right { return left > right }
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        case (nil, nil):
            break
        }
        return lhs.id.uuidString > rhs.id.uuidString
    }

    private func makeWorkspaceRow(
        for contact: Contact,
        matchReasons: [ContactRecallMatchReason],
        matchedTerms: [String],
        circlesByID: [UUID: Circle]
    ) -> ContactWorkspaceRow {
        let latestEncounter = contact.encounters.sorted(by: Self.encounterSortDescending).first
        let lastEncounterSummary = [latestEncounter?.eventName, latestEncounter?.locationName]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " • ")

        let circleNames = contact.circleIDs
            .compactMap { circlesByID[$0]?.name }
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }

        return ContactWorkspaceRow(
            id: contact.id,
            displayName: contact.fullName,
            organizationName: contact.organizationName,
            lastEncounterSummary: lastEncounterSummary,
            circleNames: circleNames,
            matchReasons: matchReasons,
            matchedTerms: matchedTerms,
            sortValue: contact.mostRecentEncounterAt
        )
    }

    private func makeWorkspaceTimeline(for contact: Contact) -> [ContactWorkspaceTimelineEntry] {
        let sortedSourceCaptures = contact.sourceCaptures.sorted { lhs, rhs in
            if lhs.createdAt != rhs.createdAt { return lhs.createdAt > rhs.createdAt }
            return lhs.id.uuidString < rhs.id.uuidString
        }
        let sourceLabels = Array(NSOrderedSet(array: sortedSourceCaptures.map(Self.workspaceSourceLabel(for:)))) as? [String] ?? []

        return contact.encounters
            .sorted(by: Self.encounterSortDescending)
            .map { encounter in
                ContactWorkspaceTimelineEntry(
                    id: encounter.id,
                    occurredAt: encounter.occurredAt,
                    locationName: encounter.locationName,
                    eventName: encounter.eventName,
                    linkedEventName: encounter.eventRecord?.name,
                    notes: encounter.notes,
                    sourceLabel: sourceLabels.first,
                    sourceLabels: sourceLabels
                )
            }
    }

    private func makeWorkspaceContinuity(for contact: Contact) -> ContactWorkspaceContinuityProjection {
        let sourceCaptures = contact.sourceCaptures
            .sorted { lhs, rhs in
                if lhs.createdAt != rhs.createdAt { return lhs.createdAt > rhs.createdAt }
                return lhs.id.uuidString < rhs.id.uuidString
            }
            .map { capture in
                ContactWorkspaceSourceCaptureSummary(
                    id: capture.id,
                    originalFilename: capture.originalFilename,
                    kind: capture.captureKind,
                    remoteAssetID: capture.remoteAssetID
                )
            }

        return ContactWorkspaceContinuityProjection(sourceCaptures: sourceCaptures)
    }

    private static func workspaceContactSort(lhs: Contact, rhs: Contact, sort: ContactWorkspaceSort) -> Bool {
        switch sort {
        case .lastEncounterDesc:
            return contactRecencySort(lhs: lhs, rhs: rhs)
        case .nameAsc:
            let comparison = lhs.fullName.localizedCaseInsensitiveCompare(rhs.fullName)
            if comparison != .orderedSame {
                return comparison == .orderedAscending
            }
            return lhs.id.uuidString < rhs.id.uuidString
        }
    }

    private static func makeWorkspacePagination(page: Int, pageSize: Int, totalCount: Int) -> ContactWorkspacePagination {
        let normalizedPage = max(page, 1)
        let normalizedPageSize = max(pageSize, 1)
        let totalPages = totalCount == 0 ? 0 : Int(ceil(Double(totalCount) / Double(normalizedPageSize)))

        return ContactWorkspacePagination(
            page: normalizedPage,
            pageSize: normalizedPageSize,
            totalCount: totalCount,
            totalPages: totalPages,
            hasPreviousPage: normalizedPage > 1,
            hasNextPage: totalPages > 0 && normalizedPage < totalPages
        )
    }

    private static func workspaceSourceLabel(for capture: SourceCapture) -> String {
        switch capture.captureKind {
        case .businessCardImage:
            return "Business Card"
        case .eventBadgeImage:
            return "Event Badge"
        case .manualQuickAdd:
            return "Quick Add"
        case .emailSignatureText:
            return "Email Signature"
        case .linkedInProfileURL:
            return "LinkedIn URL"
        case .phoneContactCard:
            return "Phone Contact"
        }
    }

    private static func csvDateString(from date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }

    private static func workspaceCSVFilename(referenceDate: Date = .now) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return "all-my-circles-workspace-export-\(formatter.string(from: referenceDate)).csv"
    }

    private static func escapeCSVCell(_ value: String) -> String {
        if value.contains(where: { $0 == "," || $0 == "\n" || $0 == "\"" }) {
            let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return value
    }

    private static func smartRuleSeedSummary(from metadata: [String: Any]) -> String {
        var parts: [String] = []

        if let source = metadata["source"] as? String, !source.isEmpty {
            parts.append(source)
        }
        if let interest = metadata["interest"] as? String, !interest.isEmpty {
            parts.append(interest)
        }
        if parts.isEmpty, let interests = metadata["interests"] as? [String] {
            parts.append(contentsOf: interests.filter { !$0.isEmpty })
        }
        if parts.isEmpty, let event = metadata["event"] as? String, !event.isEmpty {
            parts.append(event)
        }

        return parts.joined(separator: " • ")
    }

    private static func extractInterestTags(from notes: String) -> [String] {
        let normalized = ContactRecallQuery.normalize(notes)
        var tags: Set<String> = []
        let knownTags = ["community", "founder", "founders", "climate"]
        for tag in knownTags where normalized.contains(tag) {
            tags.insert(tag == "founders" ? "founder" : tag)
        }
        return Array(tags).sorted()
    }

    private static func extractInterestTags(from circle: Circle) -> [String] {
        var tags = Set<String>()
        if let direct = circle.smartRuleSeedMetadata["interest"] as? String {
            tags.insert(ContactRecallQuery.normalize(direct))
        }
        if let values = circle.smartRuleSeedMetadata["interests"] as? [String] {
            for value in values {
                let normalized = ContactRecallQuery.normalize(value)
                if normalized.isEmpty == false {
                    tags.insert(normalized)
                }
            }
        }
        return Array(tags).sorted()
    }

    private static func diskConfiguration(schema: Schema, resetOnLaunch: Bool) throws -> ModelConfiguration {
        let supportDirectory = try applicationSupportDirectory()
        let directory = supportDirectory.appending(path: "RelationshipMemoryStore", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appending(path: "AllMyCircles.store")

        if resetOnLaunch {
            try resetDiskStoreArtifacts(in: supportDirectory, preferredStoreURL: url)
        }

        return ModelConfiguration(schema: schema, url: url)
    }

    private static func resetDiskStoreArtifacts(in supportDirectory: URL, preferredStoreURL: URL) throws {
        let fileManager = FileManager.default
        var candidateURLs = Set<URL>([
            preferredStoreURL,
            preferredStoreURL.appendingPathExtension("shm"),
            preferredStoreURL.appendingPathExtension("wal")
        ])

        if let enumerator = fileManager.enumerator(
            at: supportDirectory,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) {
            for case let fileURL as URL in enumerator where fileURL.lastPathComponent.hasPrefix("AllMyCircles.store") {
                candidateURLs.insert(fileURL)
            }
        }

        for candidateURL in candidateURLs.sorted(by: { $0.path.count > $1.path.count }) where fileManager.fileExists(atPath: candidateURL.path()) {
            try fileManager.removeItem(at: candidateURL)
        }
    }

    private static func applicationSupportDirectory() throws -> URL {
        guard let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            throw CocoaError(.fileNoSuchFile)
        }
        return url
    }

    @discardableResult
    private func refreshMatchState(forDraftID id: UUID) throws -> DraftMatchCandidatesResult {
        try matchCandidates(forDraftID: id)
    }
}
