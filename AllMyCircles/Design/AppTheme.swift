import SwiftUI

enum AppTheme {
    /// Brand accent — deep evergreen, adaptive for dark mode.
    static let accent: Color = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 88 / 255, green: 181 / 255, blue: 151 / 255, alpha: 1)  // #58B597
            : UIColor(red: 30 / 255, green: 106 / 255, blue: 87 / 255, alpha: 1)   // #1E6A57
    })
}
