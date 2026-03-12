import XCTest
@testable import AllMyCircles

@MainActor
final class PeopleOrganizationViewModelTests: XCTestCase {
    func testRefreshLoadsRecentPeopleCircleSummariesMembersAndDetailReadyEncounterHistory() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        let morganDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Morgan Diaz",
            organizationName: "River Labs",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_000_000),
                    locationName: "Pier 48",
                    eventName: "Founder Dinner",
                    notes: "First meeting"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd)]
        )
        let averyDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Avery Stone",
            organizationName: "Northstar Studio",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_200_000),
                    locationName: "Design Hall",
                    eventName: "Product Jam",
                    notes: "Second meeting"
                )
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd)]
        )

        let morgan = try store.finalizeDraft(id: morganDraft.id)
        _ = try store.finalizeDraft(id: averyDraft.id)

        let buildersCircle = Circle(
            name: "Builders",
            emoji: "⚒️",
            notes: "Recent founder contacts",
            smartRuleSeedMetadata: ["source": "manual", "interest": "startups"]
        )
        let founderDinner = Event(
            name: "Founder Dinner",
            venueName: "Pier 48",
            notes: "Quarterly dinner"
        )

        try store.save(circle: buildersCircle)
        try store.save(event: founderDinner)
        try store.addContact(morgan, to: buildersCircle)
        try store.linkMostRecentEncounter(for: morgan, to: founderDinner)
        try store.recordEncounter(
            for: morgan.id,
            occurredAt: Date(timeIntervalSince1970: 1_700_300_000),
            locationName: "Mission Cafe",
            eventName: "Coffee Follow-up",
            notes: "Talked about partnership",
            eventID: founderDinner.id
        )

        let viewModel = PeopleOrganizationViewModel(store: store)
        try viewModel.refresh()

        XCTAssertEqual(viewModel.recentPeople.map(\.fullName), ["Morgan Diaz", "Avery Stone"])
        XCTAssertEqual(viewModel.circleSummaries.map(\.name), ["Builders"])
        XCTAssertEqual(viewModel.circleSummaries.first?.memberCount, 1)
        XCTAssertEqual(viewModel.circleSummaries.first?.smartRuleSeedSummary, "manual • startups")

        let members = try viewModel.members(forCircleID: buildersCircle.id)
        XCTAssertEqual(members.map(\.fullName), ["Morgan Diaz"])

        let detail = try XCTUnwrap(viewModel.personDetail(for: morgan.id))
        XCTAssertEqual(detail.contact.fullName, "Morgan Diaz")
        XCTAssertEqual(detail.circleNames, ["Builders"])
        XCTAssertEqual(detail.encounterTimeline.count, 2)
        XCTAssertEqual(detail.encounterTimeline.first?.eventName, "Coffee Follow-up")
        XCTAssertEqual(detail.encounterTimeline.last?.linkedEventName, "Founder Dinner")
        XCTAssertEqual(detail.encounterTimeline.first?.sourceLabels, ["Quick Add"])
        XCTAssertEqual(detail.sourceCaptureSummaries.map(\.label), ["Quick Add"])
        XCTAssertNil(detail.mergeOutcomeSummary)
    }

    func testMergedDetailProjectsAllSavedSourceCapturesAndMergeOutcomeSummary() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        let existingDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            emailAddress: "jordan@northstarlabs.com",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_700_900_000),
                    locationName: "Mission Cafe",
                    eventName: "Coffee",
                    notes: "Original meeting"
                )
            ],
            sourceCaptures: [
                SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "seed-jordan")
            ]
        )
        let existingContact = try store.finalizeDraft(id: existingDraft.id)

        let importedDraft = try store.createDraft(
            captureEntryPoint: .emailSignature,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            emailAddress: "jordan@northstarlabs.com",
            encounterDrafts: [
                EncounterDraft(
                    occurredAt: Date(timeIntervalSince1970: 1_701_100_000),
                    locationName: "Pier 48",
                    eventName: "Founder Dinner",
                    notes: "New encounter from import"
                )
            ],
            sourceCaptures: [
                SourceCaptureDraft(
                    captureKind: .emailSignatureText,
                    assetReference: "email-signature://inline",
                    originalFilename: "email-signature.txt",
                    mimeType: "text/plain",
                    extractedText: "Jordan Lee\nFounder, Northstar Labs\njordan@northstarlabs.com",
                    confidenceScore: 0.78,
                    importErrorCode: nil
                )
            ]
        )

        _ = try store.finalizeDraft(id: importedDraft.id)

        let viewModel = PeopleOrganizationViewModel(store: store)
        try viewModel.refresh()

        let detail = try XCTUnwrap(viewModel.personDetail(for: existingContact.id))
        XCTAssertEqual(detail.encounterTimeline.count, 2)
        XCTAssertEqual(detail.encounterTimeline.first?.sourceLabels, ["Email Signature", "Quick Add"])
        XCTAssertEqual(detail.encounterTimeline.last?.sourceLabels, ["Email Signature", "Quick Add"])
        XCTAssertEqual(detail.sourceCaptureSummaries.map(\.label), ["Email Signature", "Quick Add"])
        XCTAssertEqual(detail.sourceCaptureSummaries.map(\.diagnosticsSummary), [nil, nil])
        XCTAssertEqual(detail.sourceCaptureSummaries.map(\.originalFilename), ["email-signature.txt", "seed-jordan"])
        XCTAssertEqual(detail.sourceCaptureSummaries.first?.confidenceSummary, "Confidence 78%")
        XCTAssertEqual(detail.mergeOutcomeSummary?.outcomeLabel, "Merged into existing person")
    }
}
