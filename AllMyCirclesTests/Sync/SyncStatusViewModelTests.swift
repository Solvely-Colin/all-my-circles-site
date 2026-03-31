import XCTest
@testable import AllMyCircles

@MainActor
final class SyncStatusViewModelTests: XCTestCase {
    func testStatusDerivationSurfacesLocalOnlySyncingHealthyAndAttentionNeededStatesFromDurableDiagnostics() async throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let session = AuthSessionClient(session: AccountSession(status: .signedOut))
        let coordinator = SyncCoordinator(store: store, backend: SyncBackendClientFake())
        let viewModel = SyncStatusViewModel(session: session, store: store, coordinator: coordinator)

        await viewModel.refresh()
        XCTAssertEqual(viewModel.status.state, .localOnly)
        XCTAssertEqual(viewModel.status.badgeText, "Local only")
        XCTAssertEqual(viewModel.status.pendingCount, 0)
        XCTAssertNil(viewModel.status.lastFailureCode)

        let contact = try makeStatusFixtureContact(in: store)
        coordinator.simulatePhase(.syncing)
        await viewModel.refresh()
        XCTAssertEqual(viewModel.status.state, .syncing)
        XCTAssertEqual(viewModel.status.pendingCount, 1)

        try store.markSyncSuccess(
            for: contact.id,
            entityType: .contact,
            remoteRecordID: "contact-healthy",
            syncedAt: Date(timeIntervalSince1970: 1_701_500_000)
        )
        session.session.status = .signedIn(email: "morgan@example.com")
        coordinator.simulatePhase(.idle)
        await viewModel.refresh()
        XCTAssertEqual(viewModel.status.state, .healthy)
        XCTAssertEqual(viewModel.status.lastSuccessfulSyncAt, Date(timeIntervalSince1970: 1_701_500_000))
        XCTAssertEqual(viewModel.status.accountLabel, "morgan@example.com")

        try store.recordSyncFailure(
            for: contact.id,
            entityType: .contact,
            phase: .recordUpload,
            code: "sync.record.validation",
            message: "Missing backend schema",
            at: Date(timeIntervalSince1970: 1_701_600_000)
        )
        await viewModel.refresh()
        XCTAssertEqual(viewModel.status.state, .needsAttention)
        XCTAssertEqual(viewModel.status.lastFailureCode, "sync.record.validation")
        XCTAssertEqual(viewModel.status.lastFailurePhaseLabel, "Record upload")
        XCTAssertEqual(viewModel.status.retryCount, 1)
        XCTAssertEqual(viewModel.status.lastAttemptedAt, Date(timeIntervalSince1970: 1_701_600_000))
        XCTAssertTrue(viewModel.failureSummary?.contains("Retries: 1") == true)
    }
}

@MainActor
private func makeStatusFixtureContact(in store: RelationshipMemoryStore) throws -> Contact {
    let draft = try store.createDraft(
        captureEntryPoint: .quickAdd,
        processingState: .readyForReview,
        fullName: "Status Person",
        organizationName: "Status Labs",
        encounterDrafts: [
            EncounterDraft(
                occurredAt: Date(timeIntervalSince1970: 1_701_400_000),
                locationName: "Mission Cafe",
                eventName: "Status Check",
                notes: "Status fixture"
            )
        ],
        sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "status-fixture")]
    )
    return try store.finalizeDraft(id: draft.id)
}
