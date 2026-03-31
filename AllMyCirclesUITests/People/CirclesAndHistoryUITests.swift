import XCTest

@MainActor
final class CirclesAndHistoryUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testCirclesTabRecentPeopleCircleDetailAndPersonHistoryUseStableAnchors() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .circlesAndHistory)
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["Circles"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Circles"].tap()

        XCTAssertTrue(app.navigationBars["Circles"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["circlesSummaryCountLabel"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["circlesSummaryCountLabel"].label, "1 circle")

        let circleRow = app.buttons["circleRow_product-friends"]
        XCTAssertTrue(circleRow.waitForExistence(timeout: 5))
        circleRow.tap()

        XCTAssertTrue(app.staticTexts["circleDetailMemberCountLabel"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["circleDetailMemberCountLabel"].label, "2 members")
        XCTAssertTrue(app.buttons["circleMemberRow_Morgan Diaz"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["circleMemberRow_Taylor Kim"].waitForExistence(timeout: 5))

        app.tabBars.buttons["People"].tap()
        XCTAssertTrue(app.navigationBars["People"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["recentPeopleSectionHeader"].exists)
        XCTAssertTrue(app.buttons["recentPersonRow_Morgan Diaz"].waitForExistence(timeout: 5))

        app.buttons["recentPersonRow_Morgan Diaz"].tap()
        XCTAssertTrue(app.staticTexts["personDetailEncounterHistorySection"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["personDetailEncounterRow_0"].exists)
        XCTAssertTrue(app.staticTexts["personDetailEncounterRow_1"].exists)
        XCTAssertTrue(app.staticTexts["personDetailCircleMembershipsValue"].exists)
        XCTAssertEqual(app.staticTexts["personDetailCircleMembershipsValue"].label, "Product Friends")
        XCTAssertTrue(app.staticTexts["personDetailEncounterRow_1"].exists)
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label == %@", "Founder Dinner")).firstMatch.exists)
    }
}
