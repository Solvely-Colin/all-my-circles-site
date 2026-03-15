import XCTest

<<<<<<< HEAD
@MainActor
=======
>>>>>>> gsd/M003/S01
final class EntitlementAndContactLimitUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testFreeAtLimitShowsBlockedCreateDiagnosticsWhilePeopleSurfaceStaysReachable() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .entitlementFreeAtLimit)
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["People"].waitForExistence(timeout: 5))
        app.tabBars.buttons["People"].tap()

        XCTAssertTrue(app.navigationBars["People"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["peopleRecallHeroCard"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["entitlementStatusHeroCard"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["entitlementStatusBadge"].label, "Free • 20 / 20 contacts")
        XCTAssertTrue(app.scrollToElement(app.staticTexts["peopleCreateBlockedCode"], maxSwipes: 3))
        XCTAssertEqual(app.staticTexts["peopleCreateBlockedCode"].label, "entitlement.contact_limit.exceeded")
        XCTAssertTrue(app.staticTexts["peopleCreateBlockedMessage"].exists)
        XCTAssertTrue(app.scrollToElement(app.buttons["recentPersonRow_Jordan Builder"], maxSwipes: 4))

        let recallField = app.textFields["peopleRecallQueryField"]
        XCTAssertTrue(app.scrollToElement(recallField, maxSwipes: 2))
        XCTAssertTrue(recallField.tapIfExists(timeout: 5))
        recallField.typeText("climate")
        XCTAssertTrue(app.buttons["peopleRecallResultRow_Jordan Builder"].waitForExistence(timeout: 5))

        app.buttons["peopleRecallResultRow_Jordan Builder"].tap()
        XCTAssertTrue(app.otherElements["personDetailIdentityHeroCard"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["personDetailIdentityHeroCard"].exists)
    }

    func testPaidScenarioShowsPlanStatusWithoutBlockedCreateBanner() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .entitlementPaid)
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["People"].waitForExistence(timeout: 5))
        app.tabBars.buttons["People"].tap()

        XCTAssertTrue(app.otherElements["entitlementStatusHeroCard"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["entitlementStatusBadge"].label, "Paid • Unlimited contacts")
        XCTAssertFalse(app.staticTexts["peopleCreateBlockedMessage"].exists)
    }

    func testStaleEntitlementShowsAttentionCodeAndLastRefreshContext() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .entitlementStale)
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["People"].waitForExistence(timeout: 5))
        app.tabBars.buttons["People"].tap()

        XCTAssertTrue(app.otherElements["entitlementAttentionCard"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["entitlementAttentionCodeLabel"].label, "entitlement.snapshot.stale")
        XCTAssertTrue(app.staticTexts["entitlementLastRefreshLabel"].label.contains("Last refreshed"))

        let recallField = app.textFields["peopleRecallQueryField"]
        XCTAssertTrue(app.scrollToElement(recallField, maxSwipes: 3))
        XCTAssertTrue(recallField.tapIfExists(timeout: 5))
        recallField.typeText("climate")
        XCTAssertTrue(app.buttons["peopleRecallResultRow_Jordan Builder"].waitForExistence(timeout: 5))
    }
}

<<<<<<< HEAD
@MainActor
=======
>>>>>>> gsd/M003/S01
private extension XCUIApplication {
    @discardableResult
    func scrollToElement(_ element: XCUIElement, maxSwipes: Int) -> Bool {
        for _ in 0..<maxSwipes {
            if element.exists {
                return true
            }
            swipeUp()
        }
        return element.exists
    }
}

<<<<<<< HEAD
@MainActor
=======
>>>>>>> gsd/M003/S01
private extension XCUIElement {
    func tapIfExists(timeout: TimeInterval) -> Bool {
        guard waitForExistence(timeout: timeout) else { return false }
        tap()
        return true
    }
}
