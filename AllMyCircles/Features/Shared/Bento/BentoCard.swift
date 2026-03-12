import SwiftUI

struct BentoCard<Content: View>: View {
    var tone: BentoTheme.StatusTone = .neutral
    var emphasis: Bool = false
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: BentoTheme.Spacing.medium) {
            content
        }
        .padding(emphasis ? BentoTheme.Spacing.xLarge : BentoTheme.Spacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background, in: RoundedRectangle(cornerRadius: emphasis ? BentoTheme.Radius.large : BentoTheme.Radius.medium, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: emphasis ? BentoTheme.Radius.large : BentoTheme.Radius.medium, style: .continuous)
                .stroke(border, lineWidth: 1)
        )
    }

    private var background: some ShapeStyle {
        emphasis ? AnyShapeStyle(LinearGradient(colors: [tone.fill, BentoTheme.Palette.elevated], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyShapeStyle(BentoTheme.Palette.elevated)
    }

    private var border: Color {
        emphasis ? tone.tint.opacity(0.22) : BentoTheme.Palette.border
    }
}

struct BentoSection<Content: View>: View {
    let title: String
    var eyebrow: String? = nil
    @ViewBuilder var content: Content

    var body: some View {
        BentoCard {
            VStack(alignment: .leading, spacing: BentoTheme.Spacing.large) {
                VStack(alignment: .leading, spacing: BentoTheme.Spacing.xSmall) {
                    if let eyebrow {
                        Text(eyebrow.uppercased())
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(BentoTheme.Palette.inkTertiary)
                    }
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(BentoTheme.Palette.inkPrimary)
                }
                content
            }
        }
    }
}

struct BentoConfidenceBadge: View {
    let label: String
    let confidence: BentoTheme.FieldConfidence

    var body: some View {
        Text(label)
            .font(.caption.weight(.semibold))
            .foregroundStyle(confidence.tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(confidence.fill, in: Capsule())
    }
}

struct BentoFieldSurface<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(12)
            .background(BentoTheme.Palette.subtle, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(BentoTheme.Palette.border.opacity(0.7), lineWidth: 1)
            )
    }
}
