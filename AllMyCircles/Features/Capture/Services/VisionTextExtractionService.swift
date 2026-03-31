import Foundation
import UIKit
import Vision

struct VisionTextExtractionService: TextExtractionServicing {
    func extractText(from asset: PersistedSourceAsset, entryPoint: CaptureEntryPoint) async throws -> TextExtractionResult {
        switch entryPoint {
        case .businessCard, .eventBadge:
            break
        case .quickAdd, .emailSignature, .linkedInURL, .phoneContact:
            throw TextExtractionError.unsupportedEntryPoint(entryPoint)
        }

        let recognizedLines = try await recognizeText(atPath: asset.assetReference)
        let rawText = recognizedLines.joined(separator: "\n")
        let parsed = parseContactFields(from: recognizedLines)

        return TextExtractionResult(
            extractedText: rawText,
            fullName: parsed.fullName,
            givenName: parsed.givenName,
            familyName: parsed.familyName,
            organizationName: parsed.organizationName,
            roleTitle: parsed.roleTitle,
            emailAddress: parsed.emailAddress,
            phoneNumber: parsed.phoneNumber,
            linkedInURL: parsed.linkedInURL,
            encounter: ExtractedEncounterProposal(eventName: nil, locationName: nil, notes: nil)
        )
    }

    // MARK: - Vision OCR

    private func recognizeText(atPath path: String) async throws -> [String] {
        guard let image = UIImage(contentsOfFile: path),
              let cgImage = image.cgImage else {
            throw VisionExtractionError.imageLoadFailed(path)
        }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let observations = request.results as? [VNRecognizedTextObservation] ?? []
                let lines = observations.compactMap { $0.topCandidates(1).first?.string }
                continuation.resume(returning: lines)
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    // MARK: - Contact field parsing

    private struct ParsedFields {
        var fullName: ExtractedFieldProposal?
        var givenName: ExtractedFieldProposal?
        var familyName: ExtractedFieldProposal?
        var organizationName: ExtractedFieldProposal?
        var roleTitle: ExtractedFieldProposal?
        var emailAddress: ExtractedFieldProposal?
        var phoneNumber: ExtractedFieldProposal?
        var linkedInURL: ExtractedFieldProposal?
    }

    private func parseContactFields(from lines: [String]) -> ParsedFields {
        var result = ParsedFields()

        let emailPattern = /[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}/
        let phonePattern = /[\+]?[\d][\d\s\-\(\)\.]{6,}/
        let linkedInPattern = /(?:https?:\/\/)?(?:www\.)?linkedin\.com\/in\/[A-Za-z0-9_\-]+/
        let urlPattern = /(?:https?:\/\/)?(?:www\.)?[A-Za-z0-9\-]+\.[A-Za-z]{2,}(?:\/\S*)?/
        let orgSuffixPattern = /\b(?:Inc|LLC|Corp|Co|Ltd|Company|Group|Foundation|Associates|Partners|Consulting|Technologies|Labs|Studio|Agency|Solutions)\b/
        let titlePattern = /\b(?:CEO|CTO|CIO|COO|CFO|CPO|CMO|VP|President|Director|Manager|Head|Lead|Senior|Principal|Staff|Engineer|Developer|Designer|Consultant|Analyst|Architect|Coordinator|Specialist|Advisor|Founder|Partner|Associate|Administrator|Recruiter|Evangelist)\b/

        var classifiedIndices = Set<Int>()

        // Pass 1: exact regex matches (high confidence)
        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }

            if result.emailAddress == nil, let match = trimmed.firstMatch(of: emailPattern) {
                result.emailAddress = ExtractedFieldProposal(value: String(match.output), confidence: 0.9)
                classifiedIndices.insert(index)
            }

            if result.linkedInURL == nil, let match = trimmed.firstMatch(of: linkedInPattern) {
                result.linkedInURL = ExtractedFieldProposal(value: String(match.output), confidence: 0.9)
                classifiedIndices.insert(index)
            } else if result.linkedInURL == nil, let match = trimmed.firstMatch(of: urlPattern),
                      String(match.output).lowercased().contains("linkedin") {
                result.linkedInURL = ExtractedFieldProposal(value: String(match.output), confidence: 0.7)
                classifiedIndices.insert(index)
            }

            if result.phoneNumber == nil, let match = trimmed.firstMatch(of: phonePattern) {
                let digits = String(match.output).filter(\.isNumber)
                if digits.count >= 7 {
                    result.phoneNumber = ExtractedFieldProposal(value: String(match.output).trimmingCharacters(in: .whitespaces), confidence: 0.9)
                    classifiedIndices.insert(index)
                }
            }
        }

        // Pass 2: organization and role by keyword (medium confidence)
        for (index, line) in lines.enumerated() {
            guard !classifiedIndices.contains(index) else { continue }
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }

            if result.organizationName == nil, trimmed.firstMatch(of: orgSuffixPattern) != nil {
                result.organizationName = ExtractedFieldProposal(value: trimmed, confidence: 0.7)
                classifiedIndices.insert(index)
            }

            if result.roleTitle == nil, trimmed.firstMatch(of: titlePattern) != nil {
                result.roleTitle = ExtractedFieldProposal(value: trimmed, confidence: 0.7)
                classifiedIndices.insert(index)
            }
        }

        // Pass 3: name heuristic — first unclassified line that looks like a name
        for (index, line) in lines.enumerated() {
            guard !classifiedIndices.contains(index) else { continue }
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            guard trimmed.count <= 60 else { continue }
            guard trimmed.firstMatch(of: emailPattern) == nil else { continue }
            guard trimmed.firstMatch(of: phonePattern) == nil else { continue }
            guard trimmed.firstMatch(of: urlPattern) == nil else { continue }

            let words = trimmed.split(separator: " ").map(String.init)
            if (1...4).contains(words.count), words.allSatisfy({ $0.first?.isUppercase == true }) {
                result.fullName = ExtractedFieldProposal(value: trimmed, confidence: 0.6)
                classifiedIndices.insert(index)

                if words.count >= 2 {
                    result.givenName = ExtractedFieldProposal(value: words[0], confidence: 0.6)
                    result.familyName = ExtractedFieldProposal(value: words.dropFirst().joined(separator: " "), confidence: 0.6)
                } else {
                    result.givenName = ExtractedFieldProposal(value: words[0], confidence: 0.5)
                }
                break
            }
        }

        // Pass 4: fallback organization — line after the name if not yet classified
        if result.organizationName == nil, let nameIndex = lines.indices.first(where: { result.fullName?.value == lines[$0].trimmingCharacters(in: .whitespacesAndNewlines) }) {
            let nextIndex = nameIndex + 1
            if nextIndex < lines.count, !classifiedIndices.contains(nextIndex) {
                let candidate = lines[nextIndex].trimmingCharacters(in: .whitespacesAndNewlines)
                if !candidate.isEmpty, candidate.firstMatch(of: emailPattern) == nil,
                   candidate.firstMatch(of: phonePattern) == nil {
                    result.organizationName = ExtractedFieldProposal(value: candidate, confidence: 0.5)
                    classifiedIndices.insert(nextIndex)
                }
            }
        }

        return result
    }
}

enum VisionExtractionError: Error, Equatable {
    case imageLoadFailed(String)
}
