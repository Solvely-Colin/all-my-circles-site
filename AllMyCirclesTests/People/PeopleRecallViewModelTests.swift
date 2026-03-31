import XCTest
@testable import AllMyCircles

@MainActor
final class PeopleRecallViewModelTests: XCTestCase {
    func testRecallStateKeepsRecentPeopleUntilQueryActivatesAndBuildsDetailReadyResults() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makePeopleRecallFixture(store: store)
        let viewModel = PeopleOrganizationViewModel(store: store)

        try viewModel.refresh()

        XCTAssertEqual(viewModel.recallQuery, "")
        XCTAssertFalse(viewModel.isRecallActive)
        XCTAssertEqual(viewModel.visiblePeopleSection, .recent)
        XCTAssertEqual(viewModel.recentPeople.map(\ .fullName), ["Jordan Lee", "Morgan Diaz", "Priya Shah"])
        XCTAssertTrue(viewModel.recallResults.isEmpty)

        try viewModel.updateRecallQuery("founder")

        XCTAssertEqual(viewModel.recallQuery, "founder")
        XCTAssertTrue(viewModel.isRecallActive)
        XCTAssertEqual(viewModel.visiblePeopleSection, .results)
        XCTAssertEqual(viewModel.recallResults.map(\ .fullName), ["Jordan Lee"])
        XCTAssertEqual(viewModel.recallResults.first?.matchReasons.map(\ .label), ["Event", "Interest"])

        let detail = try XCTUnwrap(viewModel.personDetail(for: fixture.jordanID))
        XCTAssertEqual(detail.contact.fullName, "Jordan Lee")
        XCTAssertEqual(detail.encounterTimeline.first?.eventName, "Founder Dinner")
        XCTAssertEqual(viewModel.recallResults.first?.personDetailSnapshot, detail)
    }

    func testRecallFiltersEmptyStateDiagnosticsAndResultMatchReasonsComeFromStoreContract() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let fixture = try makePeopleRecallFixture(store: store)
        let viewModel = PeopleOrganizationViewModel(store: store)

        try viewModel.refresh()
        try viewModel.setRecallFilters([.circleIDs([fixture.buildersCircleID])])
        try viewModel.updateRecallQuery("climate")

        XCTAssertEqual(viewModel.recallFilters, [.circleIDs([fixture.buildersCircleID])])
        XCTAssertEqual(viewModel.recallResults.map(\ .fullName), ["Jordan Lee"])
        XCTAssertEqual(viewModel.recallResults.first?.matchReasons.map(\ .label), ["Interest", "Notes"])

        try viewModel.updateRecallQuery("impossible")

        XCTAssertTrue(viewModel.recallResults.isEmpty)
        XCTAssertEqual(viewModel.visiblePeopleSection, .empty)
        XCTAssertEqual(viewModel.emptyRecallState?.title, "No recall matches")
        XCTAssertEqual(viewModel.emptyRecallState?.message, "Try a different name, company, event, location, note, or interest.")
        XCTAssertEqual(viewModel.emptyRecallState?.appliedFiltersSummary, "Builders")
    }
}

private struct PeopleRecallFixture {
    let jordanID: UUID
    let buildersCircleID: UUID
}

@MainActor
private func makePeopleRecallFixture(store: RelationshipMemoryStore) throws -> PeopleRecallFixture {
    let morganDraft = try store.createDraft(
        captureEntryPoint: .quickAdd,
        processingState: .readyForReview,
        fullName: "Morgan Diaz",
        organizationName: "River Labs",
        notes: "Community systems builder.",
        encounterDrafts: [
            EncounterDraft(
                occurredAt: Date(timeIntervalSince1970: 1_700_000_000),
                locationName: "Mission Cafe",
                eventName: "Coffee Follow-up",
                notes: "Partnership conversation"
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
        notes: "Healthtech tooling.",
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

    _ = try store.finalizeDraft(id: morganDraft.id)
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
    try store.addContact(jordan, to: builders)
    try store.linkMostRecentEncounter(for: jordan, to: founderDinner)
    try store.recordEncounter(
        for: jordan.id,
        occurredAt: Date(timeIntervalSince1970: 1_700_500_000),
        locationName: "Pier 48",
        eventName: "Founder Dinner",
        notes: "Community dinner recap",
        eventID: founderDinner.id
    )

    return PeopleRecallFixture(jordanID: jordan.id, buildersCircleID: builders.id)
}
