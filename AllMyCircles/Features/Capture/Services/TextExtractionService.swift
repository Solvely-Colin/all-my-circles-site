import Foundation

struct ExtractedFieldProposal: Equatable, Sendable {
    let value: String
    let confidence: Double
}

struct ExtractedEncounterProposal: Equatable, Sendable {
    let eventName: ExtractedFieldProposal?
    let locationName: ExtractedFieldProposal?
    let notes: ExtractedFieldProposal?
}

struct TextExtractionResult: Equatable, Sendable {
    let extractedText: String
    let fullName: ExtractedFieldProposal?
    let givenName: ExtractedFieldProposal?
    let familyName: ExtractedFieldProposal?
    let organizationName: ExtractedFieldProposal?
    let roleTitle: ExtractedFieldProposal?
    let emailAddress: ExtractedFieldProposal?
    let phoneNumber: ExtractedFieldProposal?
    let linkedInURL: ExtractedFieldProposal?
    let encounter: ExtractedEncounterProposal

    var topConfidence: Double? {
        [
            fullName?.confidence,
            givenName?.confidence,
            familyName?.confidence,
            organizationName?.confidence,
            roleTitle?.confidence,
            emailAddress?.confidence,
            phoneNumber?.confidence,
            linkedInURL?.confidence,
            encounter.eventName?.confidence,
            encounter.locationName?.confidence,
            encounter.notes?.confidence,
        ]
        .compactMap { $0 }
        .max()
    }
}

protocol TextExtractionServicing: Sendable {
    func extractText(from asset: PersistedSourceAsset, entryPoint: CaptureEntryPoint) async throws -> TextExtractionResult
}

enum TextExtractionError: Error, Equatable {
    case unsupportedEntryPoint(CaptureEntryPoint)
    case fixtureMissing(String)
}
