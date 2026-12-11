import SwiftUI

/// Dotted blue background for chapters.
struct BlueBackground: View {
    var body: some View {
        Image("background").resizable().scaledToFill()
    }
}

/// Dotted light background for menu screens.
struct PaperBackground: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0xFDFAFB)))
            // All dots in a single path: one fill call.
            let spacing: CGFloat = 18
            var dots = Path()
            var y: CGFloat = spacing / 2
            while y < size.height {
                var x: CGFloat = spacing / 2
                while x < size.width {
                    dots.addEllipse(in: CGRect(x: x - 2, y: y - 2, width: 4, height: 4))
                    x += spacing
                }
                y += spacing
            }
            context.fill(dots, with: .color(Color(hex: 0xF0E6EC)))
        }
    }
}
