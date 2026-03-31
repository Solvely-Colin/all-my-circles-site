import XCTest
@testable import AllMyCircles

@MainActor
final class EntitlementUITestSeederTests: XCTestCase {
    func testEntitlementSeedScenarioProducesTwentyContactsAndJordanBuilder() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        try UITestSeeder.seedIfNeeded(into: store, scenario: .entitlementFreeAtLimit)

        let contacts = try store.fetchContacts()
        XCTAssertEqual(contacts.count, 20)
        XCTAssertTrue(contacts.contains(where: { $0.fullName == "Jordan Builder" }))
    }
}
