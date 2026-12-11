import SwiftUI
import UIKit

/// An ink color and the instrument it plays.
struct InkSwatch: Identifiable {
    let id: String
    /// Ink color.
    let uiColor: UIColor
    /// Lighter color used in the palette.
    let paletteUIColor: UIColor
    let instrument: Instrument
    /// Transposition in semitones (12 = one octave up).
    let octaveShift: Int
    /// Icon asset name (chapter 2 only).
    var iconName: String? = nil

    var color: Color { Color(uiColor: uiColor) }
    var paletteColor: Color { Color(uiColor: paletteUIColor) }
}

extension InkSwatch {
    /// Finds the swatch a stroke came from by its ink color.
    static func index(of color: UIColor, in swatches: [InkSwatch]) -> Int {
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        guard color.getRed(&r1, green: &g1, blue: &b1, alpha: &a1) else { return 0 }
        var best = 0
        var bestDistance = CGFloat.greatestFiniteMagnitude
        for (index, swatch) in swatches.enumerated() {
            var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
            swatch.uiColor.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
            let distance = pow(r1 - r2, 2) + pow(g1 - g2, 2) + pow(b1 - b2, 2)
            if distance < bestDistance {
                bestDistance = distance
                best = index
            }
        }
        return best
    }
}
