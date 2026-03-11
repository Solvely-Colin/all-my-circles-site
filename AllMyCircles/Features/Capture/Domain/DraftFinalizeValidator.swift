import Foundation

enum DraftValidationFailure: String, Codable, CaseIterable, Sendable {
    case missingIdentity
    case missingEncounterContext
    case ambiguousMatchDecisionRequired

    var description: String {
        switch self {
        case .missingIdentity:
            return "Add a name or enough identifying details before saving."
        case .missingEncounterContext:
            return "Add at least one encounter context detail before saving."
        case .ambiguousMatchDecisionRequired:
            return "Choose whether to merge with an existing person or keep this contact separate before saving."
        }
    }
}

struct DraftValidationResult: Equatable, Sendable {
    let failures: [DraftValidationFailure]

    var isValid: Bool { failures.isEmpty }
}

enum DraftFinalizeValidator {
    static func validate(_ draft: ContactDraft) -> DraftValidationResult {
        let hasIdentity =
            !draft.trimmedFullName.isEmpty ||
            (!draft.trimmedGivenName.isEmpty && !draft.trimmedFamilyName.isEmpty) ||
            !draft.trimmedOrganizationName.isEmpty ||
            !draft.trimmedEmailAddress.isEmpty ||
            !draft.trimmedPhoneNumber.isEmpty ||
            !draft.trimmedLinkedInURL.isEmpty

        var failures: [DraftValidationFailure] = []

        if !hasIdentity {
            failures.append(.missingIdentity)
        }

        if !draft.hasAnyEncounterContext {
            failures.append(.missingEncounterContext)
        }

        if draft.matchReviewState == .needsDecision, draft.matchDecision == .undecided {
            failures.append(.ambiguousMatchDecisionRequired)
        }

        return DraftValidationResult(failures: failures)
    }
}
