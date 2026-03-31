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
    static let canvas = Color(red: 245 / 255, green: 243 / 255, blue: 238 / 255)
    static let elevated = Color(red: 255 / 255, green: 252 / 255, blue: 248 / 255)
    static let subtle = Color(red: 236 / 255, green: 232 / 255, blue: 225 / 255)
    static let border = Color(red: 216 / 255, green: 210 / 255, blue: 200 / 255)
    static let primaryText = Color(red: 17 / 255, green: 21 / 255, blue: 19 / 255)
    static let secondaryText = Color(red: 102 / 255, green: 112 / 255, blue: 107 / 255)
    static let tertiaryText = Color(red: 138 / 255, green: 147 / 255, blue: 142 / 255)

    static let accent = Color(red: 30 / 255, green: 106 / 255, blue: 87 / 255)
    static let accentSoft = Color(red: 220 / 255, green: 238 / 255, blue: 231 / 255)
    static let support = Color(red: 107 / 255, green: 124 / 255, blue: 149 / 255)
    static let supportSoft = Color(red: 226 / 255, green: 232 / 255, blue: 240 / 255)
    static let warm = Color(red: 169 / 255, green: 120 / 255, blue: 45 / 255)
    static let warmSoft = Color(red: 243 / 255, green: 231 / 255, blue: 211 / 255)
    static let success = Color(red: 46 / 255, green: 125 / 255, blue: 91 / 255)
    static let warning = Color(red: 179 / 255, green: 122 / 255, blue: 31 / 255)
    static let danger = Color(red: 180 / 255, green: 80 / 255, blue: 77 / 255)

    static func toneColor(_ tone: BentoTone) -> Color {
        switch tone {
        case .neutral: return primaryText
        case .accent: return accent
        case .support: return support
        case .warm: return warm
        case .success: return success
        case .warning: return warning
        case .danger: return danger
        }
    }

    static func toneFill(_ tone: BentoTone) -> Color {
        switch tone {
        case .neutral: return subtle
        case .accent: return accentSoft
        case .support: return supportSoft
        case .warm: return warmSoft
        case .success: return success.opacity(0.14)
        case .warning: return warning.opacity(0.14)
        case .danger: return danger.opacity(0.14)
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
                .foregroundStyle(BentoTheme.primaryText)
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
            .background(BentoTheme.accent.opacity(configuration.isPressed ? 0.9 : 1), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .foregroundStyle(Color.white)
            .shadow(color: BentoTheme.accent.opacity(0.18), radius: 12, x: 0, y: 8)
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
