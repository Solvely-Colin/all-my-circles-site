import XCTest

final class AccountSyncStatusUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testSyncScreenShowsLocalOnlyHealthyAndAttentionNeededSeededStates() {
        let localOnlyApp = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .syncLocalOnly)
        localOnlyApp.launch()

        XCTAssertTrue(localOnlyApp.tabBars.buttons["Sync"].waitForExistence(timeout: 5))
        localOnlyApp.tabBars.buttons["Sync"].tap()
        XCTAssertTrue(localOnlyApp.navigationBars["Sync"].waitForExistence(timeout: 5))
        XCTAssertEqual(localOnlyApp.staticTexts["syncStatusBadge"].label, "Local only")
        XCTAssertEqual(localOnlyApp.staticTexts["syncAccountModeLabel"].label, "Not connected")
        XCTAssertTrue(localOnlyApp.staticTexts["syncPendingCountLabel"].exists)

        let healthyApp = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .syncHealthy)
        healthyApp.launch()
        healthyApp.tabBars.buttons["Sync"].tap()
        XCTAssertTrue(healthyApp.staticTexts["syncStatusBadge"].waitForExistence(timeout: 5))
        XCTAssertEqual(healthyApp.staticTexts["syncStatusBadge"].label, "Up to date")
        XCTAssertTrue(healthyApp.staticTexts["syncLastSyncedLabel"].label.contains("Last synced"))
        XCTAssertEqual(healthyApp.staticTexts["syncPendingCountLabel"].label, "0 pending")

        let attentionApp = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .syncNeedsAttention)
        attentionApp.launch()
        attentionApp.tabBars.buttons["Sync"].tap()
        XCTAssertTrue(attentionApp.staticTexts["syncStatusBadge"].waitForExistence(timeout: 5))
        XCTAssertEqual(attentionApp.staticTexts["syncStatusBadge"].label, "Needs attention")
        XCTAssertEqual(attentionApp.staticTexts["syncFailurePhaseLabel"].label, "Asset upload")
        XCTAssertEqual(attentionApp.staticTexts["syncFailureCodeLabel"].label, "sync.asset.timeout")
        XCTAssertTrue(attentionApp.buttons["syncRetryButton"].exists)
    }
}
