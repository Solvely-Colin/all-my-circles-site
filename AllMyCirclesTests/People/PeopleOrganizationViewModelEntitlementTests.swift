import Foundation
import XCTest
@testable import AllMyCircles

@MainActor
final class PeopleOrganizationViewModelEntitlementTests: XCTestCase {
    func testPeopleWorkspaceStaysReadableAtFreeLimitAndProjectsUsageAndBlockedCreateState() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let contacts = try seedTwentyFinalizedContacts(into: store)
        let jordan = try XCTUnwrap(contacts.first(where: { $0.fullName == "Jordan Builder" }))

        let builders = Circle(
            name: "Builders",
            emoji: "⚒️",
            notes: "People data should stay visible while create is blocked.",
            smartRuleSeedMetadata: ["interest": "climate"]
        )
        try store.save(circle: builders)
        try store.addContact(jordan, to: builders)

        let viewModel = PeopleOrganizationViewModel(store: store)
        try viewModel.refresh()
        try viewModel.updateRecallQuery("climate")

        XCTAssertEqual(viewModel.recentPeople.count, 20)
        XCTAssertEqual(viewModel.circleSummaries.map(\.name), ["Builders"])
        XCTAssertEqual(viewModel.recallResults.map(\.fullName), ["Jordan Builder"])
        XCTAssertEqual(viewModel.contactUsageSummary?.used, 20)
        XCTAssertEqual(viewModel.contactUsageSummary?.limit, 20)
        XCTAssertEqual(viewModel.blockedCreateReasonCode, EntitlementFailureCode.contactLimitExceeded.rawValue)
        XCTAssertEqual(viewModel.entitlementSummary?.blockedCreateReasonCode, EntitlementFailureCode.contactLimitExceeded.rawValue)
        XCTAssertTrue(viewModel.entitlementSummary?.isContactCreationBlocked == true)

        let detail = try XCTUnwrap(viewModel.personDetail(for: jordan.id))
        XCTAssertEqual(detail.contact.fullName, "Jordan Builder")
        XCTAssertEqual(detail.circleNames, ["Builders"])
    }

    func testPeopleWorkspaceProjectsPaidEntitlementWithoutBlockingCreate() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        _ = try seedTwentyFinalizedContacts(into: store)
        store.setEntitlementSnapshot(makeEntitlementSnapshot(tier: .paid, used: 20))

        let viewModel = PeopleOrganizationViewModel(store: store)
        try viewModel.refresh()

        XCTAssertEqual(viewModel.recentPeople.count, 20)
        XCTAssertEqual(viewModel.contactUsageSummary?.used, 20)
        XCTAssertEqual(viewModel.entitlementSummary?.tier, .paid)
        XCTAssertNil(viewModel.blockedCreateReasonCode)
        XCTAssertFalse(viewModel.entitlementSummary?.isContactCreationBlocked ?? true)
    }

    func testPeopleWorkspaceProjectsStaleEntitlementAttentionWithoutHidingData() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let contacts = try seedTwentyFinalizedContacts(into: store)
        store.setEntitlementSnapshot(makeEntitlementSnapshot(tier: .free, used: 20, isStale: true))

        let viewModel = PeopleOrganizationViewModel(store: store)
        try viewModel.refresh()

        XCTAssertEqual(viewModel.recentPeople.count, 20)
        XCTAssertEqual(viewModel.contactUsageSummary?.used, 20)
        XCTAssertEqual(viewModel.blockedCreateReasonCode, EntitlementFailureCode.contactLimitExceeded.rawValue)
        XCTAssertEqual(viewModel.entitlementSummary?.attentionCode, EntitlementAttentionCode.snapshotStale.rawValue)
        XCTAssertEqual(viewModel.entitlementSummary?.attentionSummary, "The backend-authenticated entitlement snapshot is stale.")
        XCTAssertNotNil(viewModel.personDetail(for: contacts[0].id))
    }

    func testPeopleOrganizationViewModelSourceDeclaresEntitlementUsageAndBlockedCreateProjection() throws {
        let source = try repoFile("AllMyCircles/Features/People/ViewModels/PeopleOrganizationViewModel.swift")

        for token in [
            "entitlementSummary",
            "contactUsageSummary",
            "blockedCreateReasonCode"
        ] {
            XCTAssertTrue(
                source.contains(token),
                "Expected PeopleOrganizationViewModel to expose '\(token)' so the workspace can render usage counts and blocked-create diagnostics without hiding people data."
            )
        }
    }
}

private func repoFile(_ relativePath: String, file: StaticString = #filePath) throws -> String {
    let fileURL = URL(fileURLWithPath: String(describing: file))
    let repoRoot = fileURL
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
    let targetURL = repoRoot.appendingPathComponent(relativePath)
    return try String(contentsOf: targetURL, encoding: .utf8)
}
