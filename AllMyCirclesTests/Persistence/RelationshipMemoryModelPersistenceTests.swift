import XCTest
@testable import AllMyCircles

@MainActor
final class RelationshipMemoryModelPersistenceTests: XCTestCase {
    func testFinalizedContactsPersistCircleMembershipEventLinksRecentOrderingAndSmartRuleSeedMetadata() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        let firstDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Morgan Diaz",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_000_000),
                    locationName: "Pier 48",
                    eventName: "Founder Dinner",
                    notes: "Talked about neighborhood growth"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd)]
        )
        let secondDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Avery Stone",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_100_000),
                    locationName: "Design Hall",
                    eventName: "Product Jam",
                    notes: "Asked for warm intro"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd)]
        )

        let firstContact = try store.finalizeDraft(id: firstDraft.id)
        _ = try store.finalizeDraft(id: secondDraft.id)

        // S02 persistence contract: circles/events are durable local entities, memberships are additive,
        // encounters can link to event records, recents are queryable, and smart-rule seed metadata persists.
        let productCircle = Circle(
            name: "Product Friends",
            emoji: "🧠",
            notes: "People from founder dinners and design events.",
            smartRuleSeedMetadata: ["interests": ["product", "community"], "event": "Founder Dinner"]
        )
        let founderDinner = Event(
            name: "Founder Dinner",
            venueName: "Pier 48",
            notes: "Quarterly dinner for local founders"
        )

        try store.save(circle: productCircle)
        try store.save(event: founderDinner)
        try store.addContact(firstContact, to: productCircle)
        try store.linkMostRecentEncounter(for: firstContact, to: founderDinner)

        let persistedCircles = try store.fetchCircles()
        XCTAssertEqual(persistedCircles.count, 1)
        XCTAssertEqual(persistedCircles.first?.name, "Product Friends")
        XCTAssertEqual(persistedCircles.first?.smartRuleSeedMetadata["event"] as? String, "Founder Dinner")

        let refreshedContact = try XCTUnwrap(try store.fetchContact(id: firstContact.id))
        let refreshedCircleMembers = try store.fetchMembers(in: productCircle.id)
        XCTAssertEqual(refreshedCircleMembers.map(\.fullName), ["Morgan Diaz"])
        XCTAssertEqual(refreshedContact.encounters.last?.eventRecord?.name, "Founder Dinner")

        let recentContacts = try store.fetchRecentContacts(limit: 5)
        XCTAssertEqual(recentContacts.map(\.fullName), ["Avery Stone", "Morgan Diaz"])

        let circleMembers = try store.fetchMembers(in: productCircle.id)
        XCTAssertEqual(circleMembers.map(\.fullName), ["Morgan Diaz"])
    }
}
