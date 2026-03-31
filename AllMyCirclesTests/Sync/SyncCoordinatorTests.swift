import XCTest
@testable import AllMyCircles

@MainActor
final class SyncCoordinatorTests: XCTestCase {
    func testReconnectResumeUploadsAssetsBeforeFinalizingRecordAndLeavesInspectableFailureStateWhenUploadFails() async throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let contact = try makeSyncReadyContact(in: store)
        let backend = SyncBackendClientFake()
        let coordinator = SyncCoordinator(store: store, backend: backend)

        backend.isNetworkReachable = false
        await coordinator.enqueuePendingWork()
        let pausedPhase = coordinator.runState.phase
        XCTAssertEqual(pausedPhase, .pausedOffline)
        XCTAssertEqual(backend.operations, [], "Coordinator should not attempt outbound work while offline.")

        backend.isNetworkReachable = true
        backend.assetUploadResults = [.success(remoteAssetID: "asset-001")]
        backend.recordUpsertResults = [.success(remoteRecordID: "contact-001")]

        await coordinator.resumeIfPossible()

        XCTAssertEqual(backend.operations.map(\.kind), [.uploadAsset, .upsertRecord])
        let idlePhase = coordinator.runState.phase
        XCTAssertEqual(idlePhase, .idle)
        let syncedMetadata = try XCTUnwrap(try store.syncMetadata(forContactID: contact.id))
        XCTAssertEqual(syncedMetadata.state, .synced)
        XCTAssertEqual(syncedMetadata.remoteRecordID, "contact-001")
        XCTAssertEqual(syncedMetadata.pendingAssetCount, 0)
        XCTAssertNotNil(syncedMetadata.lastSyncedAt)

        let failingStore = try RelationshipMemoryStore(inMemory: true)
        let failingContact = try makeSyncReadyContact(in: failingStore, name: "Failure Path")
        let failingBackend = SyncBackendClientFake()
        failingBackend.isNetworkReachable = true
        failingBackend.assetUploadResults = [.failure(code: "sync.asset.timeout", message: "Upload timed out")]
        let failingCoordinator = SyncCoordinator(store: failingStore, backend: failingBackend)

        await failingCoordinator.resumeIfPossible()

        XCTAssertEqual(failingBackend.operations.map(\.kind), [.uploadAsset])
        let attentionPhase = failingCoordinator.runState.phase
        XCTAssertEqual(attentionPhase, .needsAttention)
        let failedMetadata = try XCTUnwrap(try failingStore.syncMetadata(forContactID: failingContact.id))
        XCTAssertEqual(failedMetadata.state, .needsAttention)
        XCTAssertEqual(failedMetadata.lastFailure?.phase, .assetUpload)
        XCTAssertEqual(failedMetadata.lastFailure?.code, "sync.asset.timeout")
        XCTAssertEqual(failedMetadata.pendingAssetCount, 1)
    }
}

@MainActor
private func makeSyncReadyContact(in store: RelationshipMemoryStore, name: String = "Jordan Resume") throws -> Contact {
    let draft = try store.createDraft(
        captureEntryPoint: .quickAdd,
        processingState: .readyForReview,
        fullName: name,
        organizationName: "Studio North",
        encounterDrafts: [
            EncounterDraft(
                occurredAt: Date(timeIntervalSince1970: 1_701_300_000),
                locationName: "Pier 48",
                eventName: "Founder Dinner",
                notes: "Ready for sync queue"
            )
        ],
        sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "sync-ready")]
    )
    return try store.finalizeDraft(id: draft.id)
}
