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
        VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                Spacer()
                confidenceBadge
            }

            BentoFieldSurface {
                TextField(prompt, text: $text, axis: axis)
                    .textInputAutocapitalization(textInputAutocapitalization)
                    .keyboardType(keyboardType)
                    .textContentType(textContentType)
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                    .accessibilityIdentifier(accessibilityIdentifier ?? "")
            }
        }
    }

    @ViewBuilder
    private var confidenceBadge: some View {
        if let confidence {
            BentoConfidenceBadge(
                label: confidence.formatted(.percent.precision(.fractionLength(0))),
                confidence: confidenceTone
            )
        } else {
            BentoConfidenceBadge(label: "Manual", confidence: .manual)
        }
    }

    private var confidenceTone: BentoTheme.FieldConfidence {
        guard let confidence else { return .manual }
        switch confidence {
        case 0.85...:
            return .strong
        case 0.6..<0.85:
            return .medium
        default:
            return .tentative
        }
    }
}
