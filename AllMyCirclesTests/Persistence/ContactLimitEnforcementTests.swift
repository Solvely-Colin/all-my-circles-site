import XCTest
@testable import AllMyCircles

@MainActor
final class ContactLimitEnforcementTests: XCTestCase {
    func testFreeTierFinalizeBlocksTwentyFirstContactWithStableEntitlementFailureCode() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        _ = try seedTwentyFinalizedContacts(into: store)

        let overLimitDraft = try makeDraft(
            in: store,
            index: 21,
            fullName: "Over Limit Person",
            organizationName: "Overlimit Labs",
            notes: "Should be blocked at the authoritative finalize boundary."
        )

        XCTAssertEqual(try store.fetchContacts().count, 20)

        XCTAssertThrowsError(try store.finalizeDraft(id: overLimitDraft.id), "Free users should be blocked from finalizing contact 21.") { error in
            guard case let RelationshipMemoryStore.StoreError.entitlementBlocked(failure) = error else {
                return XCTFail("Expected entitlementBlocked, got \(error)")
            }
            XCTAssertEqual(failure.code, .contactLimitExceeded)
            XCTAssertEqual(failure.snapshot.contactUsage.used, 20)
            XCTAssertEqual(failure.snapshot.contactUsage.limit, 20)
        }

        let recoveredDraft = try store.fetchDraft(id: overLimitDraft.id)
        XCTAssertEqual(recoveredDraft.processingState, .blocked)
        XCTAssertEqual(
            recoveredDraft.lastProcessingErrorCode,
            "entitlement.contact_limit.exceeded",
            "Blocked finalize attempts must persist the stable over-limit code for diagnostics and UI projection."
        )
        XCTAssertEqual(try store.fetchContacts().count, 20)
    }

    func testPaidEntitlementAllowsTwentyFirstFinalizedContact() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        _ = try seedTwentyFinalizedContacts(into: store)
        store.setEntitlementSnapshot(makeEntitlementSnapshot(tier: .paid, used: 20))

        let draft = try makeDraft(
            in: store,
            index: 21,
            fullName: "Paid Plan Person",
            organizationName: "Expansion Labs",
            notes: "Paid entitlements must lift the free-tier cap."
        )

        let contact = try store.finalizeDraft(id: draft.id)
        let projectedSnapshot = try store.fetchEntitlementSnapshot()

        XCTAssertEqual(contact.fullName, "Paid Plan Person")
        XCTAssertEqual(try store.fetchContacts().count, 21)
        XCTAssertEqual(projectedSnapshot.contactUsage.used, 21)
        XCTAssertFalse(projectedSnapshot.isContactCreationBlocked)
        XCTAssertNil(projectedSnapshot.blockedCreateReasonCode)
    }

    func testStaleFreeEntitlementStillBlocksTwentyFirstContactAndPreservesAttentionMetadata() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        _ = try seedTwentyFinalizedContacts(into: store)
        store.setEntitlementSnapshot(makeEntitlementSnapshot(tier: .free, used: 20, isStale: true))

        let draft = try makeDraft(
            in: store,
            index: 21,
            fullName: "Stale Snapshot Person",
            organizationName: "Diagnostic Labs",
            notes: "Stale attention metadata should survive the blocking path."
        )

        XCTAssertThrowsError(try store.finalizeDraft(id: draft.id)) { error in
            guard case let RelationshipMemoryStore.StoreError.entitlementBlocked(failure) = error else {
                return XCTFail("Expected entitlementBlocked, got \(error)")
            }
            XCTAssertEqual(failure.code, .contactLimitExceeded)
            XCTAssertEqual(failure.snapshot.attention.code, .snapshotStale)
            XCTAssertEqual(failure.snapshot.attention.state, .needsAttention)
        }

        let projectedSnapshot = try store.fetchEntitlementSnapshot()
        XCTAssertEqual(projectedSnapshot.contactUsage.used, 20)
        XCTAssertEqual(projectedSnapshot.attention.code, .snapshotStale)
        XCTAssertEqual(projectedSnapshot.attention.state, .needsAttention)
        XCTAssertEqual(try store.fetchContacts().count, 20)
    }

    func testAtFreeLimitRecentPeopleRecallCirclesAndDetailReadsRemainAvailable() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let contacts = try seedTwentyFinalizedContacts(into: store)
        let jordan = try XCTUnwrap(contacts.first(where: { $0.fullName == "Jordan Builder" }))

        let builders = Circle(
            name: "Builders",
            emoji: "⚒️",
            notes: "Existing circle memberships must remain visible while over limit.",
            smartRuleSeedMetadata: ["interest": "climate"]
        )
        try store.save(circle: builders)
        try store.addContact(jordan, to: builders)

        let recent = try store.fetchRecentContacts(limit: 20)
        XCTAssertEqual(recent.count, 20)
        XCTAssertTrue(recent.contains(where: { $0.id == jordan.id }))

        let recallResults = try store.fetchContacts(matching: .text("climate"))
        XCTAssertEqual(recallResults.map(\.contact.fullName), ["Jordan Builder"])

        let members = try store.fetchMembers(in: builders.id)
        XCTAssertEqual(members.map(\.fullName), ["Jordan Builder"])

        let detail = try XCTUnwrap(store.fetchContact(id: jordan.id))
        XCTAssertEqual(detail.fullName, "Jordan Builder")
        XCTAssertEqual(detail.organizationName, "Northstar Studio")
    }
}

@MainActor
func seedTwentyFinalizedContacts(into store: RelationshipMemoryStore) throws -> [Contact] {
    var contacts: [Contact] = []

    for index in 1...20 {
        let fullName = index == 20 ? "Jordan Builder" : "Seed Person \(index)"
        let organization = index == 20 ? "Northstar Studio" : "Org \(index)"
        let notes = index == 20 ? "Climate community builder" : "Seed note \(index)"
        let draft = try makeDraft(
            in: store,
            index: index,
            fullName: fullName,
            organizationName: organization,
            notes: notes
        )
        contacts.append(try store.finalizeDraft(id: draft.id))
    }

    return contacts
}

@MainActor
func makeDraft(
    in store: RelationshipMemoryStore,
    index: Int,
    fullName: String,
    organizationName: String = "Northstar Studio",
    notes: String
) throws -> ContactDraft {
    try store.createDraft(
        captureEntryPoint: .quickAdd,
        processingState: .readyForReview,
        fullName: fullName,
        organizationName: organizationName,
        emailAddress: "person\(index)@example.com",
        notes: notes,
        encounterDrafts: [
            EncounterDraft(
                occurredAt: Date(timeIntervalSince1970: 1_701_900_000 + Double(index)),
                locationName: "Atlas Hall \(index)",
                eventName: "Founder Session \(index)",
                notes: notes
            )
        ],
        sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "seed-\(index)")]
    )
}

func makeEntitlementSnapshot(
    tier: EntitlementTier,
    used: Int,
    limit: Int? = EntitlementSnapshot.defaultFreeContactLimit,
    isStale: Bool = false
) -> EntitlementSnapshot {
    let normalizedUsed = max(used, 0)
    return EntitlementSnapshot(
        tier: tier,
        source: .backendAuthenticated,
        contactUsage: ContactUsageSnapshot(
            used: normalizedUsed,
            limit: limit,
            remaining: limit.map { max($0 - normalizedUsed, 0) }
        ),
        featureGates: EntitlementFeatureGates(
            followUpReminders: tier == .paid,
            workspaceExport: tier == .paid,
            bulkOperations: tier == .paid
        ),
        refresh: EntitlementRefreshMetadata(
            fetchedAt: Date(timeIntervalSince1970: 1_701_950_000),
            lastSuccessfulAt: Date(timeIntervalSince1970: 1_701_949_000),
            staleAfterSeconds: EntitlementSnapshot.defaultRefreshWindowSeconds,
            isStale: isStale
        ),
        attention: EntitlementAttentionState(
            state: isStale ? .needsAttention : .ok,
            code: isStale ? .snapshotStale : nil,
            summary: isStale ? "The backend-authenticated entitlement snapshot is stale." : nil
        )
    )
}
