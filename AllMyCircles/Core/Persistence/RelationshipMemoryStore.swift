import Foundation
import SwiftData

@MainActor
final class RelationshipMemoryStore {
    enum StoreError: Error, Equatable {
        case draftNotFound(UUID)
        case finalizeBlocked([DraftValidationFailure])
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

        if let processingState {
            draft.processingState = processingState
        }
        if let fullName {
            draft.fullName = fullName
        }
        if let givenName {
            draft.givenName = givenName
        }
        if let familyName {
            draft.familyName = familyName
        }
        if let organizationName {
            draft.organizationName = organizationName
        }
        if let roleTitle {
            draft.roleTitle = roleTitle
        }
        if let emailAddress {
            draft.emailAddress = emailAddress
        }
        if let phoneNumber {
            draft.phoneNumber = phoneNumber
        }
        if let linkedInURL {
            draft.linkedInURL = linkedInURL
        }
        if let notes {
            draft.notes = notes
        }
        if let confidenceScore {
            draft.confidenceScore = confidenceScore
        }
        if let lastProcessingErrorCode {
            draft.lastProcessingErrorCode = lastProcessingErrorCode
        }
        if let lastProcessingErrorMessage {
            draft.lastProcessingErrorMessage = lastProcessingErrorMessage
        }
        if let lastProcessingErrorAt {
            draft.lastProcessingErrorAt = lastProcessingErrorAt
        }
        if let validationFailures {
            draft.lastValidationFailureCodes = validationFailures.map(\.rawValue)
        }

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
            let encounter = Encounter(
                occurredAt: encounterDraft.occurredAt,
                locationName: encounterDraft.trimmedLocationName,
                eventName: encounterDraft.trimmedEventName,
                notes: encounterDraft.trimmedNotes,
                contact: contact
            )
            context.insert(encounter)
            contact.encounters.append(encounter)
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

    func deleteDraft(id: UUID) throws {
        let draft = try fetchDraft(id: id)
        context.delete(draft)
        try save()
    }

    private func save() throws {
        try context.save()
    }

    private func resolvedFullName(for draft: ContactDraft) -> String {
        if !draft.trimmedFullName.isEmpty {
            return draft.trimmedFullName
        }

        let joined = [draft.trimmedGivenName, draft.trimmedFamilyName]
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        if !joined.isEmpty {
            return joined
        }

        if !draft.trimmedOrganizationName.isEmpty {
            return draft.trimmedOrganizationName
        }

        return draft.trimmedEmailAddress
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
