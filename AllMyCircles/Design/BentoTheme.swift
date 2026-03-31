import SwiftUI

// MARK: - Adaptive color helper

private extension Color {
    /// Returns an adaptive Color that switches automatically between light and dark appearance.
    static func adaptive(light: Color, dark: Color) -> Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

// MARK: - Tone

enum BentoTone {
    case neutral
    case accent
    case support
    case warm
    case success
    case warning
    case danger
}

// MARK: - Theme

enum BentoTheme {
    // -----------------------------------------------------------------------
    // MARK: Backgrounds
    // -----------------------------------------------------------------------

    /// Page / screen background.
    static let canvas = Color.adaptive(
        light: Color(red: 245 / 255, green: 243 / 255, blue: 238 / 255),
        dark:  Color(red:  13 / 255, green:  13 / 255, blue:  16 / 255)
    )

    /// Card / surface above canvas.
    static let elevated = Color.adaptive(
        light: Color(red: 255 / 255, green: 252 / 255, blue: 248 / 255),
        dark:  Color(red:  23 / 255, green:  23 / 255, blue:  27 / 255)
    )

    /// Slightly-elevated fill used for hover states, chips, tags.
    static let subtle = Color.adaptive(
        light: Color(red: 236 / 255, green: 232 / 255, blue: 225 / 255),
        dark:  Color(red:  31 / 255, green:  31 / 255, blue:  36 / 255)
    )

    /// Dividers and card strokes.
    static let border = Color.adaptive(
        light: Color(red: 216 / 255, green: 210 / 255, blue: 200 / 255),
        dark:  Color(red:  42 / 255, green:  42 / 255, blue:  48 / 255)
    )

    // -----------------------------------------------------------------------
    // MARK: Typography
    // -----------------------------------------------------------------------

    static let primaryText = Color.adaptive(
        light: Color(red:  17 / 255, green:  21 / 255, blue:  19 / 255),
        dark:  Color(red: 238 / 255, green: 238 / 255, blue: 239 / 255)
    )

    static let secondaryText = Color.adaptive(
        light: Color(red: 102 / 255, green: 112 / 255, blue: 107 / 255),
        dark:  Color(red: 138 / 255, green: 138 / 255, blue: 151 / 255)
    )

    static let tertiaryText = Color.adaptive(
        light: Color(red: 138 / 255, green: 147 / 255, blue: 142 / 255),
        dark:  Color(red:  94 / 255, green:  94 / 255, blue: 106 / 255)
    )

    // -----------------------------------------------------------------------
    // MARK: Accent — deep forest green #1E6A57
    // -----------------------------------------------------------------------

    static let accent = Color.adaptive(
        light: Color(red:  30 / 255, green: 106 / 255, blue:  87 / 255),
        dark:  Color(red:  40 / 255, green: 149 / 255, blue: 122 / 255)   // brightened for dark contrast
    )

    static let accentSoft = Color.adaptive(
        light: Color(red: 220 / 255, green: 238 / 255, blue: 231 / 255),
        dark:  Color(red:  13 / 255, green:  40 / 255, blue:  32 / 255)
    )

    // -----------------------------------------------------------------------
    // MARK: Support — slate blue
    // -----------------------------------------------------------------------

    static let support = Color.adaptive(
        light: Color(red: 107 / 255, green: 124 / 255, blue: 149 / 255),
        dark:  Color(red: 130 / 255, green: 152 / 255, blue: 186 / 255)
    )

    static let supportSoft = Color.adaptive(
        light: Color(red: 226 / 255, green: 232 / 255, blue: 240 / 255),
        dark:  Color(red:  28 / 255, green:  34 / 255, blue:  54 / 255)
    )

    // -----------------------------------------------------------------------
    // MARK: Warm — amber
    // -----------------------------------------------------------------------

    static let warm = Color.adaptive(
        light: Color(red: 169 / 255, green: 120 / 255, blue:  45 / 255),
        dark:  Color(red: 201 / 255, green: 150 / 255, blue:  78 / 255)
    )

    static let warmSoft = Color.adaptive(
        light: Color(red: 243 / 255, green: 231 / 255, blue: 211 / 255),
        dark:  Color(red:  44 / 255, green:  30 / 255, blue:   8 / 255)
    )

    // -----------------------------------------------------------------------
    // MARK: Semantic
    // -----------------------------------------------------------------------

    static let success = Color.adaptive(
        light: Color(red:  46 / 255, green: 125 / 255, blue:  91 / 255),
        dark:  Color(red:  51 / 255, green: 186 / 255, blue: 120 / 255)
    )

    static let warning = Color.adaptive(
        light: Color(red: 179 / 255, green: 122 / 255, blue:  31 / 255),
        dark:  Color(red: 207 / 255, green: 160 / 255, blue:  50 / 255)
    )

    static let danger = Color.adaptive(
        light: Color(red: 180 / 255, green:  80 / 255, blue:  77 / 255),
        dark:  Color(red: 223 / 255, green:  98 / 255, blue:  98 / 255)
    )

    // -----------------------------------------------------------------------
    // MARK: Tone helpers
    // -----------------------------------------------------------------------

    static func toneColor(_ tone: BentoTone) -> Color {
        switch tone {
        case .neutral: return primaryText
        case .accent:  return accent
        case .support: return support
        case .warm:    return warm
        case .success: return success
        case .warning: return warning
        case .danger:  return danger
        }
    }

    static func toneFill(_ tone: BentoTone) -> Color {
        switch tone {
        case .neutral: return subtle
        case .accent:  return accentSoft
        case .support: return supportSoft
        case .warm:    return warmSoft
        case .success: return success.opacity(0.14)
        case .warning: return warning.opacity(0.14)
        case .danger:  return danger.opacity(0.14)
        }
    }

    static func toneStroke(_ tone: BentoTone) -> Color {
        toneColor(tone).opacity(0.18)
    }
}

// MARK: - Components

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

    private var cornerRadius: CGFloat { prominence >= 22 ? 26 : 20 }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content
        }
        .padding(prominence)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(BentoTheme.elevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(BentoTheme.toneStroke(tone), lineWidth: 1)
        )
        .background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(BentoTheme.toneFill(tone))
                .padding(1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 8)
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
            .background(
                BentoTheme.accent.opacity(configuration.isPressed ? 0.9 : 1),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .foregroundStyle(Color.white)
            .shadow(color: BentoTheme.accent.opacity(0.22), radius: 12, x: 0, y: 8)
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
            .background(
                BentoTheme.elevated.opacity(configuration.isPressed ? 0.92 : 1),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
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
