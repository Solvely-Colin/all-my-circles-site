import SwiftUI

struct ConfidenceFieldRow: View {
    let title: String
    @Binding var text: String
    let confidence: Double?
    var prompt: String
    var keyboardType: UIKeyboardType = .default
    var textInputAutocapitalization: TextInputAutocapitalization = .words
    var textContentType: UITextContentType? = nil
    var axis: Axis = .horizontal
    var accessibilityIdentifier: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
                Spacer()
                confidenceBadge
            }

            TextField(prompt, text: $text, axis: axis)
                .textInputAutocapitalization(textInputAutocapitalization)
                .keyboardType(keyboardType)
                .textContentType(textContentType)
                .foregroundStyle(BentoTheme.primaryText)
                .accessibilityIdentifier(accessibilityIdentifier ?? "")
                .bentoFieldBackground(tone: confidenceTone)
        }
    }

    @ViewBuilder
    private var confidenceBadge: some View {
        if let confidence {
            BentoPill(
                text: confidence.formatted(.percent.precision(.fractionLength(0))),
                tone: confidenceTone
            )
        } else {
            BentoPill(text: "Manual", tone: .support)
        }
    }

    private var confidenceTone: BentoTone {
        guard let confidence else { return .support }
        switch confidence {
        case 0.85...:
            return .success
        case 0.6..<0.85:
            return .warning
        default:
            return .danger
        }
    }
}
