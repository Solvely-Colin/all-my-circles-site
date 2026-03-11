import XCTest
@testable import AllMyCircles

@MainActor
final class ImportedSourcePersistenceTests: XCTestCase {
    func testImportedEmailSignatureDraftFinalizesIntoPersistedSourceCaptureMetadata() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let draft = try store.createDraft(
            captureEntryPoint: .emailSignature,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            organizationName: "Northstar Labs",
            emailAddress: "jordan@northstarlabs.com",
            confidenceScore: 0.78,
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_000_000),
                    locationName: "Founder House",
                    eventName: "Founder Dinner",
                    notes: "Introduced by Morgan"
                )
            ],
            sourceCaptures: [
                SourceCaptureDraft(
                    captureKind: .emailSignatureText,
                    assetReference: "email-signature://inline",
                    originalFilename: "email-signature.txt",
                    mimeType: "text/plain",
                    extractedText: "Jordan Lee\nFounder, Northstar Labs\njordan@northstarlabs.com",
                    confidenceScore: 0.78,
                    importErrorCode: nil
                )
            ]
        )

        let contact = try store.finalizeDraft(id: draft.id)
        let persistedContact = try XCTUnwrap(store.fetchContact(id: contact.id))
        let source = try XCTUnwrap(persistedContact.sourceCaptures.first)

        XCTAssertEqual(persistedContact.fullName, "Jordan Lee")
        XCTAssertEqual(source.captureKind, .emailSignatureText)
        XCTAssertEqual(source.assetReference, "email-signature://inline")
        XCTAssertEqual(source.originalFilename, "email-signature.txt")
        XCTAssertEqual(source.mimeType, "text/plain")
        XCTAssertEqual(source.extractedText, "Jordan Lee\nFounder, Northstar Labs\njordan@northstarlabs.com")
        XCTAssertEqual(source.confidenceScore ?? 0, 0.78, accuracy: 0.001)
        XCTAssertEqual(importedSourceLabel(for: source), "Email Signature")
    }

    func testImportedLinkedInDraftPreservesCanonicalURLAndReadableSourceLabelInPeopleDetail() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let draft = try store.createDraft(
            captureEntryPoint: .linkedInURL,
            processingState: .readyForReview,
            linkedInURL: "https://www.linkedin.com/in/alexrivera",
            notes: "Imported from LinkedIn URL",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_010_000),
                    locationName: "Online",
                    eventName: "LinkedIn Outreach",
                    notes: "Queued for warm intro"
                )
            ],
            sourceCaptures: [
                SourceCaptureDraft(
                    captureKind: .linkedInProfileURL,
                    assetReference: "linkedin.com/in/alexrivera?trk=public-profile",
                    originalFilename: "linkedin-url",
                    mimeType: "text/uri-list",
                    extractedText: "https://www.linkedin.com/in/alexrivera",
                    confidenceScore: 0.91,
                    importErrorCode: nil
                )
            ]
        )

        let contact = try store.finalizeDraft(id: draft.id)
        let organizationViewModel = PeopleOrganizationViewModel(store: store)
        try organizationViewModel.refresh()
        let detail = try XCTUnwrap(organizationViewModel.personDetail(for: contact.id))

        XCTAssertEqual(detail.contact.linkedInURL, "https://www.linkedin.com/in/alexrivera")
        XCTAssertEqual(detail.sourceCaptures.first?.captureKind, .linkedInProfileURL)
        XCTAssertEqual(importedSourceLabel(for: try XCTUnwrap(detail.sourceCaptures.first)), "LinkedIn URL")
        XCTAssertEqual(detail.encounterTimeline.first?.sourceLabel, "LinkedIn URL")
    }

    func testImportedPhoneContactDraftRetainsContactReferenceAndSharedEncounterRequirement() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let draft = try store.createDraft(
            captureEntryPoint: .phoneContact,
            processingState: .readyForReview,
            fullName: "Priya Shah",
            organizationName: "Atlas Bio",
            emailAddress: "priya@atlas.bio",
            sourceCaptures: [
                SourceCaptureDraft(
                    captureKind: .phoneContactCard,
                    assetReference: "contacts://contact-42",
                    originalFilename: "contact-42",
                    mimeType: "application/vnd.apple.contact",
                    extractedText: "Priya Shah\nAtlas Bio\npriya@atlas.bio",
                    confidenceScore: 0.86,
                    importErrorCode: nil
                )
            ]
        )

        XCTAssertThrowsError(try store.finalizeDraft(id: draft.id)) { error in
            guard case let RelationshipMemoryStore.StoreError.finalizeBlocked(failures) = error else {
                return XCTFail("Expected finalizeBlocked, got \(error)")
            }
            XCTAssertEqual(failures, [.missingEncounterContext])
        }

        let blockedDraft = try store.fetchDraft(id: draft.id)
        XCTAssertEqual(blockedDraft.processingState, .blocked)
        XCTAssertEqual(blockedDraft.lastValidationFailureCodes, [DraftValidationFailure.missingEncounterContext.rawValue])
        XCTAssertEqual(blockedDraft.sourceCaptures.first?.captureKind, .phoneContactCard)
        XCTAssertEqual(blockedDraft.sourceCaptures.first?.assetReference, "contacts://contact-42")
    }

    func testHighConfidenceImportedDraftMergesIntoExistingContactAndAppendsEncounterAndSourceHistory() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let existingDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            emailAddress: "jordan@northstarlabs.com",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_900_000),
                    locationName: "Mission Cafe",
                    eventName: "Coffee",
                    notes: "Original meeting"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "seed-jordan")]
        )
        let existingContact = try store.finalizeDraft(id: existingDraft.id)

        let importedDraft = try store.createDraft(
            captureEntryPoint: .emailSignature,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            emailAddress: "jordan@northstarlabs.com",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_100_000),
                    locationName: "Pier 48",
                    eventName: "Founder Dinner",
                    notes: "New encounter from import"
                )
            ],
            sourceCaptures: [
                SourceCaptureDraft(
                    captureKind: .emailSignatureText,
                    assetReference: "email-signature://inline",
                    originalFilename: "email-signature.txt",
                    mimeType: "text/plain",
                    extractedText: "Jordan Lee\nFounder, Northstar Labs\njordan@northstarlabs.com",
                    confidenceScore: 0.78,
                    importErrorCode: nil
                )
            ]
        )

        let mergedContact = try store.finalizeDraft(id: importedDraft.id)
        let persistedContact = try XCTUnwrap(store.fetchContact(id: existingContact.id))

        XCTAssertEqual(mergedContact.id, existingContact.id)
        XCTAssertEqual(persistedContact.encounters.count, 2)
        XCTAssertEqual(persistedContact.sourceCaptures.count, 2)
        XCTAssertTrue(persistedContact.encounters.contains { $0.locationName == "Pier 48" && $0.eventName == "Founder Dinner" })
        XCTAssertTrue(persistedContact.sourceCaptures.contains { $0.captureKind == .emailSignatureText })
        XCTAssertEqual(persistedContact.sourceCaptures.sorted { $0.createdAt > $1.createdAt }.map(importedSourceLabel(for:)), ["Email Signature", "Quick Add"])
        XCTAssertEqual(persistedContact.mergeDiagnostics?.outcome, .mergedIntoExisting)
        XCTAssertEqual(persistedContact.mergeDiagnostics?.mergedDraftID, importedDraft.id)
        XCTAssertEqual(persistedContact.mergeDiagnostics?.matchedContactID, existingContact.id)
    }

    func testKeepSeparateDecisionCreatesNewContactEvenWhenStrongCandidateExists() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let existingDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Priya Shah",
            emailAddress: "priya@atlas.bio",
            encounterDrafts: [EncounterDraft(locationName: "Pier 48", eventName: "Health Jam")],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "seed-priya")]
        )
        let existingContact = try store.finalizeDraft(id: existingDraft.id)

        let importedDraft = try store.createDraft(
            captureEntryPoint: .phoneContact,
            processingState: .readyForReview,
            fullName: "Priya Shah",
            emailAddress: "priya@atlas.bio",
            phoneNumber: "+1 415 555 0100",
            encounterDrafts: [EncounterDraft(locationName: "Pier 48", eventName: "Health Jam")],
            sourceCaptures: [SourceCaptureDraft(captureKind: .phoneContactCard, originalFilename: "contact-42")]
        )
        try store.setMatchDecision(.keepSeparate, forDraftID: importedDraft.id)

        let newContact = try store.finalizeDraft(id: importedDraft.id)
        let contacts = try store.fetchContacts()

        XCTAssertEqual(contacts.count, 2)
        XCTAssertEqual(existingContact.id, existingDraft.id)
        XCTAssertNotEqual(newContact.id, existingContact.id)
        XCTAssertEqual(newContact.fullName, "Priya Shah")
        XCTAssertEqual(newContact.sourceCaptures.count, 1)
        XCTAssertEqual(newContact.mergeDiagnostics?.outcome, .keptSeparate)
    }
}

private func importedSourceLabel(for source: SourceCapture) -> String {
    switch source.captureKind {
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
