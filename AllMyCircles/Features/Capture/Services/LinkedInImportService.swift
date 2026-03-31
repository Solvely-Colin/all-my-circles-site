import Foundation

struct LinkedInImportService {
    func normalize(rawURL: String) -> LinkedInImportResult? {
        let trimmed = rawURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return nil }

        let prefixed = trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") ? trimmed : "https://\(trimmed)"
        guard let components = URLComponents(string: prefixed), let host = components.host?.lowercased() else { return nil }
        guard host == "linkedin.com" || host == "www.linkedin.com" else { return nil }

        let pathParts = components.path.split(separator: "/").map(String.init)
        guard pathParts.count >= 2, pathParts[0].lowercased() == "in" else { return nil }
        let slug = pathParts[1].trimmingCharacters(in: .whitespacesAndNewlines)
        guard slug.isEmpty == false else { return nil }

        let canonicalURL = "https://www.linkedin.com/in/\(slug)"
        return LinkedInImportResult(
            canonicalURL: canonicalURL,
            source: ImportedSourceSnapshot(
                provenanceKind: .linkedInURL,
                rawSourceText: canonicalURL,
                rawSourceReference: trimmed,
                contactIdentifier: nil,
                diagnostics: [],
                importErrorCode: nil,
                confidenceScore: 0.91
            )
        )
    }

    func diagnostics(for rawURL: String) -> [ImportDiagnostic] {
        normalize(rawURL: rawURL) == nil ? [.unsupportedLinkedInPath] : []
    }

    func failureCode(for rawURL: String) -> String? {
        normalize(rawURL: rawURL) == nil ? "unsupported_linkedin_url" : nil
    }
}
