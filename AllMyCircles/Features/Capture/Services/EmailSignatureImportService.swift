import Foundation

struct EmailSignatureImportService {
    func normalize(signature: String) -> EmailSignatureImportResult {
        let rawSignature = signature.trimmingCharacters(in: .whitespacesAndNewlines)
        let allLines = rawSignature
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let email = allLines.compactMap(Self.firstEmail(in:)).first ?? ""
        let phone = allLines.compactMap(Self.firstPhone(in:)).first ?? ""
        let linkedIn = allLines.compactMap(Self.firstLinkedIn(in:)).first ?? ""

        let cleanedLines = allLines.filter { line in
            let normalized = line.lowercased()
            if normalized == "sent from my iphone" || normalized == "sent from iphone" { return false }
            if Self.firstEmail(in: line) != nil { return false }
            if Self.firstPhone(in: line) != nil { return false }
            if Self.firstLinkedIn(in: line) != nil { return false }
            return true
        }

        let nameLine = cleanedLines.first(where: Self.looksLikePersonName) ?? ""
        let leadingCourtesy = cleanedLines.first?.lowercased()
        let fullName = (leadingCourtesy == "thanks," || leadingCourtesy == "thanks") ? "" : nameLine
        let (givenName, familyName) = Self.splitName(fullName)

        let roleCompanyLine = cleanedLines.dropFirst(fullName.isEmpty ? 0 : 1).first ?? ""
        let (roleTitle, organizationName) = Self.extractRoleAndCompany(from: roleCompanyLine)

        var diagnostics: [ImportDiagnostic] = []
        if fullName.isEmpty { diagnostics.append(.missingFullName) }
        if roleTitle.isEmpty && organizationName.isEmpty { diagnostics.append(.missingCompanyOrRole) }
        if email.isEmpty && phone.isEmpty && linkedIn.isEmpty { diagnostics.append(.missingDirectContactMethod) }

        let errorCode = diagnostics.isEmpty ? nil : "signature_too_sparse"
        let confidence = diagnostics.isEmpty ? 0.78 : 0.32

        return EmailSignatureImportResult(
            fullName: fullName,
            givenName: givenName,
            familyName: familyName,
            organizationName: organizationName,
            roleTitle: roleTitle,
            emailAddress: email,
            phoneNumber: phone,
            linkedInURL: linkedIn,
            notes: "",
            source: ImportedSourceSnapshot(
                provenanceKind: .emailSignature,
                rawSourceText: rawSignature,
                rawSourceReference: "email-signature://inline",
                contactIdentifier: nil,
                diagnostics: diagnostics,
                importErrorCode: errorCode,
                confidenceScore: confidence
            )
        )
    }

    private static func firstEmail(in text: String) -> String? {
        let pattern = "[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, options: [], range: range), let swiftRange = Range(match.range, in: text) else { return nil }
        return String(text[swiftRange]).lowercased()
    }

    private static func firstPhone(in text: String) -> String? {
        let digits = text.filter(\.isNumber)
        guard digits.count >= 10 else { return nil }
        let normalized = digits.count == 10 ? "1\(digits)" : digits
        return "+\(normalized)"
    }

    private static func firstLinkedIn(in text: String) -> String? {
        LinkedInImportService().normalize(rawURL: text)?.canonicalURL
    }

    private static func looksLikePersonName(_ value: String) -> Bool {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if normalized == "thanks" || normalized == "thanks," { return false }
        let parts = value.split(separator: " ").map(String.init)
        guard parts.count >= 2 else { return false }
        return parts.allSatisfy { part in
            let trimmed = part.trimmingCharacters(in: CharacterSet(charactersIn: ","))
            guard trimmed.isEmpty == false else { return false }
            return trimmed.unicodeScalars.allSatisfy { CharacterSet.letters.contains($0) || $0 == "-" || $0 == "'" }
        }
    }

    private static func splitName(_ fullName: String) -> (String, String) {
        let parts = fullName.split(separator: " ").map(String.init)
        guard parts.count >= 2 else { return ("", "") }
        return (parts.dropLast().joined(separator: " "), parts.last ?? "")
    }

    private static func extractRoleAndCompany(from line: String) -> (String, String) {
        guard !line.isEmpty else { return ("", "") }
        if line.contains(",") {
            let pieces = line.split(separator: ",", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            if pieces.count == 2 { return (pieces[0], pieces[1]) }
        }
        return ("", line)
    }
}
