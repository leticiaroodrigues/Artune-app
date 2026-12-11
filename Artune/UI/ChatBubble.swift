import SwiftUI

/// Speech bubble with a continue arrow on the right.
struct ChatBubble: View {
    let text: String
    let buttonLabel: String
    let k: DesignScale
    let action: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            Image("chat-bubble")
                .resizable()
                .frame(width: k(Layout.chatBubble.width), height: k(Layout.chatBubble.height))
                .accessibilityHidden(true)

            Text(text)
                .font(Theme.body(k(26)))
                .foregroundStyle(Theme.plum)
                .lineSpacing(k(4))
                .minimumScaleFactor(0.6)
                .frame(width: k(960), height: k(150), alignment: .leading)
                .offset(x: k(50), y: k(24))

            // Hit area over the arrow drawn in the image.
            Button(action: action) {
                Color.clear
                    .frame(width: k(140), height: k(140))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .offset(x: k(1099 - 70), y: k(99 - 70))
            .accessibilityLabel(buttonLabel)
        }
        .frame(width: k(Layout.chatBubble.width), height: k(Layout.chatBubble.height), alignment: .topLeading)
    }
}
