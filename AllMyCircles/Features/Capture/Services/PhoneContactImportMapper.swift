import Contacts
import Foundation

struct PhoneContactImportMapper {
    func map(contact: CNContact, contactIdentifier: String) -> PhoneContactImportResult {
        let fullName = [contact.givenName, contact.familyName]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        let email = contact.emailAddresses.first?.value as String? ?? ""
        let phoneDigits = contact.phoneNumbers.first?.value.stringValue.filter(\.isNumber) ?? ""
        let phone = phoneDigits.isEmpty ? "" : "+\((phoneDigits.count == 10 ? "1\(phoneDigits)" : phoneDigits))"
        let linkedIn = contact.urlAddresses
            .compactMap { LinkedInImportService().normalize(rawURL: $0.value as String)?.canonicalURL }
            .first ?? ""

        var diagnostics: [ImportDiagnostic] = []
        if email.isEmpty && phone.isEmpty && linkedIn.isEmpty {
            diagnostics.append(.missingDirectContactMethod)
        }
        if contact.organizationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && contact.jobTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            diagnostics.append(.missingCompanyOrRole)
        }

        let sparse = diagnostics.isEmpty == false

        return PhoneContactImportResult(
            fullName: fullName,
            givenName: contact.givenName.trimmingCharacters(in: .whitespacesAndNewlines),
            familyName: contact.familyName.trimmingCharacters(in: .whitespacesAndNewlines),
            organizationName: contact.organizationName.trimmingCharacters(in: .whitespacesAndNewlines),
            roleTitle: contact.jobTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            emailAddress: email.trimmingCharacters(in: .whitespacesAndNewlines),
            phoneNumber: phone,
            linkedInURL: linkedIn,
            notes: contact.note.trimmingCharacters(in: .whitespacesAndNewlines),
            source: ImportedSourceSnapshot(
                provenanceKind: .phoneContact,
                rawSourceText: [fullName, contact.organizationName, email].filter { !$0.isEmpty }.joined(separator: "\n"),
                rawSourceReference: "contacts://\(contactIdentifier)",
                contactIdentifier: contactIdentifier,
                diagnostics: diagnostics,
                importErrorCode: sparse ? "contact_missing_reliable_fields" : nil,
                confidenceScore: sparse ? 0.4 : 0.86
            )
        )
    }
}
