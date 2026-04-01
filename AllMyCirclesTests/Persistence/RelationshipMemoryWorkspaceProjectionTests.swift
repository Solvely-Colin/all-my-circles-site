import XCTest
@testable import AllMyCircles

@MainActor
final class RelationshipMemoryWorkspaceProjectionTests: XCTestCase {
    func testWorkspaceQuerySupportsAllContactSearchFiltersSortOrderAndStableRowIdentity() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeWorkspaceProjectionFixture(store: store)

        let workspace = try store.fetchWorkspace(
            query: ContactWorkspaceQuery(
                text: "summit climate",
                circleIDs: [fixture.buildersCircleID],
                eventIDs: [fixture.summitEventID],
                sort: .lastEncounterDesc,
                page: 1,
                pageSize: 20,
                selectedPersonID: fixture.offPageSelectedContactID
            )
        )

        XCTAssertEqual(
            workspace.rows.map(\.id),
            [fixture.inPageMatchContactID, fixture.offPageSelectedContactID],
            "S02 workspace search must query the synchronized relationship-memory set with stable row ids across circle/event filters instead of flattening to a recent-only shell."
        )
        XCTAssertEqual(
            workspace.querySummary,
            ContactWorkspaceQuerySummary(
                query: "summit climate",
                appliedFilters: ContactWorkspaceAppliedFilters(
                    circleIDs: [fixture.buildersCircleID],
                    eventIDs: [fixture.summitEventID]
                ),
                sort: .lastEncounterDesc,
                page: 1,
                pageSize: 20,
                totalCount: 2,
                selectedPersonID: fixture.offPageSelectedContactID
            )
        )
        XCTAssertEqual(
            workspace.selectedPersonTimeline.first?.eventName,
            "Summit Debrief",
            "S02 selected-person workspace context should carry encounter timeline details alongside the filtered row results."
        )
        XCTAssertEqual(
            workspace.selectedPersonTimeline.first?.sourceLabels.first,
            "Quick Add",
            "S02 timeline rows should keep source-capture provenance visible for later inspection."
        )
    }

    func testWorkspaceProjectionKeepsAllContactsPaginationAndSelectedTimelineBeyondRecentTwenty() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeWorkspaceProjectionFixture(store: store)

        let workspace = try store.fetchWorkspace(
            query: ContactWorkspaceQuery(
                sort: .lastEncounterDesc,
                page: 1,
                pageSize: 20,
                selectedPersonID: fixture.offPageSelectedContactID
            )
        )

        XCTAssertEqual(workspace.rows.count, 20)
        XCTAssertEqual(
            workspace.querySummary.totalCount,
            fixture.totalContactCount,
            "S02 workspace rows must be projected from all synchronized contacts, not the recent-only top 20 shell."
        )
        XCTAssertEqual(workspace.pagination.totalPages, 2)
        XCTAssertFalse(
            workspace.rows.contains(where: { $0.id == fixture.offPageSelectedContactID }),
            "S02 page-level rows should stay paginated even when the selected contact lives outside the current page."
        )
        XCTAssertEqual(
            workspace.selectedPersonID,
            fixture.offPageSelectedContactID,
            "S02 selected-person timeline state must resolve by stable row id even when the chosen contact is outside the current page slice."
        )
        XCTAssertEqual(workspace.selectedPersonTimeline.first?.eventName, "Summit Debrief")
        XCTAssertEqual(workspace.selectedPersonTimeline.first?.sourceLabels.first, "Quick Add")
    }

    func testWorkspaceEmptyStateDiagnosticsStayStructuredWithoutRecentPeopleFallback() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeWorkspaceProjectionFixture(store: store)

        let workspace = try store.fetchWorkspace(
            query: ContactWorkspaceQuery(
                text: "missing-zebra",
                circleIDs: [fixture.buildersCircleID],
                eventIDs: [fixture.summitEventID],
                sort: .lastEncounterDesc,
                page: 1,
                pageSize: 20
            )
        )

        XCTAssertEqual(workspace.rows, [])
        XCTAssertEqual(
            workspace.emptyState,
            ContactWorkspaceEmptyState(
                reasonCode: .noMatches,
                summary: "No contacts matched the current all-contacts workspace filters.",
                appliedFilters: ContactWorkspaceAppliedFilters(
                    circleIDs: [fixture.buildersCircleID],
                    eventIDs: [fixture.summitEventID]
                )
            )
        )
        XCTAssertEqual(workspace.querySummary.query, "missing-zebra")
        XCTAssertNil(workspace.querySummary.selectedPersonID)
        XCTAssertEqual(workspace.pagination.totalCount, 0)
    }
}

private struct WorkspaceProjectionFixture {
    let buildersCircleID: UUID
    let summitEventID: UUID
    let inPageMatchContactID: UUID
    let offPageSelectedContactID: UUID
    let totalContactCount: Int
}

@MainActor
private func makeWorkspaceProjectionFixture(store: RelationshipMemoryStore) throws -> WorkspaceProjectionFixture {
    store.setEntitlementSnapshot(makePaidEntitlementSnapshot())

    let builders = Circle(
        name: "Builders",
        emoji: "⚒️",
        notes: "Founders and operators building communities.",
        smartRuleSeedMetadata: ["interests": ["climate", "community", "founder"]]
    )
    let summit = Event(name: "Summit Debrief", venueName: "Atlas Hall", notes: "Post-event founder catch-up")

    try store.save(circle: builders)
    try store.save(event: summit)

    var inPageMatchContactID: UUID?
    var offPageSelectedContactID: UUID?

    for index in 1...25 {
        let isWorkspaceMatch = index == 5 || index == 25
        let occurredAt = Date(timeIntervalSince1970: 1_700_000_000 + Double((26 - index) * 10_000))
        let notes = isWorkspaceMatch
            ? "Climate founder community follow-up from the summit workspace contract."
            : "General relationship memory for workspace projection coverage."

        let draft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: String(format: "Workspace Person %02d", index),
            organizationName: isWorkspaceMatch ? "Quiet Orbit" : "Org \(index)",
            roleTitle: isWorkspaceMatch ? "Operator" : "Member",
            notes: notes,
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: occurredAt,
                    locationName: isWorkspaceMatch ? "Atlas Hall" : "Studio \(index)",
                    eventName: isWorkspaceMatch ? "Summit Debrief" : "General Catch-up \(index)",
                    notes: isWorkspaceMatch ? "Summit climate workspace discussion \(index)" : "General follow-up \(index)"
                )
            ],
            sourceCaptures: [
                SourceCaptureDraft(
                    captureKind: .manualQuickAdd,
                    originalFilename: isWorkspaceMatch ? "workspace-person-\(index).vcf" : "person-\(index).vcf"
                )
            ]
        )

        try store.setMatchDecision(.keepSeparate, forDraftID: draft.id)
        let contact = try store.finalizeDraft(id: draft.id)
        if isWorkspaceMatch {
            try store.addContact(contact, to: builders)
            try store.linkMostRecentEncounter(for: contact, to: summit)
        }

        if index == 5 {
            inPageMatchContactID = contact.id
        }
        if index == 25 {
            offPageSelectedContactID = contact.id
        }
    }

    return WorkspaceProjectionFixture(
        buildersCircleID: builders.id,
        summitEventID: summit.id,
        inPageMatchContactID: try XCTUnwrap(inPageMatchContactID),
        offPageSelectedContactID: try XCTUnwrap(offPageSelectedContactID),
        totalContactCount: 25
    )
}

private func makePaidEntitlementSnapshot(referenceDate: Date = .now) -> EntitlementSnapshot {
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
