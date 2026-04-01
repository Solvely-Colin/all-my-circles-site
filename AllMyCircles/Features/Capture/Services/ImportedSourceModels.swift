import Foundation

enum ImportedSourceProvenanceKind: String, Codable, CaseIterable, Sendable {
    case emailSignature
    case linkedInURL
    case phoneContact
}

enum ImportDiagnostic: String, Codable, CaseIterable, Sendable {
    case missingFullName
    case missingCompanyOrRole
    case missingDirectContactMethod
    case unsupportedLinkedInPath
}

struct ImportedSourceSnapshot: Equatable, Sendable {
    var provenanceKind: ImportedSourceProvenanceKind
    var rawSourceText: String
    var rawSourceReference: String
    var contactIdentifier: String?
    var diagnostics: [ImportDiagnostic]
    var importErrorCode: String?
    var confidenceScore: Double
}

struct EmailSignatureImportResult: Equatable, Sendable {
    var fullName: String
    var givenName: String
    var familyName: String
    var organizationName: String
    var roleTitle: String
    var emailAddress: String
    var phoneNumber: String
    var linkedInURL: String
    var notes: String
    var source: ImportedSourceSnapshot
}

struct LinkedInImportResult: Equatable, Sendable {
    var canonicalURL: String
    var source: ImportedSourceSnapshot
}

struct PhoneContactImportResult: Equatable, Sendable {
    var fullName: String
    var givenName: String
    var familyName: String
    var organizationName: String
    var roleTitle: String
    var emailAddress: String
    var phoneNumber: String
    var linkedInURL: String
    var notes: String
    var source: ImportedSourceSnapshot
}
