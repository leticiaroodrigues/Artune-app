import SwiftUI

/// Home screen buttons (Play filled; Chapters and Gallery outlined).
struct MenuButton: View {
    let title: String
    let systemImage: String
    var filled = false
    var tilt: Double = -2
    let k: DesignScale
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Theme.body(k(34)))
                .foregroundStyle(filled ? .white : Theme.plum)
                .frame(width: k(300), height: k(112))
                .background {
                    RoundedRectangle(cornerRadius: k(18))
                        .fill(filled ? Theme.plum : .white)
                    RoundedRectangle(cornerRadius: k(18))
                        .stroke(Theme.plum, lineWidth: k(3))
                }
                .rotationEffect(.degrees(tilt))
        }
        .buttonStyle(.plain)
    }
}
