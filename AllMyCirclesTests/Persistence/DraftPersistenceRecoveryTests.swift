import XCTest
@testable import AllMyCircles

@MainActor
final class DraftPersistenceRecoveryTests: XCTestCase {
    func testDraftAndEncounterDataSurviveStoreReload() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let encounter = EncounterDraft(
            occurredAt: Date(timeIntervalSince1970: 1_700_000_000),
            locationName: "Pier 48",
            eventName: "Product Meetup",
            notes: "Talked about mutual intros",
            confidenceScore: 0.72
        )
        let sourceCapture = SourceCaptureDraft(
            captureKind: .eventBadgeImage,
            assetReference: "fixtures/badge-001.jpg",
            originalFilename: "badge-001.jpg",
            mimeType: "image/jpeg",
            extractedText: "Jordan Lee",
            confidenceScore: 0.88
        )

        let createdDraft = try store.createDraft(
            captureEntryPoint: .eventBadge,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            roleTitle: "Founder",
            emailAddress: "jordan@example.com",
            confidenceScore: 0.84,
            encounterDrafts: [encounter],
            sourceCaptures: [sourceCapture]
        )

        let recoveredDrafts = try store.loadUnfinishedDrafts()
        XCTAssertEqual(recoveredDrafts.count, 1)

        let recovered = try XCTUnwrap(recoveredDrafts.first)
        XCTAssertEqual(recovered.id, createdDraft.id)
        XCTAssertEqual(recovered.captureEntryPoint, .eventBadge)
        XCTAssertEqual(recovered.processingState, .readyForReview)
        XCTAssertEqual(recovered.fullName, "Jordan Lee")
        XCTAssertEqual(recovered.encounterDrafts.count, 1)
        XCTAssertEqual(recovered.encounterDrafts.first?.eventName, "Product Meetup")
        XCTAssertEqual(recovered.sourceCaptures.count, 1)
        XCTAssertEqual(recovered.sourceCaptures.first?.assetReference, "fixtures/badge-001.jpg")

        let finalized = try store.finalizeDraft(id: createdDraft.id)
        XCTAssertEqual(finalized.fullName, "Jordan Lee")
        XCTAssertEqual(finalized.encounters.count, 1)
        XCTAssertEqual(finalized.sourceCaptures.count, 1)
        XCTAssertEqual(finalized.encounters.first?.locationName, "Pier 48")
        XCTAssertEqual(finalized.sourceCaptures.first?.originalFilename, "badge-001.jpg")
        XCTAssertTrue(try store.loadUnfinishedDrafts().isEmpty)
        XCTAssertEqual(try store.fetchContacts().count, 1)
    }

    func testRecoveryKeepsProcessingDiagnosticsVisibleAfterRelaunch() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let timestamp = Date(timeIntervalSince1970: 1_700_001_111)
        let draft = try store.createDraft(
            captureEntryPoint: .businessCard,
            processingState: .processing,
            sourceCaptures: [SourceCaptureDraft(captureKind: .businessCardImage, assetReference: "fixtures/card-002.jpg")]
        )

        _ = try store.updateDraft(
            id: draft.id,
            processingState: .failed,
            lastProcessingErrorCode: .some("ocr_timeout"),
            lastProcessingErrorMessage: .some("OCR request timed out"),
            lastProcessingErrorAt: .some(timestamp),
            validationFailures: [.missingIdentity, .missingEncounterContext]
        )

        let recovered = try XCTUnwrap(store.loadUnfinishedDrafts().first)
        XCTAssertEqual(recovered.processingState, .failed)
        XCTAssertEqual(recovered.lastProcessingErrorCode, "ocr_timeout")
        XCTAssertEqual(recovered.lastProcessingErrorMessage, "OCR request timed out")
        XCTAssertEqual(recovered.lastProcessingErrorAt, timestamp)
        XCTAssertEqual(recovered.lastValidationFailureCodes, ["missingIdentity", "missingEncounterContext"])
        XCTAssertEqual(recovered.sourceCaptures.first?.captureKind, .businessCardImage)
    }
}
