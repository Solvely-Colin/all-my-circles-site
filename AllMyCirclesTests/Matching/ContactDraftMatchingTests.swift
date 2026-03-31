import XCTest
@testable import AllMyCircles

@MainActor
final class ContactDraftMatchingTests: XCTestCase {
    func testDraftMatchCandidatesRankIdentityAndContactSignalsBeforeBroaderContextSignals() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        let highSignalDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            emailAddress: "jordan@northstarlabs.com",
            linkedInURL: "https://www.linkedin.com/in/jordanlee",
            encounterDrafts: [
                EncounterDraft(locationName: "Pier 48", eventName: "Founder Dinner")
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "seed-jordan")]
        )
        _ = try store.finalizeDraft(id: highSignalDraft.id)

        let companyOnlyDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Jamie Carter",
            organizationName: "Northstar Labs",
            encounterDrafts: [
                EncounterDraft(locationName: "Mission Cafe", eventName: "Design Night")
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "seed-jamie")]
        )
        _ = try store.finalizeDraft(id: companyOnlyDraft.id)

        let incomingDraft = try store.createDraft(
            captureEntryPoint: .emailSignature,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            organizationName: "Northstar Labs",
            emailAddress: "jordan@northstarlabs.com",
            linkedInURL: "https://www.linkedin.com/in/jordanlee",
            encounterDrafts: [
                EncounterDraft(locationName: "Pier 48", eventName: "Founder Dinner")
            ],
            sourceCaptures: [
                SourceCaptureDraft(captureKind: .emailSignatureText, originalFilename: "email-signature.txt")
            ]
        )

        let result = try store.matchCandidates(forDraftID: incomingDraft.id)

        XCTAssertEqual(result.candidates.map(\.contact.id), [highSignalDraft.id, companyOnlyDraft.id])
        XCTAssertEqual(result.candidates.first?.confidenceBand, .high)
        XCTAssertEqual(result.candidates.first?.autoMergeEligible, true)
        XCTAssertTrue(result.candidates.first?.reasons.contains(where: { $0.kind == .emailExact }) == true)
        XCTAssertTrue(result.candidates.last?.reasons.allSatisfy { $0.kind == .organizationName } == true)
    }

    func testAmbiguousCandidatesRequireConfirmationAndPersistAttentionState() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        for (index, location) in ["Pier 48", "Mission Cafe"].enumerated() {
            let draft = try store.createDraft(
                captureEntryPoint: .quickAdd,
                processingState: .readyForReview,
                fullName: "Alex Rivera",
                organizationName: "Northstar Labs",
                encounterDrafts: [
                    EncounterDraft(locationName: location, eventName: "Founder Dinner")
                ],
                sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "alex-\(index)")]
            )
            _ = try store.finalizeDraft(id: draft.id)
        }

        let incomingDraft = try store.createDraft(
            captureEntryPoint: .linkedInURL,
            processingState: .readyForReview,
            fullName: "Alex Rivera",
            organizationName: "Northstar Labs",
            linkedInURL: "https://www.linkedin.com/in/alexrivera",
            encounterDrafts: [EncounterDraft(locationName: "Downtown Hotel", eventName: "Founder Dinner")],
            sourceCaptures: [SourceCaptureDraft(captureKind: .linkedInProfileURL, originalFilename: "linkedin-url")]
        )

        let result = try store.matchCandidates(forDraftID: incomingDraft.id)
        let persistedDraft = try store.fetchDraft(id: incomingDraft.id)

        XCTAssertEqual(result.reviewState, .needsDecision)
        XCTAssertEqual(result.attentionState, .ambiguousCandidates)
        XCTAssertEqual(result.candidates.count, 2)
        XCTAssertTrue(result.candidates.allSatisfy { $0.autoMergeEligible == false })
        XCTAssertEqual(persistedDraft.matchAttentionState, .ambiguousCandidates)
        XCTAssertEqual(persistedDraft.matchDecision, .undecided)
    }

    func testHighConfidenceCandidateCanBeAutoMergedButPreserveAsNewRemainsExplicit() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        let existingDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Priya Shah",
            emailAddress: "priya@atlas.bio",
            encounterDrafts: [EncounterDraft(locationName: "Pier 48", eventName: "Health Jam")],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "priya")]
        )
        let existingContact = try store.finalizeDraft(id: existingDraft.id)

        let incomingDraft = try store.createDraft(
            captureEntryPoint: .phoneContact,
            processingState: .readyForReview,
            fullName: "Priya Shah",
            emailAddress: "priya@atlas.bio",
            phoneNumber: "+1 415 555 0100",
            encounterDrafts: [EncounterDraft(locationName: "Pier 48", eventName: "Health Jam")],
            sourceCaptures: [SourceCaptureDraft(captureKind: .phoneContactCard, originalFilename: "contact-42")]
        )

        let result = try store.matchCandidates(forDraftID: incomingDraft.id)

        XCTAssertEqual(result.reviewState, .autoMergeEligible)
        XCTAssertEqual(result.suggestedDecision, .mergeIntoExisting(contactID: existingContact.id))
        XCTAssertTrue(result.availableDecisions.contains(.keepSeparate))
        XCTAssertEqual(result.attentionState, .autoMergeReady)
    }

    func testLowConfidenceContextOnlyCandidateDoesNotRequireExplicitDecisionToFinalize() throws {
        let store = try RelationshipMemoryStore(inMemory: true)

        let existingDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Morgan Diaz",
            organizationName: "River Labs",
            encounterDrafts: [
                EncounterDraft(locationName: "Pier 48", eventName: "Founder Dinner")
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "morgan")]
        )
        _ = try store.finalizeDraft(id: existingDraft.id)

        let incomingDraft = try store.createDraft(
            captureEntryPoint: .quickAdd,
            processingState: .readyForReview,
            fullName: "Jordan Lee",
            organizationName: "Studio North",
            encounterDrafts: [
                EncounterDraft(locationName: "Pier 48", eventName: "Founder Dinner")
            ],
            sourceCaptures: [SourceCaptureDraft(captureKind: .manualQuickAdd, originalFilename: "jordan")]
        )

        let result = try store.matchCandidates(forDraftID: incomingDraft.id)
        let finalized = try store.finalizeDraft(id: incomingDraft.id)

        XCTAssertEqual(result.candidates.count, 1)
        XCTAssertEqual(result.candidates.first?.confidenceBand, .low)
        XCTAssertEqual(result.reviewState, .noCandidates)
        XCTAssertEqual(result.attentionState, .none)
        XCTAssertEqual(finalized.fullName, "Jordan Lee")
    }
}
