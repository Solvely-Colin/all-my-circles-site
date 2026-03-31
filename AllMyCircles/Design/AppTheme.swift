import SwiftUI

// MARK: - App Theme

enum AppTheme {
    /// Brand accent — deep forest green, adaptive for dark mode.
    static let accent: Color = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 88 / 255, green: 181 / 255, blue: 151 / 255, alpha: 1)
            : UIColor(red: 30 / 255, green: 106 / 255, blue: 87 / 255, alpha: 1)
    })
}

// MARK: - View modifiers

extension View {
    /// Native-style inset field background for text inputs in non-Form contexts (e.g. wizard steps).
    func fieldBackground() -> some View {
        padding(14)
            .background(
                Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
    }
}
