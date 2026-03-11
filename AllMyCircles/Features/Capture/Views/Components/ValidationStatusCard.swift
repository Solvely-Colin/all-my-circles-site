import SwiftUI

struct ValidationStatusCard: View {
    let processingState: DraftProcessingState
    let validationResult: DraftValidationResult
    let lastProcessingErrorCode: String?
    let lastProcessingErrorMessage: String?
    let lastProcessingErrorAt: Date?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(statusTitle, systemImage: statusIcon)
                .font(.headline)
                .foregroundStyle(statusColor)
                .accessibilityIdentifier("draftReviewStatusTitle")

            Text(statusSummary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("draftReviewStatusSummary")

            if !validationResult.isValid {
                VStack(alignment: .leading, spacing: 8) {
                    Text("To save this person:")
                        .font(.subheadline.weight(.semibold))
                    ForEach(validationResult.failures, id: \.rawValue) { failure in
                        Label(failure.description, systemImage: "exclamationmark.circle")
                            .foregroundStyle(.primary)
                    }
                }
                .accessibilityIdentifier("validationStatusCard")
            }

            if let lastProcessingErrorCode, let lastProcessingErrorMessage {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Last processing issue")
                        .font(.subheadline.weight(.semibold))
                    Text(lastProcessingErrorCode)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                    Text(lastProcessingErrorMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let lastProcessingErrorAt {
                        Text(lastProcessingErrorAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.top, 4)
                .accessibilityIdentifier("draftProcessingErrorCard")
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(statusColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(statusColor.opacity(0.18), lineWidth: 1)
        )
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

    private var statusColor: Color {
        switch processingState {
        case .processing:
            return .blue
        case .failed, .blocked:
            return .red
        case .readyForReview:
            return validationResult.isValid ? .green : .orange
        case .finalized:
            return .green
        case .idle:
            return .secondary
        }
    }
}
