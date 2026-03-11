import Contacts
import XCTest
@testable import AllMyCircles

@MainActor
final class CaptureFlowAdditionalSourcesTests: XCTestCase {
    func testEmailSignatureImportCreatesDraftWithImportedSourceProvenanceAndFinalizeBlockers() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let viewModel = CaptureFlowViewModel(
            store: store,
            sourceAssetStore: TestSourceAssetStore(),
            textExtractionService: FixtureTextExtractionService(fixtureDirectory: URL(fileURLWithPath: NSTemporaryDirectory()))
        )

        try startEmailSignatureImport(
            on: viewModel,
            signature: """
            Jordan Lee
            Founder, Northstar Labs
            jordan@northstarlabs.com
            linkedin.com/in/jordanlee
            """
        )

        let draft = try XCTUnwrap(viewModel.currentDraft)
        let source = try XCTUnwrap(draft.sourceCaptures.first)
        XCTAssertEqual(draft.captureEntryPoint, .emailSignature)
        XCTAssertEqual(source.captureKind, .emailSignatureText)
        XCTAssertEqual(source.extractedText, "Jordan Lee\nFounder, Northstar Labs\njordan@northstarlabs.com\nlinkedin.com/in/jordanlee")
        XCTAssertEqual(source.assetReference, "email-signature://inline")
        XCTAssertEqual(source.originalFilename, "email-signature.txt")
        XCTAssertEqual(source.confidenceScore ?? 0, 0.78, accuracy: 0.001)
        XCTAssertEqual(source.importErrorCode, nil)
        XCTAssertEqual(viewModel.diagnostics.lastErrorCode, nil)
        XCTAssertEqual(viewModel.diagnostics.validationFailures, [.missingEncounterContext])
        XCTAssertEqual(viewModel.diagnostics.phases, ["draftCreated", "importNormalized", "validationBlocked"])
    }

    func testLinkedInImportCanonicalizesURLAndFlagsInvalidInput() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let viewModel = CaptureFlowViewModel(
            store: store,
            sourceAssetStore: TestSourceAssetStore(),
            textExtractionService: FixtureTextExtractionService(fixtureDirectory: URL(fileURLWithPath: NSTemporaryDirectory()))
        )

        try startLinkedInImport(on: viewModel, url: "linkedin.com/in/alexrivera/?trk=public-profile")
        var draft = try XCTUnwrap(viewModel.currentDraft)
        var source = try XCTUnwrap(draft.sourceCaptures.first)
        XCTAssertEqual(draft.captureEntryPoint, .linkedInURL)
        XCTAssertEqual(draft.linkedInURL, "https://www.linkedin.com/in/alexrivera")
        XCTAssertEqual(source.captureKind, .linkedInProfileURL)
        XCTAssertEqual(source.assetReference, "linkedin.com/in/alexrivera/?trk=public-profile")
        XCTAssertEqual(source.originalFilename, "linkedin-url")
        XCTAssertEqual(source.extractedText, "https://www.linkedin.com/in/alexrivera")
        XCTAssertEqual(source.confidenceScore ?? 0, 0.91, accuracy: 0.001)
        XCTAssertEqual(viewModel.diagnostics.validationFailures, [.missingEncounterContext])

        XCTAssertThrowsError(try startLinkedInImport(on: viewModel, url: "https://www.linkedin.com/company/acme"))
        draft = try XCTUnwrap(viewModel.currentDraft)
        source = try XCTUnwrap(draft.sourceCaptures.first)
        XCTAssertEqual(draft.captureEntryPoint, .linkedInURL)
        XCTAssertEqual(source.captureKind, .linkedInProfileURL)
        XCTAssertEqual(source.importErrorCode, "unsupported_linkedin_url")
        XCTAssertEqual(draft.importErrorCode, "unsupported_linkedin_url")
        XCTAssertEqual(viewModel.diagnostics.phases, ["draftCreated", "importFailed", "validationBlocked"])
    }

    func testPhoneContactImportCreatesDraftWithContactReferenceAndSharedFinalizeBlockers() throws {
        let store = try RelationshipMemoryStore(inMemory: true)
        let viewModel = CaptureFlowViewModel(
            store: store,
            sourceAssetStore: TestSourceAssetStore(),
            textExtractionService: FixtureTextExtractionService(fixtureDirectory: URL(fileURLWithPath: NSTemporaryDirectory()))
        )
        let contact = CNMutableContact()
        contact.givenName = "Priya"
        contact.familyName = "Shah"
        contact.organizationName = "Atlas Bio"
        contact.emailAddresses = [CNLabeledValue(label: CNLabelWork, value: "priya@atlas.bio")]

        try startPhoneContactImport(on: viewModel, contact: contact, identifier: "contact-42")

        let draft = try XCTUnwrap(viewModel.currentDraft)
        let source = try XCTUnwrap(draft.sourceCaptures.first)
        XCTAssertEqual(draft.captureEntryPoint, .phoneContact)
        XCTAssertEqual(draft.fullName, "Priya Shah")
        XCTAssertEqual(draft.emailAddress, "priya@atlas.bio")
        XCTAssertEqual(source.captureKind, .phoneContactCard)
        XCTAssertEqual(source.assetReference, "contacts://contact-42")
        XCTAssertEqual(source.originalFilename, "contact-42")
        XCTAssertEqual(source.importErrorCode, nil)
        XCTAssertEqual(source.confidenceScore ?? 0, 0.86, accuracy: 0.001)
        XCTAssertEqual(viewModel.diagnostics.validationFailures, [.missingEncounterContext])
        XCTAssertEqual(viewModel.diagnostics.phases, ["draftCreated", "importNormalized", "validationBlocked"])
    }
}

@MainActor
private func startEmailSignatureImport(on viewModel: CaptureFlowViewModel, signature: String) throws {
    try viewModel.startEmailSignatureImport(signature: signature)
}

@MainActor
private func startLinkedInImport(on viewModel: CaptureFlowViewModel, url: String) throws {
    try viewModel.startLinkedInImport(url: url)
}

@MainActor
private func startPhoneContactImport(on viewModel: CaptureFlowViewModel, contact: CNContact, identifier: String) throws {
    try viewModel.startPhoneContactImport(contact: contact, identifier: identifier)
}
