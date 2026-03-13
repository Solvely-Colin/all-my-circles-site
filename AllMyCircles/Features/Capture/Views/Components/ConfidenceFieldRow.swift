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
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
        VStack(alignment: .leading, spacing: BentoTheme.Spacing.small) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
=======
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
>>>>>>> gsd/M002/S04
=======
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
>>>>>>> gsd/M002/S04
=======
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
>>>>>>> gsd/M002/S04
=======
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BentoTheme.primaryText)
>>>>>>> gsd/M002/S04
                Spacer()
                confidenceBadge
            }

<<<<<<< HEAD
            BentoFieldSurface {
                TextField(prompt, text: $text, axis: axis)
                    .textInputAutocapitalization(textInputAutocapitalization)
                    .keyboardType(keyboardType)
                    .textContentType(textContentType)
                    .foregroundStyle(BentoTheme.Palette.inkPrimary)
                    .accessibilityIdentifier(accessibilityIdentifier ?? "")
            }
=======
            TextField(prompt, text: $text, axis: axis)
                .textInputAutocapitalization(textInputAutocapitalization)
                .keyboardType(keyboardType)
                .textContentType(textContentType)
                .foregroundStyle(BentoTheme.primaryText)
                .accessibilityIdentifier(accessibilityIdentifier ?? "")
                .bentoFieldBackground(tone: confidenceTone)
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
    }

    @ViewBuilder
    private var confidenceBadge: some View {
        if let confidence {
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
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
=======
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
>>>>>>> gsd/M002/S04
=======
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
>>>>>>> gsd/M002/S04
=======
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
>>>>>>> gsd/M002/S04
=======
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
>>>>>>> gsd/M002/S04
        }
    }
}
