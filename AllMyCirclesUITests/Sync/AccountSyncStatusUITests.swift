import XCTest

@MainActor
final class AccountSyncStatusUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testSyncScreenShowsAttentionNeededSeededState() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .syncNeedsAttention)
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["Sync"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Sync"].tap()
        XCTAssertTrue(app.navigationBars["Sync"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["syncStatusHeroCard"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["syncAttentionCard"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["syncStatusBadge"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["syncStatusBadge"].label, "Needs attention")
        XCTAssertEqual(app.staticTexts["syncFailurePhaseLabel"].label, "Asset upload")
        XCTAssertEqual(app.staticTexts["syncFailureCodeLabel"].label, "sync.asset.timeout")
        XCTAssertTrue(app.buttons["syncRetryButton"].exists)
    }
}
