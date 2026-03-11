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
        VStack(alignment: .leading, spacing: 8) {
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
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(uiColor: .secondarySystemBackground))
                )
        }
    }

    @ViewBuilder
    private var confidenceBadge: some View {
        if let confidence {
            Text(confidence.formatted(.percent.precision(.fractionLength(0))))
                .font(.caption.weight(.medium))
                .foregroundStyle(confidenceColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(confidenceColor.opacity(0.12), in: Capsule())
        } else {
            Text("Manual")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.secondary.opacity(0.08), in: Capsule())
        }
    }

    private var confidenceColor: Color {
        guard let confidence else { return .secondary }
        switch confidence {
        case 0.85...:
            return .green
        case 0.6..<0.85:
            return .orange
        default:
            return .red
        }
    }
}
