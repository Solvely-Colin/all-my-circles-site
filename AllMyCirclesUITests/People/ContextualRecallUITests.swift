import XCTest

final class ContextualRecallUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testPeopleTabShowsRecentPeopleBeforeRecallQueryAndAllowsResultNavigation() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .contextualRecall)
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["People"].waitForExistence(timeout: 5))
        app.tabBars.buttons["People"].tap()

        XCTAssertTrue(app.navigationBars["People"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["recentPeopleSectionHeader"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["recentPersonRow_Jordan Lee"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.textFields["peopleRecallQueryField"].waitForExistence(timeout: 5))

        let queryField = app.textFields["peopleRecallQueryField"]
        queryField.tap()
        queryField.typeText("founder")

        XCTAssertTrue(app.staticTexts["peopleRecallResultsHeader"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["peopleRecallResultRow_Jordan Lee"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["peopleRecallResultReason_Jordan Lee"].exists)

        app.buttons["peopleRecallResultRow_Jordan Lee"].tap()
        XCTAssertTrue(app.staticTexts["personDetailEncounterHistorySection"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label == %@", "Founder Dinner")).firstMatch.exists)
    }

    func testPeopleTabSupportsContextFiltersAndNoMatchDiagnosticsInSeededRecallScenario() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .contextualRecall)
        app.launch()

        app.tabBars.buttons["People"].tap()

        let queryField = app.textFields["peopleRecallQueryField"]
        XCTAssertTrue(queryField.waitForExistence(timeout: 5))
        queryField.tap()
        queryField.typeText("climate")

        let buildersFilter = app.buttons["peopleRecallFilter_builders"]
        XCTAssertTrue(buildersFilter.waitForExistence(timeout: 5))
        buildersFilter.tap()

        XCTAssertTrue(app.buttons["peopleRecallResultRow_Jordan Lee"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["peopleRecallResultRow_Morgan Diaz"].exists)

        queryField.tap()
        queryField.doubleTap()
        if app.menuItems["Select All"].waitForExistence(timeout: 1) {
            app.menuItems["Select All"].tap()
        }
        queryField.typeText("impossible")

        XCTAssertTrue(app.staticTexts["peopleRecallEmptyTitle"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["peopleRecallEmptyTitle"].label, "No recall matches")
        XCTAssertEqual(app.staticTexts["peopleRecallEmptyMessage"].label, "Try a different name, company, event, location, note, or interest.")
        XCTAssertEqual(app.staticTexts["peopleRecallEmptyFilters"].label, "Builders")
    }
}
