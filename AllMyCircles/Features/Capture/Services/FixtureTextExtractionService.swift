import Foundation

private final class BundleToken {}

struct FixtureTextExtractionService: TextExtractionServicing {
    private let fixtureDirectory: URL?

    init(fixtureDirectory: URL? = nil) {
        self.fixtureDirectory = fixtureDirectory
    }
    func extractText(from asset: PersistedSourceAsset, entryPoint: CaptureEntryPoint) async throws -> TextExtractionResult {
        switch entryPoint {
        case .businessCard:
            return try loadFixture(named: "sample-card")
        case .eventBadge:
            return try loadFixture(named: "sample-badge")
        case .quickAdd:
            throw TextExtractionError.unsupportedEntryPoint(.quickAdd)
        }
    }

    private func loadFixture(named name: String) throws -> TextExtractionResult {
        let candidateURLs: [URL?] = [
            fixtureDirectory?.appending(path: "\(name).txt"),
            Bundle.main.url(forResource: name, withExtension: "txt", subdirectory: "Fixtures"),
            Bundle(for: BundleToken.self).url(forResource: name, withExtension: "txt", subdirectory: "Fixtures"),
            Bundle.main.resourceURL?.appending(path: "Fixtures/\(name).txt"),
            Bundle(for: BundleToken.self).resourceURL?.appending(path: "Fixtures/\(name).txt"),
            URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appending(path: "AllMyCircles/Resources/Fixtures/\(name).txt")
        ]

        guard let url = candidateURLs.compactMap({ $0 }).first(where: { FileManager.default.fileExists(atPath: $0.path()) }) else {
            throw TextExtractionError.fixtureMissing(name)
        }

        let raw = try String(contentsOf: url, encoding: .utf8)
        let payload = raw
            .split(separator: "\n")
            .reduce(into: [String: String]()) { partial, line in
                let parts = line.split(separator: ":", maxSplits: 1).map(String.init)
                guard parts.count == 2 else { return }
                partial[parts[0].trimmingCharacters(in: .whitespaces)] = parts[1].trimmingCharacters(in: .whitespaces)
            }

        func proposal(_ key: String, confidenceKey: String? = nil) -> ExtractedFieldProposal? {
            guard let value = payload[key], !value.isEmpty else { return nil }
            let resolvedConfidence = confidenceKey.flatMap { payload[$0] }.flatMap(Double.init) ?? 0.5
            return ExtractedFieldProposal(value: value, confidence: resolvedConfidence)
        }

        return TextExtractionResult(
            extractedText: raw,
            fullName: proposal("fullName", confidenceKey: "fullNameConfidence"),
            givenName: proposal("givenName", confidenceKey: "givenNameConfidence"),
            familyName: proposal("familyName", confidenceKey: "familyNameConfidence"),
            organizationName: proposal("organizationName", confidenceKey: "organizationConfidence"),
            roleTitle: proposal("roleTitle", confidenceKey: "roleTitleConfidence"),
            emailAddress: proposal("emailAddress", confidenceKey: "emailConfidence"),
            phoneNumber: proposal("phoneNumber", confidenceKey: "phoneConfidence"),
            linkedInURL: proposal("linkedInURL", confidenceKey: "linkedInConfidence"),
            encounter: ExtractedEncounterProposal(
                eventName: proposal("eventName", confidenceKey: "eventConfidence"),
                locationName: proposal("locationName", confidenceKey: "locationConfidence"),
                notes: proposal("encounterNotes", confidenceKey: "encounterNotesConfidence")
            )
        )
    }
}
