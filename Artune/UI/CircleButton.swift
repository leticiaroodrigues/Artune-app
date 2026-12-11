import SwiftUI

/// Round top bar button.
struct CircleButton: View {
    let systemImage: String
    let accessibilityLabel: String
    var isEnabled = true
    let k: DesignScale
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(isEnabled ? Theme.plum : Theme.plumDisabled)
                .overlay {
                    Image(systemName: systemImage)
                        .font(.system(size: k(30), weight: .bold))
                        .foregroundStyle(.white)
                }
                .shadow(color: .black.opacity(0.12), radius: k(4), y: k(2))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .frame(width: k(Layout.topButtonSize), height: k(Layout.topButtonSize))
        .contentShape(Circle())
        .accessibilityLabel(accessibilityLabel)
    }
}
