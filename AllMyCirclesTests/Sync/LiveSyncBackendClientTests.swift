import XCTest
@testable import AllMyCircles

@MainActor
final class LiveSyncBackendClientTests: XCTestCase {
    func testS01SupportedEntityCoverageRequiresHostedAdapterContract() {
        XCTAssertEqual(
            SyncEntityType.allCases,
            [.contact, .circle, .event, .encounter, .sourceCapture],
            "S01 live continuity must cover the hosted schema-supported entity set end to end."
        )
    }

    func testHostedRuntimeSelectionUsesLiveBackendWhenEnvironmentIsConfigured() async throws {
        let configuration = TestSupport.makeLaunchConfiguration(
            syncRuntimeMode: .live,
            hostedSyncBaseURL: "https://example.supabase.co/rest/v1",
            hostedSyncUserID: "user-live-123",
            hostedSyncBearerToken: "token-123"
        )
        let session = AuthSessionClient(session: AccountSession(status: .signedIn(email: "live@example.com"), userID: configuration.hostedSyncUserID, bearerToken: configuration.hostedSyncBearerToken))
        let backend = AllMyCirclesApp.makeSyncBackend(for: configuration, sessionClient: session)

        XCTAssertTrue(backend is LiveSyncBackendClient)
    }

    func testFailureMetadataExposesStructuredLiveAdapterDiagnostics() async throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let contact = try makeSyncReadyContact(in: store, name: "Needs Hosted Diagnostics")
        let transport = StubLiveSyncTransport()
        let backend = LiveSyncBackendClient(
            configuration: HostedSyncRuntimeConfiguration(
                baseURL: URL(string: "https://example.supabase.co/rest/v1")!,
                userID: "user-live-123",
                bearerToken: nil
            ),
            transport: transport
        )
        let coordinator = SyncCoordinator(store: store, backend: backend)

        await coordinator.resumeIfPossible()

        let metadata = try XCTUnwrap(try store.syncMetadata(forContactID: contact.id))
        let failure = try XCTUnwrap(metadata.lastFailure)
        XCTAssertEqual(metadata.state, .needsAttention)
        XCTAssertEqual(failure.phase, .assetUpload)
        XCTAssertEqual(failure.code, "sync.live.auth.required")
        XCTAssertEqual(
            failure.message,
            "Live continuity requires an authenticated hosted session",
            "S01 diagnostics must preserve the hosted adapter failure summary for future inspection."
        )
        XCTAssertNotNil(metadata.lastAttemptedAt)
        XCTAssertEqual(metadata.retryCount, 1)
    }

    func testLiveBackendUploadAndRecordRequestsUseHostedSchemaContract() async throws {
        let transport = StubLiveSyncTransport()
        let backend = LiveSyncBackendClient(
            configuration: HostedSyncRuntimeConfiguration(
                baseURL: URL(string: "https://example.supabase.co/rest/v1")!,
                userID: "user-live-123",
                bearerToken: "token-123"
            ),
            transport: transport
        )

        let metadata = SyncRecordMetadata(
            recordID: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            entityType: .contact,
            remoteRecordID: nil,
            state: .pendingUpload,
            pendingAssetCount: 1,
            lastAttemptedAt: nil,
            lastSyncedAt: nil,
            retryCount: 0,
            lastFailure: nil
        )
        let asset = SyncAssetPayload(
            assetID: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            localReference: "fixtures/card.jpg",
            originalFilename: "card.jpg",
            mimeType: "image/jpeg"
        )
        let uploadResult = await backend.uploadAsset(asset, for: metadata)
        XCTAssertEqual(uploadResult, .success(remoteAssetID: "asset-22222222-2222-2222-2222-222222222222"))

        let payload = SyncRecordPayload(
            recordID: metadata.recordID,
            entityType: .contact,
            displayName: "Hosted Path Person",
            metadata: metadata,
            assetRemoteIDs: ["asset-22222222-2222-2222-2222-222222222222"]
        )
        let recordResult = await backend.upsertRecord(payload)
        XCTAssertEqual(recordResult, .success(remoteRecordID: "record-11111111-1111-1111-1111-111111111111"))

        XCTAssertEqual(transport.requests.count, 2)
        XCTAssertEqual(transport.requests[0].endpoint.path, "/source_captures")
        XCTAssertEqual(transport.requests[1].endpoint.path, "/contacts")
        XCTAssertEqual(transport.requests[0].bearerToken, "token-123")
        XCTAssertEqual(transport.requests[1].bearerToken, "token-123")
        XCTAssertTrue(String(data: transport.requests[0].body, encoding: .utf8)?.contains("\"user_id\":\"user-live-123\"") == true)
        XCTAssertTrue(String(data: transport.requests[1].body, encoding: .utf8)?.contains("\"full_name\":\"Hosted Path Person\"") == true)
    }
}

@MainActor
private func makeSyncReadyContact(in store: RelationshipMemoryStore, name: String) throws -> Contact {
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
                notes: "Live continuity contract coverage"
            )
        ],
        sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "live-sync-contract")]
    )

    return try store.finalizeDraft(id: draft.id)
}

private final class StubLiveSyncTransport: LiveSyncTransporting {
    struct Request: Equatable {
        let endpoint: HostedEndpoint
        let body: Data
        let bearerToken: String
    }

    private(set) var requests: [Request] = []
    var nextResponse = LiveSyncHTTPResponse(statusCode: 201, bodyData: Data())

    func send(endpoint: HostedEndpoint, body: Data, bearerToken: String, baseURL: URL) async throws -> LiveSyncHTTPResponse {
        requests.append(Request(endpoint: endpoint, body: body, bearerToken: bearerToken))
        return nextResponse
    }
}
