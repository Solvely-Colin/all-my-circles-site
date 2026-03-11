import Foundation
import SwiftData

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
            confidenceScore: confidenceScore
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
            notes: draft.trimmedNotes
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
                eventRecord: linkedEvent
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
                confidenceScore: sourceCaptureDraft.confidenceScore,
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

    func fetchContact(id: UUID) throws -> Contact? {
        let descriptor = FetchDescriptor<Contact>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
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
            eventRecord: linkedEvent
        )
        context.insert(encounter)
        contact.encounters.append(encounter)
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
