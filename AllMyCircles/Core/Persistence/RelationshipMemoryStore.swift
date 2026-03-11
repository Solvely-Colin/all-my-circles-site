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
            .split(whereSeparator: \ .isWhitespace)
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
    case recentPeople
}

struct ContactRecallDiagnostics: Equatable {
    let normalizedQuery: String
    let appliedFilters: [ContactRecallFilter]
    let emptyStateReason: ContactRecallEmptyStateReason
    let suggestedFallback: ContactRecallSuggestedFallback
}

@MainActor
final class RelationshipMemoryStore {
    enum StoreError: Error, Equatable {
        case draftNotFound(UUID)
        case finalizeBlocked([DraftValidationFailure])
        case contactNotFound(UUID)
        case circleNotFound(UUID)
        case eventNotFound(UUID)
        case encounterNotFound(UUID)
    }

    private let container: ModelContainer
    private let context: ModelContext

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
        try save()
        return draft
    }

    func loadUnfinishedDrafts() throws -> [ContactDraft] {
        let descriptor = FetchDescriptor<ContactDraft>(
            predicate: #Predicate { $0.finalizedAt == nil },
            sortBy: [SortDescriptor(\ContactDraft.updatedAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func finalizeDraft(id: UUID) throws -> Contact {
        let draft = try fetchDraft(id: id)
        let validation = DraftFinalizeValidator.validate(draft)

        guard validation.isValid else {
            draft.processingState = .blocked
            draft.lastValidationFailureCodes = validation.failures.map(\.rawValue)
            draft.markUpdated()
            try save()
            throw StoreError.finalizeBlocked(validation.failures)
        }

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
                state: draft.sourceCaptures.isEmpty ? .pendingUpload : .pendingUpload,
                pendingAssetCount: draft.sourceCaptures.count,
                lastAttemptedAt: nil,
                lastSyncedAt: nil,
                retryCount: 0,
                lastFailure: nil
            ),
            interestTags: Self.extractInterestTags(from: draft.trimmedNotes)
        )
        context.insert(contact)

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

        draft.processingState = .finalized
        draft.finalizedAt = .now
        draft.lastValidationFailureCodes = []
        draft.markUpdated()
        try save()
        return contact
    }

    private func makeSyncQueueRecord(for contact: Contact) -> SyncQueueRecord? {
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
            payload: SyncRecordPayload(
                recordID: contact.id,
                entityType: .contact,
                displayName: contact.fullName,
                metadata: metadata,
                assetRemoteIDs: contact.sourceCaptures.compactMap(\.remoteAssetID)
            )
        )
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

    func fetchDraft(id: UUID) throws -> ContactDraft {
        let descriptor = FetchDescriptor<ContactDraft>(predicate: #Predicate { $0.id == id })
        guard let draft = try context.fetch(descriptor).first else {
            throw StoreError.draftNotFound(id)
        }
        return draft
    }

    func fetchContacts() throws -> [Contact] {
        let descriptor = FetchDescriptor<Contact>(sortBy: [SortDescriptor(\Contact.createdAt, order: .reverse)])
        return try context.fetch(descriptor)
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
            suggestedFallback: .recentPeople
        )
    }

    func fetchContact(id: UUID) throws -> Contact? {
        let descriptor = FetchDescriptor<Contact>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }

    func syncMetadata(forDraftID id: UUID) throws -> SyncRecordMetadata? {
        _ = try fetchDraft(id: id)
        return nil
    }

    func syncMetadata(forContactID id: UUID) throws -> SyncRecordMetadata? {
        try requireContact(id: id).syncMetadata
    }

    func pendingSyncRecords() throws -> [SyncQueueRecord] {
        try fetchContacts()
            .compactMap(makeSyncQueueRecord(for:))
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
        try fetchContacts()
            .compactMap(makeSyncQueueRecord(for:))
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
        return SyncRecordPayload(
            recordID: contact.id,
            entityType: .contact,
            displayName: contact.fullName,
            metadata: metadata,
            assetRemoteIDs: assetRemoteIDs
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
        let descriptor = FetchDescriptor<Circle>(sortBy: [SortDescriptor(\Circle.name, comparator: .localizedStandard)])
        return try context.fetch(descriptor)
    }

    func fetchEvents() throws -> [Event] {
        let descriptor = FetchDescriptor<Event>(sortBy: [SortDescriptor(\Event.updatedAt, order: .reverse)])
        return try context.fetch(descriptor)
    }

    func addContact(_ contact: Contact, to circle: Circle) throws {
        try setMembership(contactID: contact.id, circleID: circle.id, isMember: true)
    }

    func setMembership(contactID: UUID, circleID: UUID, isMember: Bool) throws {
        let persistedContact = try requireContact(id: contactID)
        let persistedCircle = try requireCircle(id: circleID)

        var circleIDs = persistedContact.circleIDs
        if isMember {
            if circleIDs.contains(persistedCircle.id) == false {
                circleIDs.append(persistedCircle.id)
            }
        } else {
            circleIDs.removeAll { $0 == persistedCircle.id }
        }

        persistedContact.circleIDs = circleIDs
        let interestUnion = circleIDs
            .compactMap { try? requireCircle(id: $0) }
            .flatMap(Self.extractInterestTags(from:))
        persistedContact.interestTags = Array(Set(persistedContact.interestTags + interestUnion)).sorted()
        persistedContact.updatedAt = .now
        persistedCircle.markUpdated()
        try save()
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
        let descriptor = FetchDescriptor<Circle>(predicate: #Predicate { $0.id == id })
        guard let circle = try context.fetch(descriptor).first else {
            throw StoreError.circleNotFound(id)
        }
        return circle
    }

    private func requireEvent(id: UUID) throws -> Event {
        let descriptor = FetchDescriptor<Event>(predicate: #Predicate { $0.id == id })
        guard let event = try context.fetch(descriptor).first else {
            throw StoreError.eventNotFound(id)
        }
        return event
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
        let storeURL = supportDirectory.appending(path: "AllMyCircles.store")
        if resetOnLaunch, FileManager.default.fileExists(atPath: storeURL.path()) {
            try? FileManager.default.removeItem(at: storeURL)
            try? FileManager.default.removeItem(at: storeURL.appendingPathExtension("shm"))
            try? FileManager.default.removeItem(at: storeURL.appendingPathExtension("wal"))
        }
        return ModelConfiguration(schema: schema, url: storeURL)
    }

    private static func applicationSupportDirectory() throws -> URL {
        let url = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ).appending(path: "AllMyCircles", directoryHint: .isDirectory)

        if !FileManager.default.fileExists(atPath: url.path()) {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
}
