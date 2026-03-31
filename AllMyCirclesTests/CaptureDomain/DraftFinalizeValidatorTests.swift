import XCTest
@testable import AllMyCircles

@MainActor
final class DraftFinalizeValidatorTests: XCTestCase {
    func testFinalizeRuleRequiresIdentityAndContext() throws {
        let draft = ContactDraft(captureEntryPoint: .quickAdd)
        let result = DraftFinalizeValidator.validate(draft)

        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.failures, [.missingIdentity, .missingEncounterContext])

        draft.fullName = "Jordan Lee"
        draft.encounterDrafts = [EncounterDraft(locationName: "Lobby bar", contactDraft: draft)]

        let validResult = DraftFinalizeValidator.validate(draft)
        XCTAssertTrue(validResult.isValid)
        XCTAssertTrue(validResult.failures.isEmpty)
    }

    func testScanImportCreatesDraftInsteadOfFinalizedContact() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let draft = try store.createDraft(
            captureEntryPoint: .businessCard,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            organizationName: "AllMyCircles",
            encounterDrafts: [EncounterDraft(eventName: "Founder Summit")],
            sourceCaptures: [
                SourceCaptureDraft(
                    captureKind: .businessCardImage,
                    assetReference: "fixtures/card-001.jpg",
                    originalFilename: "card-001.jpg",
                    mimeType: "image/jpeg",
                    extractedText: "Jordan Lee\\nAllMyCircles",
                    confidenceScore: 0.91
                )
            ]
        )

        let unfinishedDrafts = try store.loadUnfinishedDrafts()
        let contacts = try store.fetchContacts()

        XCTAssertEqual(unfinishedDrafts.count, 1)
        XCTAssertEqual(unfinishedDrafts.first?.id, draft.id)
        XCTAssertTrue(contacts.isEmpty)
    }

    func testValidatorExposesStableFailureReasonsForIncompleteDrafts() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let draft = try store.createDraft(captureEntryPoint: .quickAdd)

        XCTAssertThrowsError(try store.finalizeDraft(id: draft.id)) { error in
            guard case let RelationshipMemoryStore.StoreError.finalizeBlocked(failures) = error else {
                return XCTFail("Expected finalizeBlocked, got \(error)")
            }
            XCTAssertEqual(failures, [.missingIdentity, .missingEncounterContext])
        }

        let recovered = try store.fetchDraft(id: draft.id)
        XCTAssertEqual(recovered.processingState, .blocked)
        XCTAssertEqual(recovered.lastValidationFailureCodes, ["missingIdentity", "missingEncounterContext"])
    }
}
