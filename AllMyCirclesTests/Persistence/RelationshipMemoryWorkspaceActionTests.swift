import Foundation
import XCTest
@testable import AllMyCircles

@MainActor
final class RelationshipMemoryWorkspaceActionTests: XCTestCase {
    func testExplicitCircleMembershipBulkUpdatesMutateOnlySelectedContactIDs() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeWorkspaceActionFixture(store: store)

        let result = try store.applyBulkCircleMembership(
            selectedContactIDs: fixture.selectedContactIDs,
            circleID: fixture.targetCircleID,
            operation: .add
        )
        let memberIDs = try store.fetchMembers(in: fixture.targetCircleID).map(\.id)

        XCTAssertEqual(result.updatedCount, 1)
        XCTAssertEqual(result.skippedCount, 1)
        XCTAssertEqual(result.circleID, fixture.targetCircleID)
        XCTAssertEqual(result.operation, .add)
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
            try store.applyBulkCircleMembership(
                selectedContactIDs: fixture.selectedContactIDs + [missingContactID],
                circleID: fixture.targetCircleID,
                operation: .add
            )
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
        XCTAssertEqual(
            Set(memberIDs),
            Set(fixture.preexistingMemberIDs),
            "Bulk failures must leave previously unrelated circle membership untouched."
        )
    }

    func testCuratedWorkspaceExportHelperProducesStableHeadersAndExcludesInternalOnlyFields() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeWorkspaceActionFixture(store: store)

        let export = try store.curatedWorkspaceCSVExport(
            selectedContactIDs: fixture.selectedContactIDs,
            query: ContactWorkspaceQuery(
                circleIDs: [fixture.visibleWorkspaceCircleID],
                sort: .lastEncounterDesc,
                page: 1,
                pageSize: 20,
                selectedPersonID: fixture.selectedContactIDs.last
            )
        )

        XCTAssertEqual(export.headers, [
            "Full Name",
            "Organization",
            "Role Title",
            "Circles",
            "Last Encounter Date",
            "Last Encounter Event",
            "Last Encounter Location",
            "Notes"
        ])
        XCTAssertEqual(export.rowCount, 2)
        XCTAssertEqual(export.columnCount, 8)
        XCTAssertNotNil(
            export.filename.range(
                of: #"^all-my-circles-workspace-export-\d{4}-\d{2}-\d{2}\.csv$"#,
                options: .regularExpression
            )
        )
        XCTAssertTrue(export.csv.contains("Morgan Diaz"))
        XCTAssertTrue(export.csv.contains("Jordan Lee"))
        XCTAssertFalse(export.csv.contains("remoteAssetID"))
        XCTAssertFalse(export.csv.contains("asset-jordan"))
        XCTAssertFalse(export.csv.contains("originalFilename"))
        XCTAssertFalse(export.csv.contains("manualQuickAdd"))
        XCTAssertFalse(export.csv.contains("recall-morgan"))

        let jordanRow = try XCTUnwrap(export.rows.first(where: { $0.fullName == "Jordan Lee" }))
        XCTAssertEqual(jordanRow.organization, "Studio North")
        XCTAssertEqual(jordanRow.roleTitle, "Operator")
        XCTAssertEqual(jordanRow.circles, "Builders; Climate")
        XCTAssertEqual(jordanRow.lastEncounterEvent, "Workspace Bulk Edit Review")
        XCTAssertEqual(jordanRow.lastEncounterLocation, "Atlas Hall")
        XCTAssertEqual(jordanRow.notes, "Already in climate so skipped-count semantics stay testable.")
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
