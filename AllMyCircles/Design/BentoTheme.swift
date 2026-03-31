import SwiftUI

enum BentoTone {
    case neutral
    case accent
    case support
    case warm
    case success
    case warning
    case danger
}

enum BentoTheme {
    // Backgrounds — system grouped surfaces (light/dark adaptive)
    static let canvas = Color(.systemGroupedBackground)
    static let elevated = Color(.secondarySystemGroupedBackground)
    static let subtle = Color(.tertiarySystemGroupedBackground)
    static let border = Color(.separator)

    // Text — system semantic colors
    static let primaryText = Color(.label)
    static let secondaryText = Color(.secondaryLabel)
    static let tertiaryText = Color(.tertiaryLabel)

    // Semantic colors
    static let accent = Color.accentColor
    static let accentSoft = Color.accentColor.opacity(0.1)
    static let support = Color(.secondaryLabel)
    static let supportSoft = Color(.systemBlue).opacity(0.08)
    static let warm = Color.orange
    static let warmSoft = Color.orange.opacity(0.1)
    static let success = Color.green
    static let warning = Color.orange
    static let danger = Color.red

    static func toneColor(_ tone: BentoTone) -> Color {
        switch tone {
        case .neutral: return Color(.label)
        case .accent: return .accentColor
        case .support: return Color(.secondaryLabel)
        case .warm: return .orange
        case .success: return .green
        case .warning: return .orange
        case .danger: return .red
        }
    }

    static func toneFill(_ tone: BentoTone) -> Color {
        switch tone {
        case .neutral: return Color(.tertiarySystemGroupedBackground)
        case .accent: return Color.accentColor.opacity(0.08)
        case .support: return Color(.systemBlue).opacity(0.06)
        case .warm: return Color.orange.opacity(0.1)
        case .success: return Color.green.opacity(0.1)
        case .warning: return Color.orange.opacity(0.1)
        case .danger: return Color.red.opacity(0.1)
        }
    }

    static func toneStroke(_ tone: BentoTone) -> Color {
        toneColor(tone).opacity(0.18)
    }
}

struct BentoCard<Content: View>: View {
    let tone: BentoTone
    var prominence: CGFloat = 20
    let content: Content

    init(
        tone: BentoTone = .neutral,
        prominence: CGFloat = 20,
        @ViewBuilder content: () -> Content
    ) {
        self.tone = tone
        self.prominence = prominence
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content
        }
        .padding(prominence)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: prominence >= 22 ? 26 : 20, style: .continuous)
                .fill(BentoTheme.elevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: prominence >= 22 ? 26 : 20, style: .continuous)
                .stroke(BentoTheme.toneStroke(tone), lineWidth: 1)
        )
        .background(
            RoundedRectangle(cornerRadius: prominence >= 22 ? 26 : 20, style: .continuous)
                .fill(BentoTheme.toneFill(tone))
                .padding(1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 14, x: 0, y: 8)
        .accessibilityElement(children: .contain)
    }
}

struct BentoPill: View {
    let text: String
    var tone: BentoTone = .neutral

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(BentoTheme.toneColor(tone))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(BentoTheme.toneFill(tone), in: Capsule())
            .overlay(
                Capsule()
                    .stroke(BentoTheme.toneStroke(tone), lineWidth: 1)
            )
    }
}

struct BentoSectionHeader: View {
    let eyebrow: String?
    let title: String
    let detail: String?

    init(eyebrow: String? = nil, title: String, detail: String? = nil) {
        self.eyebrow = eyebrow
        self.title = title
        self.detail = detail
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let eyebrow, eyebrow.isEmpty == false {
                Text(eyebrow.uppercased())
                    .font(.caption.weight(.semibold))
                    .tracking(1.1)
                    .foregroundStyle(BentoTheme.secondaryText)
            }
            Text(title)
                .font(.title3.weight(.semibold))
            if let detail, detail.isEmpty == false {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(BentoTheme.secondaryText)
            }
        }
    }
}

struct BentoPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(.tint.opacity(configuration.isPressed ? 0.9 : 1), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .foregroundStyle(Color.white)
            .shadow(color: Color.accentColor.opacity(0.18), radius: 12, x: 0, y: 8)
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
    }
}

struct BentoSecondaryButtonStyle: ButtonStyle {
    var tone: BentoTone = .neutral

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(BentoTheme.elevated.opacity(configuration.isPressed ? 0.92 : 1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(BentoTheme.toneStroke(tone), lineWidth: 1)
            )
            .foregroundStyle(BentoTheme.primaryText)
    }
}

struct BentoFieldBackground: ViewModifier {
    var tone: BentoTone = .neutral

    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(BentoTheme.elevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(BentoTheme.toneStroke(tone), lineWidth: 1)
            )
    }
}

extension View {
    func bentoFieldBackground(tone: BentoTone = .neutral) -> some View {
        modifier(BentoFieldBackground(tone: tone))
    }

    func bentoScreenBackground() -> some View {
        background(BentoTheme.canvas.ignoresSafeArea())
    }
}
