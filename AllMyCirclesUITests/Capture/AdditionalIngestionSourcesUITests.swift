import XCTest

final class AdditionalIngestionSourcesUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testCaptureHomeShowsAdditionalImportEntrypointsAndEmailSignatureReviewFlowBlocksSaveWithoutEncounter() {
        let app = UITestSupport.makeApp()
        app.launch()

        XCTAssertTrue(app.buttons["emailSignatureEntryLink"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["linkedInURLImportEntryLink"].exists)
        XCTAssertTrue(app.buttons["phoneContactsEntryLink"].exists)

        app.buttons["emailSignatureEntryLink"].tap()
        XCTAssertTrue(app.navigationBars["Email Signature"].waitForExistence(timeout: 5))

        let signatureInput = app.textViews["emailSignatureInputField"]
        XCTAssertTrue(signatureInput.waitForExistence(timeout: 5))
        signatureInput.tap()
        signatureInput.typeText("Jordan Lee\nFounder, Northstar Labs\njordan@northstarlabs.com")
        app.buttons["emailSignatureCreateDraftButton"].tap()

        XCTAssertTrue(app.navigationBars["Review Draft"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["draftSourceProvenanceTitle"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["draftSourceProvenanceValue"].label.contains("Email Signature"))
        XCTAssertTrue(app.staticTexts["draftSourceGuidanceText"].exists)
        XCTAssertTrue(app.staticTexts["draftMatchSectionTitle"].exists)
        XCTAssertTrue(app.staticTexts["draftMatchGuidanceText"].exists)
        XCTAssertTrue(app.buttons["draftFinalizeButton"].exists)
        XCTAssertFalse(app.buttons["draftFinalizeButton"].isEnabled)
        XCTAssertTrue(app.staticTexts["Add at least one encounter context detail before saving."].exists)
    }

    @MainActor
    func testLinkedInImportShowsDeterministicValidationForInvalidURL() {
        let app = UITestSupport.makeApp()
        app.launch()

        app.buttons["linkedInURLImportEntryLink"].tap()
        XCTAssertTrue(app.navigationBars["LinkedIn URL"].waitForExistence(timeout: 5))

        let urlField = app.textFields["linkedInURLImportField"]
        XCTAssertTrue(urlField.waitForExistence(timeout: 5))
        urlField.tap()
        urlField.typeText("https://www.linkedin.com/company/acme")
        app.buttons["linkedInURLCreateDraftButton"].tap()

        XCTAssertTrue(app.staticTexts["linkedInImportErrorMessage"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["linkedInImportErrorMessage"].label, "Use a LinkedIn profile URL under /in/.")
        XCTAssertTrue(app.staticTexts["linkedInImportErrorCode"].exists)
        XCTAssertEqual(app.staticTexts["linkedInImportErrorCode"].label, "unsupported_linkedin_url")
    }

    @MainActor
    func testPhoneContactImportReviewShowsSourceLabelAndEncounterBlocker() {
        let app = UITestSupport.makeApp()
        app.launch()

        app.buttons["phoneContactsEntryLink"].tap()
        XCTAssertTrue(app.navigationBars["Phone Contacts"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["phoneContactFixtureRow_Priya-Shah"].waitForExistence(timeout: 5))
        app.buttons["phoneContactFixtureRow_Priya-Shah"].tap()

        XCTAssertTrue(app.navigationBars["Review Draft"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["draftSourceProvenanceValue"].label.contains("Phone Contact"))
        XCTAssertTrue(app.staticTexts["draftSourceReferenceValue"].label.contains("contacts://"))
        XCTAssertFalse(app.buttons["draftFinalizeButton"].isEnabled)
        XCTAssertTrue(app.staticTexts["Add at least one encounter context detail before saving."].exists)
    }

    @MainActor
    func testAmbiguousMatchReviewRequiresExplicitDecisionBeforeSave() {
        let app = UITestSupport.makeApp(resetPersistentStores: true, seedScenario: .ambiguousMatchReview)
        app.launch()

        app.tabBars.buttons["People"].tap()
        XCTAssertTrue(app.navigationBars["People"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["recoveredDraftRow"].waitForExistence(timeout: 5))
        app.buttons["recoveredDraftRow"].tap()

        XCTAssertTrue(app.buttons["draftMatchKeepSeparateAction"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["draftMatchGuidanceText"].label.contains("choose merge or keep separate"))
        XCTAssertTrue(app.staticTexts["draftMatchReviewStateValue"].label.contains("needsDecision"))
        XCTAssertTrue(app.staticTexts["draftMatchAmbiguousMessage"].exists)
        XCTAssertFalse(app.buttons["draftFinalizeButton"].isEnabled)

        app.buttons["draftMatchKeepSeparateAction"].tap()
        XCTAssertFalse(app.staticTexts["draftMatchAmbiguousMessage"].exists)

        let finalizeButton = app.buttons["draftFinalizeButton"]
        XCTAssertTrue(finalizeButton.isEnabled)
        XCTAssertEqual(finalizeButton.label, "Save as New Person")
    }
}
