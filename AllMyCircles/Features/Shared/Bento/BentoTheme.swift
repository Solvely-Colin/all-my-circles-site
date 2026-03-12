import SwiftUI

enum BentoTheme {
    enum Palette {
        static let canvas = Color(light: 0xF5F3EE, dark: 0x0E1211)
        static let elevated = Color(light: 0xFFFCF8, dark: 0x141A18)
        static let subtle = Color(light: 0xECE8E1, dark: 0x1B2320)
        static let border = Color(light: 0xD8D2C8, dark: 0x28312D)
        static let inkPrimary = Color(light: 0x111513, dark: 0xF4F6F4)
        static let inkSecondary = Color(light: 0x66706B, dark: 0xA4B0AA)
        static let inkTertiary = Color(light: 0x8A938E, dark: 0x7C8782)
        static let evergreen = Color(light: 0x1E6A57, dark: 0x58B597)
        static let evergreenSoft = Color(light: 0xDCEEE7, dark: 0x16352C)
        static let support = Color(light: 0x6B7C95, dark: 0x91A9C9)
        static let supportSoft = Color(light: 0xE2E8F0, dark: 0x202B38)
        static let warm = Color(light: 0xA9782D, dark: 0xD1A15A)
        static let warmSoft = Color(light: 0xF3E7D3, dark: 0x332717)
        static let success = Color(light: 0x2E7D5B, dark: 0x62C49E)
        static let warning = Color(light: 0xB37A1F, dark: 0xD8A34F)
        static let danger = Color(light: 0xB4504D, dark: 0xD97A77)
    }

    enum Spacing {
        static let xSmall: CGFloat = 6
        static let small: CGFloat = 10
        static let medium: CGFloat = 14
        static let large: CGFloat = 18
        static let xLarge: CGFloat = 24
    }

    enum Radius {
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
    }

    enum FieldConfidence {
        case manual
        case strong
        case medium
        case tentative

        var tint: Color {
            switch self {
            case .manual: return Palette.inkSecondary
            case .strong: return Palette.success
            case .medium: return Palette.warm
            case .tentative: return Palette.danger
            }
        }

        var fill: Color {
            switch self {
            case .manual: return Palette.subtle
            case .strong: return Palette.evergreenSoft
            case .medium: return Palette.warmSoft
            case .tentative: return Palette.danger.opacity(0.14)
            }
        }
    }

    enum StatusTone {
        case neutral
        case active
        case success
        case warning
        case danger

        var tint: Color {
            switch self {
            case .neutral: return Palette.inkSecondary
            case .active: return Palette.support
            case .success: return Palette.success
            case .warning: return Palette.warning
            case .danger: return Palette.danger
            }
        }

        var fill: Color {
            switch self {
            case .neutral: return Palette.subtle
            case .active: return Palette.supportSoft
            case .success: return Palette.evergreenSoft
            case .warning: return Palette.warmSoft
            case .danger: return Palette.danger.opacity(0.12)
            }
        }
    }
}

extension Color {
    fileprivate init(light: UInt32, dark: UInt32) {
        self.init(UIColor { traitCollection in
            let value = traitCollection.userInterfaceStyle == .dark ? dark : light
            return UIColor(rgb: value)
        })
    }
}

private extension UIColor {
    convenience init(rgb: UInt32) {
        let red = CGFloat((rgb >> 16) & 0xFF) / 255
        let green = CGFloat((rgb >> 8) & 0xFF) / 255
        let blue = CGFloat(rgb & 0xFF) / 255
        self.init(red: red, green: green, blue: blue, alpha: 1)
    }
}
