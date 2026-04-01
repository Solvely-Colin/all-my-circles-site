import XCTest
@testable import AllMyCircles

@MainActor
final class SyncMetadataAndQueueTests: XCTestCase {
    func testDraftsStayLocalOnlyWhileFinalizedContactsRequireDurableSyncMetadataAndInspectableFailureState() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        let localDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Draft Only",
            organizationName: "Local Notes Co",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_000_000),
                    locationName: "Neighborhood Cafe",
                    eventName: "Quick Intro",
                    notes: "Draft should remain local until finalized"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "draft-only")]
        )

        XCTAssertEqual(try store.fetchContacts().count, 0)
        XCTAssertTrue(try store.pendingSyncRecords().isEmpty, "Drafts must remain local-only and never appear in outbound sync queues.")
        XCTAssertNil(try store.syncMetadata(forDraftID: localDraft.id), "Drafts should not gain sync metadata before finalization.")

        let finalizedDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Morgan Sync",
            organizationName: "River Labs",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_100_000),
                    locationName: "Pier 48",
                    eventName: "Founder Dinner",
                    notes: "Finalized records should be queued for account sync"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "morgan-sync")]
        )

        let finalizedContact = try store.finalizeDraft(id: finalizedDraft.id)
        let metadata = try XCTUnwrap(try store.syncMetadata(forContactID: finalizedContact.id), "Finalized contacts must persist durable sync metadata.")
        XCTAssertEqual(metadata.recordID, finalizedContact.id)
        XCTAssertEqual(metadata.entityType, .contact)
        XCTAssertEqual(metadata.state, .pendingUpload)
        XCTAssertEqual(metadata.pendingAssetCount, 1)
        XCTAssertNil(metadata.lastFailure)

        let queued = try store.pendingSyncRecords()
        XCTAssertEqual(queued.map(\.recordID), [finalizedContact.id])
        XCTAssertEqual(queued.first?.entityType, .contact)
        XCTAssertEqual(queued.first?.pendingAssetCount, 1)

        try store.recordSyncFailure(
            for: finalizedContact.id,
            entityType: .contact,
            phase: .recordUpload,
            code: "sync.record.conflict",
            message: "Server rejected stale mutation.",
            at: Date(timeIntervalSince1970: 1_701_200_000)
        )

        let failedMetadata = try XCTUnwrap(try store.syncMetadata(forContactID: finalizedContact.id))
        XCTAssertEqual(failedMetadata.state, .needsAttention)
        XCTAssertEqual(failedMetadata.retryCount, 1)
        XCTAssertEqual(failedMetadata.lastFailure?.phase, .recordUpload)
        XCTAssertEqual(failedMetadata.lastFailure?.code, "sync.record.conflict")
        XCTAssertEqual(failedMetadata.lastFailure?.message, "Server rejected stale mutation.")
        XCTAssertEqual(failedMetadata.lastFailure?.failedAt, Date(timeIntervalSince1970: 1_701_200_000))
    }
}
