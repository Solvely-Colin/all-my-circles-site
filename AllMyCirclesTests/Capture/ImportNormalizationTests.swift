import Contacts
import XCTest
@testable import AllMyCircles

@MainActor
final class ImportNormalizationTests: XCTestCase {
    func testEmailSignatureImportParsesConservativeIdentityAndPreservesRawSource() throws {
        let signature = """
        Jordan Lee
        Founder, Northstar Labs
        jordan@northstarlabs.com
        (415) 555-0199
        linkedin.com/in/jordanlee
        Sent from my iPhone
        """

        let result = try XCTUnwrap(makeEmailSignatureImportResult(from: signature))

        XCTAssertEqual(result.fullName, "Jordan Lee")
        XCTAssertEqual(result.organizationName, "Northstar Labs")
        XCTAssertEqual(result.roleTitle, "Founder")
        XCTAssertEqual(result.emailAddress, "jordan@northstarlabs.com")
        XCTAssertEqual(result.phoneNumber, "+14155550199")
        XCTAssertEqual(result.linkedInURL, "https://www.linkedin.com/in/jordanlee")
        XCTAssertEqual(result.rawSourceText, signature)
        XCTAssertEqual(result.provenanceKind, .emailSignature)
        XCTAssertEqual(result.diagnostics, [])
        XCTAssertEqual(result.confidenceScore, 0.78, accuracy: 0.001)
    }

    func testEmailSignatureImportFlagsSparseSignatureWithoutInventingFields() throws {
        let signature = """
        Thanks,
        Maya
        Sent from my iPhone
        """

        let result = try XCTUnwrap(makeEmailSignatureImportResult(from: signature))

        XCTAssertEqual(result.fullName, "")
        XCTAssertEqual(result.organizationName, "")
        XCTAssertEqual(result.emailAddress, "")
        XCTAssertEqual(result.phoneNumber, "")
        XCTAssertEqual(result.linkedInURL, "")
        XCTAssertEqual(result.diagnostics, [.missingFullName, .missingCompanyOrRole, .missingDirectContactMethod])
        XCTAssertEqual(result.importErrorCode, "signature_too_sparse")
        XCTAssertLessThan(result.confidenceScore, 0.4)
    }

    func testLinkedInImportCanonicalizesSupportedVariantsAndPreservesRawURL() throws {
        let result = try XCTUnwrap(makeLinkedInImportResult(from: "linkedin.com/in/jordan-lee/?trk=people-guest_profile-result-card"))

        XCTAssertEqual(result.canonicalURL, "https://www.linkedin.com/in/jordan-lee")
        XCTAssertEqual(result.rawURL, "linkedin.com/in/jordan-lee/?trk=people-guest_profile-result-card")
        XCTAssertEqual(result.provenanceKind, .linkedInURL)
        XCTAssertEqual(result.importErrorCode, nil)
        XCTAssertEqual(result.diagnostics, [])
        XCTAssertEqual(result.confidenceScore, 0.91, accuracy: 0.001)
    }

    func testLinkedInImportRejectsUnsupportedProfilesWithDeterministicDiagnostic() {
        let result = makeLinkedInImportResult(from: "https://www.linkedin.com/company/acme")

        XCTAssertNil(result)
        XCTAssertEqual(makeLinkedInImportFailureCode(for: "https://www.linkedin.com/company/acme"), "unsupported_linkedin_url")
        XCTAssertEqual(makeLinkedInImportDiagnostics(for: "https://www.linkedin.com/company/acme"), [.unsupportedLinkedInPath])
    }

    func testPhoneContactMappingUsesConservativeFieldsAndReportsSparseInput() throws {
        let contact = CNMutableContact()
        contact.givenName = "Priya"
        contact.familyName = "Shah"
        contact.organizationName = "Atlas Bio"
        contact.jobTitle = "Research Partner"
        contact.emailAddresses = [CNLabeledValue(label: CNLabelWork, value: "priya@atlas.bio")]
        contact.phoneNumbers = [CNLabeledValue(label: CNLabelPhoneNumberMobile, value: CNPhoneNumber(stringValue: "+1 (212) 555-0188"))]
        contact.urlAddresses = [CNLabeledValue(label: CNLabelURLAddressHomePage, value: "https://linkedin.com/in/priyashah" as NSString)]
        contact.note = "Met through climate investing circle"

        let result = makePhoneContactImportResult(from: contact, contactIdentifier: "contact-123")

        XCTAssertEqual(result.fullName, "Priya Shah")
        XCTAssertEqual(result.organizationName, "Atlas Bio")
        XCTAssertEqual(result.roleTitle, "Research Partner")
        XCTAssertEqual(result.emailAddress, "priya@atlas.bio")
        XCTAssertEqual(result.phoneNumber, "+12125550188")
        XCTAssertEqual(result.linkedInURL, "https://www.linkedin.com/in/priyashah")
        XCTAssertEqual(result.notes, "Met through climate investing circle")
        XCTAssertEqual(result.contactIdentifier, "contact-123")
        XCTAssertEqual(result.provenanceKind, .phoneContact)
        XCTAssertEqual(result.diagnostics, [])
        XCTAssertNil(result.importErrorCode)
        XCTAssertEqual(result.confidenceScore, 0.86, accuracy: 0.001)
    }

    func testPhoneContactMappingEmitsSparseDiagnosticForNameOnlyContact() {
        let contact = CNMutableContact()
        contact.givenName = "Taylor"

        let result = makePhoneContactImportResult(from: contact, contactIdentifier: "contact-sparse")

        XCTAssertEqual(result.fullName, "Taylor")
        XCTAssertEqual(result.emailAddress, "")
        XCTAssertEqual(result.phoneNumber, "")
        XCTAssertEqual(result.linkedInURL, "")
        XCTAssertEqual(result.importErrorCode, "contact_missing_reliable_fields")
        XCTAssertEqual(result.diagnostics, [.missingDirectContactMethod, .missingCompanyOrRole])
        XCTAssertLessThan(result.confidenceScore, 0.45)
    }
}

private struct EmailSignatureImportAssertionResult {
    let fullName: String
    let organizationName: String
    let roleTitle: String
    let emailAddress: String
    let phoneNumber: String
    let linkedInURL: String
    let rawSourceText: String
    let provenanceKind: ImportedSourceProvenanceKind
    let diagnostics: [ImportDiagnostic]
    let importErrorCode: String?
    let confidenceScore: Double
}

private struct LinkedInImportAssertionResult {
    let canonicalURL: String
    let rawURL: String
    let provenanceKind: ImportedSourceProvenanceKind
    let diagnostics: [ImportDiagnostic]
    let importErrorCode: String?
    let confidenceScore: Double
}

private struct PhoneContactImportAssertionResult {
    let fullName: String
    let organizationName: String
    let roleTitle: String
    let emailAddress: String
    let phoneNumber: String
    let linkedInURL: String
    let notes: String
    let contactIdentifier: String
    let provenanceKind: ImportedSourceProvenanceKind
    let diagnostics: [ImportDiagnostic]
    let importErrorCode: String?
    let confidenceScore: Double
}

private func makeEmailSignatureImportResult(from signature: String) -> EmailSignatureImportAssertionResult? {
    let result = EmailSignatureImportService().normalize(signature: signature)
    return EmailSignatureImportAssertionResult(
        fullName: result.fullName,
        organizationName: result.organizationName,
        roleTitle: result.roleTitle,
        emailAddress: result.emailAddress,
        phoneNumber: result.phoneNumber,
        linkedInURL: result.linkedInURL,
        rawSourceText: result.source.rawSourceText,
        provenanceKind: result.source.provenanceKind,
        diagnostics: result.source.diagnostics,
        importErrorCode: result.source.importErrorCode,
        confidenceScore: result.source.confidenceScore
    )
}

private func makeLinkedInImportResult(from rawURL: String) -> LinkedInImportAssertionResult? {
    guard let result = LinkedInImportService().normalize(rawURL: rawURL) else { return nil }
    return LinkedInImportAssertionResult(
        canonicalURL: result.canonicalURL,
        rawURL: result.source.rawSourceReference,
        provenanceKind: result.source.provenanceKind,
        diagnostics: result.source.diagnostics,
        importErrorCode: result.source.importErrorCode,
        confidenceScore: result.source.confidenceScore
    )
}

private func makeLinkedInImportFailureCode(for rawURL: String) -> String? {
    LinkedInImportService().failureCode(for: rawURL)
}

private func makeLinkedInImportDiagnostics(for rawURL: String) -> [ImportDiagnostic] {
    LinkedInImportService().diagnostics(for: rawURL)
}

private func makePhoneContactImportResult(from contact: CNContact, contactIdentifier: String) -> PhoneContactImportAssertionResult {
    let result = PhoneContactImportMapper().map(contact: contact, contactIdentifier: contactIdentifier)
    return PhoneContactImportAssertionResult(
        fullName: result.fullName,
        organizationName: result.organizationName,
        roleTitle: result.roleTitle,
        emailAddress: result.emailAddress,
        phoneNumber: result.phoneNumber,
        linkedInURL: result.linkedInURL,
        notes: result.notes,
        contactIdentifier: result.source.contactIdentifier ?? "",
        provenanceKind: result.source.provenanceKind,
        diagnostics: result.source.diagnostics,
        importErrorCode: result.source.importErrorCode,
        confidenceScore: result.source.confidenceScore
    )
}
