import SwiftUI

struct ValidationStatusCard: View {
    let processingState: DraftProcessingState
    let validationResult: DraftValidationResult
    let lastProcessingErrorCode: String?
    let lastProcessingErrorMessage: String?
    let lastProcessingErrorAt: Date?

    var body: some View {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        BentoCard(tone: statusTone, emphasis: true) {
            HStack(alignment: .top, spacing: BentoTheme.Spacing.medium) {
                Image(systemName: statusIcon)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(statusTone.tint)
                VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                    Text(statusTitle)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        .accessibilityIdentifier("draftReviewStatusTitle")

                    Text(statusSummary)
                        .font(.subheadline)
                        .foregroundStyle(BentoTheme.Palette.inkSecondary)
                        .accessibilityIdentifier("draftReviewStatusSummary")
                }
            }

            if !validationResult.isValid {
                BentoCard(tone: statusTone) {
                    VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
                        Text("To save this person:")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        ForEach(validationResult.failures, id: \.rawValue) { failure in
                            Label(failure.description, systemImage: "exclamationmark.circle")
                                .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        }
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
        BentoCard(tone: statusTone, prominence: 22) {
            Label(statusTitle, systemImage: statusIcon)
                .font(.headline)
                .foregroundStyle(BentoTheme.toneColor(statusTone))
                .accessibilityIdentifier("draftReviewStatusTitle")

            Text(statusSummary)
                .font(.subheadline)
                .foregroundStyle(BentoTheme.secondaryText)
                .accessibilityIdentifier("draftReviewStatusSummary")

            if !validationResult.isValid {
                VStack(alignment: .leading, spacing: 8) {
                    Text("To save this person")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(BentoTheme.primaryText)
                    ForEach(validationResult.failures, id: \.rawValue) { failure in
                        Label(failure.description, systemImage: "exclamationmark.circle")
                            .foregroundStyle(BentoTheme.primaryText)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                    }
                    .accessibilityIdentifier("validationStatusCard")
                }
            }

            if let lastProcessingErrorCode, let lastProcessingErrorMessage {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                BentoCard(tone: .danger) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Last processing issue")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(BentoTheme.Palette.inkPrimary)
                        Text(lastProcessingErrorCode)
                            .font(.caption.monospaced())
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
                        Text(lastProcessingErrorMessage)
                            .font(.caption)
                            .foregroundStyle(BentoTheme.Palette.inkSecondary)
                        if let lastProcessingErrorAt {
                            Text(lastProcessingErrorAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2)
                                .foregroundStyle(BentoTheme.Palette.inkTertiary)
                        }
=======
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                BentoCard(tone: .danger, prominence: 16) {
                    Text("Last processing issue")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(BentoTheme.primaryText)
                    Text(lastProcessingErrorCode)
                        .font(.caption.monospaced())
                        .foregroundStyle(BentoTheme.secondaryText)
                    Text(lastProcessingErrorMessage)
                        .font(.caption)
                        .foregroundStyle(BentoTheme.secondaryText)
                    if let lastProcessingErrorAt {
                        Text(lastProcessingErrorAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(BentoTheme.tertiaryText)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
=======
>>>>>>> gsd/M002/S04
                    }
                    .accessibilityIdentifier("draftProcessingErrorCard")
                }
            }
        }
    }

    private var statusTitle: String {
        switch processingState {
        case .processing:
            return "Processing capture"
        case .failed:
            return "Processing needs attention"
        case .blocked:
            return "Save blocked"
        case .readyForReview:
            return validationResult.isValid ? "Ready to save" : "Review needed before save"
        case .finalized:
            return "Saved"
        case .idle:
            return "Draft not started"
        }
    }

    private var statusSummary: String {
        switch processingState {
        case .processing:
            return "The draft is still extracting details from the source capture."
        case .failed:
            return "The source capture did not finish processing. You can still review and complete the draft manually."
        case .blocked, .readyForReview:
            if validationResult.isValid {
                return "This draft satisfies the save rule and can be finalized locally."
            }
            return "This draft is preserved locally, and the save button will unlock as soon as the missing requirements are filled in."
        case .finalized:
            return "This draft has already been finalized into a saved person."
        case .idle:
            return "Start a capture to create a local draft."
        }
    }

    private var statusIcon: String {
        switch processingState {
        case .processing:
            return "hourglass"
        case .failed:
            return "exclamationmark.triangle"
        case .blocked:
            return "xmark.circle"
        case .readyForReview:
            return validationResult.isValid ? "checkmark.circle" : "square.and.pencil"
        case .finalized:
            return "checkmark.seal"
        case .idle:
            return "circle"
        }
    }

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
    private var statusTone: BentoTheme.StatusTone {
        switch processingState {
        case .processing:
            return .active
=======
    private var statusTone: BentoTone {
        switch processingState {
        case .processing:
            return .support
>>>>>>> gsd/M002/S04
=======
    private var statusTone: BentoTone {
        switch processingState {
        case .processing:
            return .support
>>>>>>> gsd/M002/S04
=======
    private var statusTone: BentoTone {
        switch processingState {
        case .processing:
            return .support
>>>>>>> gsd/M002/S04
=======
    private var statusTone: BentoTone {
        switch processingState {
        case .processing:
            return .support
>>>>>>> gsd/M002/S04
        case .failed, .blocked:
            return .danger
        case .readyForReview:
            return validationResult.isValid ? .success : .warning
        case .finalized:
            return .success
        case .idle:
            return .neutral
        }
    }
}
