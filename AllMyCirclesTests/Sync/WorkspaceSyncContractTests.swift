import XCTest
@testable import AllMyCircles

@MainActor
final class WorkspaceSyncContractTests: XCTestCase {
    func testHostedWorkspaceSyncContractRequiresWorkspaceGradeContactContext() async throws {
        let fixture = try makeWorkspaceSyncContractFixture()
        let transport = WorkspaceSyncRecordingTransport()
        let backend = LiveSyncBackendClient(
            configuration: HostedSyncRuntimeConfiguration(
                baseURL: URL(string: "https://example.supabase.co/rest/v1")!,
                userID: "workspace-user-123",
                bearerToken: "continuity-token-123"
            ),
            transport: transport
        )

        let result = await backend.upsertRecord(fixture.payload)
        XCTAssertEqual(result, .success(remoteRecordID: "record-\(fixture.payload.recordID.uuidString.lowercased())"))

        let request = try XCTUnwrap(transport.requests.last)
        let body = try XCTUnwrap(try JSONSerialization.jsonObject(with: request.body) as? [String: Any])

        XCTAssertEqual(
            body["organization_name"] as? String,
            fixture.organizationName,
            "S02 hosted workspace sync must carry organization_name so all-contacts workspace rows do not degrade into blank shells."
        )
        XCTAssertEqual(
            body["notes"] as? String,
            fixture.notes,
            "S02 hosted workspace sync must publish contact notes for organization and timeline context."
        )
        XCTAssertEqual(
            Set(body["interest_tags"] as? [String] ?? []),
            Set(fixture.expectedInterestTags),
            "S02 hosted workspace sync must carry structured interest tags so workspace search works across synchronized contacts."
        )
        XCTAssertEqual(
            (body["circle_memberships"] as? [[String: Any]])?.first?["circle_name"] as? String,
            fixture.circleName,
            "S02 hosted workspace sync must include circle membership context instead of requiring the web workspace to reconstruct it from recentPeople."
        )
        XCTAssertEqual(
            (body["encounter_context"] as? [[String: Any]])?.first?["event_name"] as? String,
            fixture.eventName,
            "S02 hosted workspace sync must include encounter/event context for selected-person timeline surfaces."
        )
        XCTAssertEqual(
            (body["encounter_context"] as? [[String: Any]])?.first?["location_name"] as? String,
            fixture.locationName,
            "S02 hosted workspace sync must keep encounter location context alongside the event name."
        )
        XCTAssertEqual(
            (body["source_capture_references"] as? [[String: Any]])?.first?["original_filename"] as? String,
            fixture.originalFilename,
            "S02 hosted workspace sync must carry source-capture references so timeline continuity stays inspectable."
        )
    }

    func testHostedWorkspaceSyncContractPreservesStructuredInvalidPayloadDiagnostics() async throws {
        let fixture = try makeWorkspaceSyncContractFixture()
        let transport = WorkspaceSyncRecordingTransport()
        transport.nextResponse = LiveSyncHTTPResponse(
            statusCode: 422,
            bodyData: Data(#"{"code":"sync.live.workspace.invalid_payload","message":"Hosted workspace payload omitted encounter_context."}"#.utf8)
        )
        let backend = LiveSyncBackendClient(
            configuration: HostedSyncRuntimeConfiguration(
                baseURL: URL(string: "https://example.supabase.co/rest/v1")!,
                userID: "workspace-user-123",
                bearerToken: "continuity-token-123"
            ),
            transport: transport
        )

        let result = await backend.upsertRecord(fixture.payload)
        XCTAssertEqual(
            result,
            .failure(code: "sync.live.workspace.invalid_payload", message: "Hosted workspace payload omitted encounter_context."),
            "S02 hosted workspace failures must preserve structured backend codes/messages instead of collapsing into transport-level HTTP summaries."
        )
    }
}

private struct WorkspaceSyncContractFixture {
    let payload: SyncRecordPayload
    let organizationName: String
    let notes: String
    let expectedInterestTags: [String]
    let circleName: String
    let eventName: String
    let locationName: String
    let originalFilename: String
}

@MainActor
private func makeWorkspaceSyncContractFixture() throws -> WorkspaceSyncContractFixture {
    let store = try RelationshipMemoryStore(inMemory: true)
    let notes = "Climate founder community operator keeping timeline context intact."
    let originalFilename = "zara-summit.vcf"
    let draft = try store.createDraft(
        captureEntryPoint: .quickAdd,
        processingState: .readyForReview,
        fullName: "Zara Hidden",
        organizationName: "Quiet Orbit",
        roleTitle: "Operator",
        notes: notes,
        encounterDrafts: [
            EncounterDraft(
                occurredAt: Date(timeIntervalSince1970: 1_701_500_000),
                locationName: "Atlas Hall",
                eventName: "Summit Debrief",
                notes: "Climate summit workspace follow-up"
            )
        ],
        sourceCaptures: [
            SourceCaptureDraft(
                captureKind: .manualQuickAdd,
                assetReference: "capture://zara-hidden",
                originalFilename: originalFilename
            )
        ]
    )
    let contact = try store.finalizeDraft(id: draft.id)

    let builders = Circle(
        name: "Builders",
        emoji: "⚒️",
        notes: "Workspace organizers",
        smartRuleSeedMetadata: ["interests": ["climate", "community", "founder"]]
    )
    let summit = Event(name: "Summit Debrief", venueName: "Atlas Hall", notes: "Selected-person timeline coverage")
    try store.save(circle: builders)
    try store.save(event: summit)
    try store.addContact(contact, to: builders)
    try store.linkMostRecentEncounter(for: contact, to: summit)

    return WorkspaceSyncContractFixture(
        payload: try store.syncPayload(for: contact.id, assetRemoteIDs: ["asset-zara-hidden-1"]),
        organizationName: "Quiet Orbit",
        notes: notes,
        expectedInterestTags: ["climate", "community", "founder"],
        circleName: "Builders",
        eventName: "Summit Debrief",
        locationName: "Atlas Hall",
        originalFilename: originalFilename
    )
}

private final class WorkspaceSyncRecordingTransport: LiveSyncTransporting {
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
