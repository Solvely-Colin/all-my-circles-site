import XCTest
@testable import AllMyCircles

@MainActor
final class RelationshipMemoryRecallPersistenceTests: XCTestCase {
    func testRecallQueryMatchesCompanyCircleEventLocationNotesAndInterestMetadataWithDeterministicRecencyOrdering() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeRecallFixture(store: store)

        let companyResults = try store.fetchContacts(matching: .text("river"))
        XCTAssertEqual(companyResults.map(\ .contact.fullName), ["Morgan Diaz"])
        XCTAssertEqual(companyResults.first?.matchReasons.map(\ .label), ["Company"])

        let circleResults = try store.fetchContacts(matching: .text("builders"))
        XCTAssertEqual(circleResults.map(\ .contact.fullName), ["Jordan Lee", "Morgan Diaz"])
        XCTAssertEqual(circleResults.first?.matchReasons.map(\ .label), ["Circle"])

        let eventResults = try store.fetchContacts(matching: .text("founder dinner"))
        XCTAssertEqual(eventResults.map(\ .contact.fullName), ["Jordan Lee", "Morgan Diaz"])
        XCTAssertTrue(eventResults.allSatisfy { $0.matchReasons.contains(where: { $0.dimension == .event }) })

        let locationResults = try store.fetchContacts(matching: .text("pier 48"))
        XCTAssertEqual(locationResults.map(\ .contact.fullName), ["Jordan Lee", "Morgan Diaz"])
        XCTAssertEqual(locationResults.first?.matchReasons.map(\ .label), ["Location"])

        let notesResults = try store.fetchContacts(matching: .text("climate"))
        XCTAssertEqual(notesResults.map(\ .contact.fullName), ["Jordan Lee"])
        XCTAssertEqual(notesResults.first?.matchReasons.map(\ .label), ["Interest", "Notes"])

        let interestResults = try store.fetchContacts(matching: .text("community"))
        XCTAssertEqual(interestResults.map(\ .contact.fullName), ["Jordan Lee", "Morgan Diaz"])
        XCTAssertTrue(interestResults.allSatisfy { $0.matchReasons.contains(where: { $0.dimension == .interest }) })

        let combinedResults = try store.fetchContacts(matching: .text("founder community"))
        XCTAssertEqual(combinedResults.map(\ .contact.fullName), ["Jordan Lee", "Morgan Diaz"])
        XCTAssertTrue(combinedResults.first?.matchReasons.contains(where: { $0.dimension == .event }) == true)
        XCTAssertTrue(combinedResults.first?.matchReasons.contains(where: { $0.dimension == .interest }) == true)
        XCTAssertEqual(combinedResults.first?.matchedTerms, ["community", "founder"])

        XCTAssertEqual(fixture.recencyAnchorOrder, ["Jordan Lee", "Morgan Diaz", "Priya Shah"])
    }

    func testRecallQuerySupportsContextFiltersAndNoMatchDiagnostics() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makeRecallFixture(store: store)

        let filteredResults = try store.fetchContacts(
            matching: .text("founder"),
            filters: [.circleIDs([fixture.builderCircleID]), .eventIDs([fixture.founderDinnerID])]
        )
        XCTAssertEqual(filteredResults.map(\ .contact.fullName), ["Jordan Lee", "Morgan Diaz"])
        XCTAssertTrue(filteredResults.allSatisfy { result in
            result.matchReasons.contains(where: { $0.dimension == .event })
        })

        let empty = try store.fetchContacts(
            matching: .text("nonexistent memory"),
            filters: [.circleIDs([fixture.builderCircleID])]
        )
        XCTAssertTrue(empty.isEmpty)

        let diagnostics = try XCTUnwrap(
            try store.recallDiagnostics(
                for: .text("nonexistent memory"),
                filters: [.circleIDs([fixture.builderCircleID])]
            )
        )
        XCTAssertEqual(diagnostics.normalizedQuery, "nonexistent memory")
        XCTAssertEqual(diagnostics.appliedFilters, [.circleIDs([fixture.builderCircleID])])
        XCTAssertEqual(diagnostics.emptyStateReason, .noMatches)
        XCTAssertEqual(diagnostics.suggestedFallback, .adjustFilters)
    }
}

private struct RecallFixture {
    let builderCircleID: UUID
    let founderDinnerID: UUID
    let recencyAnchorOrder: [String]
}

@MainActor
private func makeRecallFixture(store: RelationshipMemoryStore) throws -> RecallFixture {
    let morganDraft = try store.createDraft(
        captureEntryPoint: .quickAdd,
        processingState: .readyForReview,
        fullName: "Morgan Diaz",
        organizationName: "River Labs",
        notes: "Builder focused on community systems.",
        encounterDrafts: [
            EncounterDraft(
                occurredAt: Date(timeIntervalSince1970: 1_700_000_000),
                locationName: "Pier 48",
                eventName: "Founder Dinner",
                notes: "Talked about community partnerships"
            )
        ],
        sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd)]
    )
    let jordanDraft = try store.createDraft(
        captureEntryPoint: .quickAdd,
        processingState: .readyForReview,
        fullName: "Jordan Lee",
        organizationName: "Studio North",
        notes: "Climate and community operator.",
        encounterDrafts: [
            EncounterDraft(
                occurredAt: Date(timeIntervalSince1970: 1_700_400_000),
                locationName: "Pier 48",
                eventName: "Founder Dinner",
                notes: "Climate salon follow-up"
            )
        ],
        sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd)]
    )
    let priyaDraft = try store.createDraft(
        captureEntryPoint: .quickAdd,
        processingState: .readyForReview,
        fullName: "Priya Shah",
        organizationName: "Atlas Bio",
        notes: "Met through healthtech office hours.",
        encounterDrafts: [
            EncounterDraft(
                occurredAt: Date(timeIntervalSince1970: 1_699_900_000),
                locationName: "Design Hall",
                eventName: "Health Jam",
                notes: "Bio tooling intro"
            )
        ],
        sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd)]
    )

    let morgan = try store.finalizeDraft(id: morganDraft.id)
    let jordan = try store.finalizeDraft(id: jordanDraft.id)
    _ = try store.finalizeDraft(id: priyaDraft.id)

    let builders = Circle(
        name: "Builders",
        emoji: "⚒️",
        notes: "People building founder communities.",
        smartRuleSeedMetadata: ["interests": ["community", "founders"]]
    )
    let founderDinner = Event(name: "Founder Dinner", venueName: "Pier 48", notes: "Quarterly founder salon")

    try store.save(circle: builders)
    try store.save(event: founderDinner)
    try store.addContact(morgan, to: builders)
    try store.addContact(jordan, to: builders)
    try store.linkMostRecentEncounter(for: morgan, to: founderDinner)
    try store.linkMostRecentEncounter(for: jordan, to: founderDinner)
    try store.recordEncounter(
        for: jordan.id,
        occurredAt: Date(timeIntervalSince1970: 1_700_500_000),
        locationName: "Pier 48",
        eventName: "Founder Dinner",
        notes: "Community dinner recap",
        eventID: founderDinner.id
    )

    return RecallFixture(
        builderCircleID: builders.id,
        founderDinnerID: founderDinner.id,
        recencyAnchorOrder: try store.fetchRecentContacts(limit: 3).map(\ .fullName)
    )
}
