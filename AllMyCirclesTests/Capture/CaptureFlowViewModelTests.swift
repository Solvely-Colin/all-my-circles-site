import XCTest
@testable import AllMyCircles

@MainActor
final class CaptureFlowViewModelTests: XCTestCase {
    func testQuickAddCreatesDraftThroughSharedPipeline() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let viewModel = CaptureFlowViewModel(
            store: store,
            sourceAssetStore: TestSourceAssetStore(),
            textExtractionService: makeFixtureService()
        )

        try viewModel.startQuickAdd(
            input: QuickAddDraftInput(
                fullName: "Riley Chen",
                organizationName: "AllMyCircles",
                emailAddress: "riley@example.com",
                eventName: "Founders Dinner",
                locationName: "Brooklyn",
                encounterNotes: "Met after the panel."
            )
        )

        let draft = try XCTUnwrap(viewModel.currentDraft)
        XCTAssertEqual(draft.captureEntryPoint, .quickAdd)
        XCTAssertEqual(draft.processingState, .readyForReview)
        XCTAssertEqual(draft.sourceCaptures.first?.captureKind, .manualQuickAdd)
        XCTAssertEqual(viewModel.diagnostics.phases, ["draftCreated"])
        XCTAssertTrue(viewModel.diagnostics.validationFailures.isEmpty)
        XCTAssertEqual(try store.fetchContacts().count, 0)
    }

    func testBusinessCardFlowPersistsSourceBeforeExtraction() async throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let sourceAssetStore = TestSourceAssetStore()
        let viewModel = CaptureFlowViewModel(
            store: store,
            sourceAssetStore: sourceAssetStore,
            textExtractionService: makeFixtureService()
        )

        try await viewModel.startScanImport(entryPoint: .businessCard, suggestedFilename: "card-fixture")

        XCTAssertEqual(sourceAssetStore.persistedEntryPoints, [.businessCard])
        let draft = try XCTUnwrap(viewModel.currentDraft)
        XCTAssertEqual(draft.captureEntryPoint, .businessCard)
        XCTAssertEqual(draft.processingState, .readyForReview)
        XCTAssertEqual(draft.sourceCaptures.count, 1)
        XCTAssertEqual(draft.sourceCaptures.first?.originalFilename, "card-fixture.txt")
        XCTAssertEqual(draft.fullName, "Maya Patel")
        XCTAssertEqual(try store.fetchContacts().count, 0)
        XCTAssertEqual(viewModel.diagnostics.phases, ["draftCreated", "ocrStarted", "ocrCompleted"])
    }

    func testBadgeFlowExposesProcessingAndValidationDiagnostics() async throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let viewModel = CaptureFlowViewModel(
            store: store,
            sourceAssetStore: TestSourceAssetStore(),
            textExtractionService: makeFixtureService()
        )

        try await viewModel.startScanImport(entryPoint: .eventBadge, suggestedFilename: "badge-fixture")

        let draft = try XCTUnwrap(viewModel.currentDraft)
        XCTAssertEqual(draft.captureEntryPoint, .eventBadge)
        XCTAssertEqual(draft.processingState, .readyForReview)
        XCTAssertEqual(draft.lastValidationFailureCodes, [])
        XCTAssertEqual(viewModel.diagnostics.validationFailures, [])
        XCTAssertEqual(draft.sourceCaptures.first?.confidenceScore, 0.94)
        XCTAssertEqual(draft.encounterDrafts.first?.eventName, "SaaS Design Week")
        XCTAssertEqual(viewModel.diagnostics.phases, ["draftCreated", "ocrStarted", "ocrCompleted"])
    }

    func testFinalizeAtFreeLimitSurfacesExplicitEntitlementMessagingAndUpgradeContext() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        _ = try seedTwentyFinalizedContacts(into: store)
        let viewModel = CaptureFlowViewModel(
            store: store,
            sourceAssetStore: TestSourceAssetStore(),
            textExtractionService: makeFixtureService()
        )

        try viewModel.startQuickAdd(
            input: QuickAddDraftInput(
                fullName: "Blocked Person",
                organizationName: "Limit Labs",
                eventName: "Founder Dinner",
                locationName: "Pier 48",
                encounterNotes: "Should surface upgrade context instead of a generic save error."
            )
        )

        XCTAssertThrowsError(try viewModel.finalizeCurrentDraft()) { error in
            guard case let RelationshipMemoryStore.StoreError.entitlementBlocked(failure) = error else {
                return XCTFail("Expected entitlementBlocked, got \(error)")
            }
            XCTAssertEqual(failure.code, .contactLimitExceeded)
        }

        XCTAssertEqual(viewModel.blockedCreateReasonCode, EntitlementFailureCode.contactLimitExceeded.rawValue)
        XCTAssertEqual(viewModel.diagnostics.lastErrorCode, EntitlementFailureCode.contactLimitExceeded.rawValue)
        XCTAssertEqual(viewModel.entitlementSummary?.upgradeMessage, "Upgrade to add more contacts.")
        XCTAssertTrue(viewModel.diagnostics.lastErrorMessage?.contains("Free plan includes up to 20 finalized contacts.") == true)
    }

    private func makeFixtureService() -> FixtureTextExtractionService {
        FixtureTextExtractionService(
            fixtureDirectory: URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .appending(path: "AllMyCircles/Resources/Fixtures")
        )
    }
}

