import Foundation
import XCTest
@testable import AllMyCircles

@MainActor
final class RelationshipMemoryWorkspaceActionTests: XCTestCase {
    func testExplicitCircleMembershipBulkUpdatesMutateOnlySelectedContactIDs() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeWorkspaceActionFixture(store: store)

        for contactID in fixture.selectedContactIDs {
            try store.setMembership(contactID: contactID, circleID: fixture.targetCircleID, isMember: true)
        }

        let memberIDs = try store.fetchMembers(in: fixture.targetCircleID).map(\.id)

        XCTAssertTrue(
            fixture.selectedContactIDs.allSatisfy(memberIDs.contains),
            "S03 bulk circle membership updates must apply to every explicit selected contact id."
        )
        XCTAssertFalse(
            memberIDs.contains(fixture.unselectedVisibleContactID),
            "S03 bulk circle membership updates must not drift to every visible workspace row when the user only selected explicit targets."
        )
        XCTAssertEqual(
            Set(memberIDs),
            Set(fixture.selectedContactIDs + fixture.preexistingMemberIDs),
            "S03 batch circle membership behavior should stay relationship-first and explicit-id scoped."
        )
    }

    func testInvalidExplicitTargetStillSurfacesDiagnosableStoreFailure() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeWorkspaceActionFixture(store: store)
        let missingContactID = UUID()

        XCTAssertThrowsError(
            try store.setMembership(contactID: missingContactID, circleID: fixture.targetCircleID, isMember: true)
        ) { error in
            XCTAssertEqual(
                error as? RelationshipMemoryStore.StoreError,
                .contactNotFound(missingContactID),
                "S03 invalid bulk targets must fail with a diagnosable store signal instead of becoming a silent no-op."
            )
        }

        let memberIDs = try store.fetchMembers(in: fixture.targetCircleID).map(\.id)
        XCTAssertFalse(
            memberIDs.contains(fixture.unselectedVisibleContactID),
            "A bad explicit target id must not mutate unrelated contacts while the action fails."
        )
    }

    func testCuratedWorkspaceExportHelperIsStillMissingAndMustBecomeNamedContract() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeWorkspaceActionFixture(store: store)
        let workspace = try store.fetchWorkspace(
            query: ContactWorkspaceQuery(
                circleIDs: [fixture.visibleWorkspaceCircleID],
                sort: .lastEncounterDesc,
                page: 1,
                pageSize: 20,
                selectedPersonID: fixture.selectedContactIDs.last
            )
        )
        let selectedSourceCapture = try XCTUnwrap(workspace.selectedPersonContinuity.sourceCaptures.first)
        let storeSource = try loadRelationshipMemoryStoreSource()

        guard storeSource.contains("curatedWorkspaceCSVExport") else {
            XCTFail(
                "S03 requires RelationshipMemoryStore.curatedWorkspaceCSVExport(selectedContactIDs:query:) so the workspace can emit stable CSV headers and exclude internal-only fields. The current store only exposes raw workspace rows plus continuity captures such as \(selectedSourceCapture.originalFilename) (remoteAssetID present: \(selectedSourceCapture.remoteAssetID != nil))."
            )
            return
        }

        for header in [
            "Full Name",
            "Organization",
            "Role Title",
            "Circles",
            "Last Encounter Date",
            "Last Encounter Event",
            "Last Encounter Location",
            "Notes"
        ] {
            XCTAssertTrue(
                storeSource.contains("\"\(header)\""),
                "S03 curated workspace export must keep a stable CSV header for \(header)."
            )
        }
    }
}

private struct WorkspaceActionFixture {
    let visibleWorkspaceCircleID: UUID
    let targetCircleID: UUID
    let selectedContactIDs: [UUID]
    let unselectedVisibleContactID: UUID
    let preexistingMemberIDs: [UUID]
}

@MainActor
private func makeWorkspaceActionFixture(store: RelationshipMemoryStore) throws -> WorkspaceActionFixture {
    store.setEntitlementSnapshot(makePaidWorkspaceEntitlementSnapshot())

    let builders = Circle(
        name: "Builders",
        emoji: "⚒️",
        notes: "Visible workspace filter for explicit selection coverage.",
        smartRuleSeedMetadata: ["interests": ["community", "founder"]]
    )
    let climate = Circle(
        name: "Climate",
        emoji: "🌱",
        notes: "Bulk target circle for S03.",
        smartRuleSeedMetadata: ["interests": ["climate"]]
    )

    try store.save(circle: builders)
    try store.save(circle: climate)

    let people: [(name: String, organization: String, role: String, notes: String)] = [
        ("Morgan Diaz", "River Labs", "Community systems builder", "Explicit bulk target for climate circle add."),
        ("Jordan Lee", "Studio North", "Operator", "Already in climate so skipped-count semantics stay testable."),
        ("Ava Stone", "Continuity Labs", "Founder", "Visible but intentionally not selected for the bulk action contract.")
    ]

    var finalizedContacts: [Contact] = []
    for person in people {
        let draft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: person.name,
            organizationName: person.organization,
            roleTitle: person.role,
            notes: person.notes,
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_000_000),
                    locationName: "Atlas Hall",
                    eventName: "Workspace Bulk Edit Review",
                    notes: "Relationship-first bulk edit workspace fixture."
                )
            ],
            sourceCaptures: [
                SourceCaptureDraft(
                    captureKind: .manualQuickAdd,
                    originalFilename: person.name.replacingOccurrences(of: " ", with: "-").lowercased() + ".vcf"
                )
            ]
        )

        try store.setMatchDecision(.keepSeparate, forDraftID: draft.id)
        let finalized = try store.finalizeDraft(id: draft.id)
        try store.addContact(finalized, to: builders)
        finalizedContacts.append(finalized)
    }

    try store.setMembership(contactID: finalizedContacts[1].id, circleID: climate.id, isMember: true)

    return WorkspaceActionFixture(
        visibleWorkspaceCircleID: builders.id,
        targetCircleID: climate.id,
        selectedContactIDs: [finalizedContacts[0].id, finalizedContacts[1].id],
        unselectedVisibleContactID: finalizedContacts[2].id,
        preexistingMemberIDs: [finalizedContacts[1].id]
    )
}

private func makePaidWorkspaceEntitlementSnapshot(referenceDate: Date = .now) -> EntitlementSnapshot {
    EntitlementSnapshot(
        tier: .paid,
        source: .backendAuthenticated,
        contactUsage: ContactUsageSnapshot(used: 0, limit: nil, remaining: nil),
        featureGates: EntitlementFeatureGates(
            followUpReminders: true,
            workspaceExport: true,
            bulkOperations: true
        ),
        refresh: EntitlementRefreshMetadata(
            fetchedAt: referenceDate,
            lastSuccessfulAt: referenceDate,
            staleAfterSeconds: EntitlementSnapshot.defaultRefreshWindowSeconds,
            isStale: false
        ),
        attention: EntitlementAttentionState(
            state: .ok,
            code: nil,
            summary: nil
        )
    )
}

private func loadRelationshipMemoryStoreSource(file: StaticString = #filePath) throws -> String {
    let testFileURL = URL(fileURLWithPath: String(describing: file))
    let repositoryRoot = testFileURL
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
    let sourceURL = repositoryRoot
        .appendingPathComponent("AllMyCircles")
        .appendingPathComponent("Core")
        .appendingPathComponent("Persistence")
        .appendingPathComponent("RelationshipMemoryStore.swift")
    return try String(contentsOf: sourceURL, encoding: .utf8)
}
