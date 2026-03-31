import XCTest

@MainActor
final class ContextualRecallUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testPeopleTabShowsRecentPeopleBeforeRecallQueryAndAllowsResultNavigation() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .contextualRecall)
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["People"].waitForExistence(timeout: 5))
        app.tabBars.buttons["People"].tap()

        XCTAssertTrue(app.navigationBars["People"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["peopleRecallHeroCard"].waitForExistence(timeout: 5))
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
        XCTAssertTrue(app.otherElements["personDetailIdentityHeroCard"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["personDetailEncounterHistorySection"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["personDetailName"].label, "Jordan Lee")
        XCTAssertTrue(app.otherElements["personDetailEncounterRow_0"].exists)
    }

    @MainActor
    func testPeopleTabShowsNoMatchDiagnosticsForImpossibleRecallQuery() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .contextualRecall)
        app.launch()

        app.tabBars.buttons["People"].tap()
        XCTAssertTrue(app.otherElements["peopleRecallHeroCard"].waitForExistence(timeout: 5))

        let queryField = app.textFields["peopleRecallQueryField"]
        XCTAssertTrue(queryField.waitForExistence(timeout: 5))
        queryField.tap()
        queryField.typeText("impossible")

        XCTAssertTrue(app.staticTexts["peopleRecallEmptyTitle"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["peopleRecallEmptyTitle"].label, "No recall matches")
        XCTAssertEqual(app.staticTexts["peopleRecallEmptyMessage"].label, "Try a different name, company, event, location, note, or interest.")
        XCTAssertFalse(app.staticTexts["peopleRecallEmptyFilters"].exists)
    }
}
