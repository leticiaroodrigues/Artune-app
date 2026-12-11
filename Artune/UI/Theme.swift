import SwiftUI
import UIKit

/// Colors and fonts.
enum Theme {
    static let plum = Color(hex: 0xA26382)          // buttons and titles
    static let plumDisabled = Color(hex: 0xAE96B4)  // disabled button
    static let starPink = Color(hex: 0xF9AED5)      // wand stars

    /// Titles: Alkatra (bundled, OFL license in Resources/Fonts).
    /// Falls back to the system font if it fails to load.
    static func title(_ size: CGFloat) -> Font {
        Font.custom("Alkatra-SemiBold", fixedSize: size)
    }

    /// Body text: Chalkboard SE (system font).
    static func body(_ size: CGFloat) -> Font {
        Font.custom("ChalkboardSE-Regular", fixedSize: size)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
