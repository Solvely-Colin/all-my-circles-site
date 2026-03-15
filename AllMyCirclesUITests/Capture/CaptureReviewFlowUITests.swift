import XCTest

@MainActor
final class CaptureReviewFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testQuickAddReviewBlocksFinalizeUntilRequirementsPass() {
        let app = UITestSupport.makeApp()
        app.launch()

        XCTAssertTrue(app.staticTexts["bootstrapMessage"].waitForExistence(timeout: 5))
        app.buttons["quickAddEntryLink"].tap()
        XCTAssertTrue(app.buttons["quickAddCreateDraftButton"].waitForExistence(timeout: 5))

        app.buttons["quickAddCreateDraftButton"].tap()
        XCTAssertTrue(app.navigationBars["Review Draft"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["draftReviewHeroCard"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["draftReviewTrustStack"].exists)
        XCTAssertTrue(app.otherElements["draftFinalizeCard"].exists)
        XCTAssertTrue(app.staticTexts["Review needed before save"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["draftFinalizeButton"].isEnabled)
        XCTAssertTrue(app.staticTexts["Add a name or enough identifying details before saving."].exists)
        XCTAssertTrue(app.staticTexts["Add at least one encounter context detail before saving."].exists)

        let fullNameField = app.textFields["draftFullNameField"]
        XCTAssertTrue(fullNameField.waitForExistence(timeout: 5))
        fullNameField.tap()
        fullNameField.typeText("Talia North")

        let eventField = app.textFields["draftEventField"]
        eventField.tap()
        eventField.typeText("Founder Summit")
        app.navigationBars["Review Draft"].tap()

        XCTAssertTrue(app.buttons["draftFinalizeButton"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["draftFinalizeButton"].isEnabled)
        app.buttons["draftFinalizeButton"].tap()

        app.tabBars.buttons["People"].tap()
        let savedRow = app.buttons["recentPersonRow_Talia North"]
        XCTAssertTrue(savedRow.waitForExistence(timeout: 5))
        savedRow.tap()
        XCTAssertTrue(app.otherElements["personDetailIdentityHeroCard"].waitForExistence(timeout: 5))
        let detailEvent = app.staticTexts.containing(NSPredicate(format: "identifier == %@", "personDetailEvent")).firstMatch
        XCTAssertTrue(detailEvent.waitForExistence(timeout: 5))
        XCTAssertEqual(detailEvent.label, "Founder Summit")
    }

    @MainActor
    func testFixtureScanReviewRecoversDraftStateAfterRelaunch() {
        let app = UITestSupport.makeApp(resetPersistentStores: true)
        app.launch()

        XCTAssertTrue(app.staticTexts["fixtureModeValue"].waitForExistence(timeout: 5))
        app.buttons["businessCardEntryLink"].tap()
        XCTAssertTrue(app.buttons["scanImportButton"].waitForExistence(timeout: 5))
        app.buttons["scanImportButton"].tap()
        XCTAssertTrue(app.navigationBars["Review Draft"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["draftReviewHeroCard"].waitForExistence(timeout: 5))

        app.terminate()

        let relaunchedApp = UITestSupport.makeApp(resetPersistentStores: false)
        relaunchedApp.launch()
        relaunchedApp.tabBars.buttons["People"].tap()

        let relaunchedRecoveredDraftRow = relaunchedApp.buttons["recoveredDraftRow"]
        XCTAssertTrue(relaunchedRecoveredDraftRow.waitForExistence(timeout: 5))
        relaunchedRecoveredDraftRow.tap()
        XCTAssertTrue(relaunchedApp.navigationBars["Review Draft"].waitForExistence(timeout: 5))
        XCTAssertTrue(relaunchedApp.otherElements["draftReviewHeroCard"].waitForExistence(timeout: 5))
        let processingState = relaunchedApp.staticTexts["draftReviewProcessingState"]
        XCTAssertTrue(processingState.exists)
    }
}
