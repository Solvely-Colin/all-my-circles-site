import XCTest
@testable import AllMyCircles

@MainActor
final class PeopleOrganizationViewModelTests: XCTestCase {
    func testRefreshLoadsRecentPeopleCircleSummariesMembersAndDetailReadyEncounterHistory() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        let morganDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Morgan Diaz",
            organizationName: "River Labs",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_000_000),
                    locationName: "Pier 48",
                    eventName: "Founder Dinner",
                    notes: "First meeting"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd)]
        )
        let averyDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Avery Stone",
            organizationName: "Northstar Studio",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_200_000),
                    locationName: "Design Hall",
                    eventName: "Product Jam",
                    notes: "Second meeting"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd)]
        )

        let morgan = try store.finalizeDraft(id: morganDraft.id)
        _ = try store.finalizeDraft(id: averyDraft.id)

        let buildersCircle = Circle(
            name: "Builders",
            emoji: "⚒️",
            notes: "Recent founder contacts",
            smartRuleSeedMetadata: ["source": "manual", "interest": "startups"]
        )
        let founderDinner = Event(
            name: "Founder Dinner",
            venueName: "Pier 48",
            notes: "Quarterly dinner"
        )

        try store.save(circle: buildersCircle)
        try store.save(event: founderDinner)
        try store.addContact(morgan, to: buildersCircle)
        try store.linkMostRecentEncounter(for: morgan, to: founderDinner)
        try store.recordEncounter(
            for: morgan.id,
            occurredAt: Date(timeIntervalSince1970: 1_700_300_000),
            locationName: "Mission Cafe",
            eventName: "Coffee Follow-up",
            notes: "Talked about partnership",
            eventID: founderDinner.id
        )

        let viewModel = PeopleOrganizationViewModel(store: store)
        try viewModel.refresh()

        XCTAssertEqual(viewModel.recentPeople.map(\.fullName), ["Morgan Diaz", "Avery Stone"])
        XCTAssertEqual(viewModel.circleSummaries.map(\.name), ["Builders"])
        XCTAssertEqual(viewModel.circleSummaries.first?.memberCount, 1)
        XCTAssertEqual(viewModel.circleSummaries.first?.smartRuleSeedSummary, "manual • startups")

        let members = try viewModel.members(forCircleID: buildersCircle.id)
        XCTAssertEqual(members.map(\.fullName), ["Morgan Diaz"])

        let detail = try XCTUnwrap(viewModel.personDetail(for: morgan.id))
        XCTAssertEqual(detail.contact.fullName, "Morgan Diaz")
        XCTAssertEqual(detail.circleNames, ["Builders"])
        XCTAssertEqual(detail.encounterTimeline.count, 2)
        XCTAssertEqual(detail.encounterTimeline.first?.eventName, "Coffee Follow-up")
        XCTAssertEqual(detail.encounterTimeline.last?.linkedEventName, "Founder Dinner")
    }
}
