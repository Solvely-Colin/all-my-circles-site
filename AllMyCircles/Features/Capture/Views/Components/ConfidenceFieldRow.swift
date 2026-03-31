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
                Spacer()
                confidenceBadge
            }

            TextField(prompt, text: $text, axis: axis)
                .textInputAutocapitalization(textInputAutocapitalization)
                .keyboardType(keyboardType)
                .textContentType(textContentType)
                .accessibilityIdentifier(accessibilityIdentifier ?? "")
                .fieldBackground()
        }
    }

    @ViewBuilder
    private var confidenceBadge: some View {
        if let confidence {
            let color: Color = confidence >= 0.85 ? .green : confidence >= 0.6 ? .orange : .red
            Text(confidence.formatted(.percent.precision(.fractionLength(0))))
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(color.opacity(0.12), in: Capsule())
        } else {
            Text("Manual")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color(.secondaryLabel))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color(.secondarySystemFill), in: Capsule())
        }
    }
}
