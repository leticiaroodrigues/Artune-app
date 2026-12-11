import SwiftUI

/// Paper note with a clip, used for the intro and closing story.
struct NoteCard: View {
    let text: String
    let k: DesignScale

    var body: some View {
        ZStack {
            Image("note-card")
                .resizable()
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.body(k(28)))
                .foregroundStyle(Color(hex: 0x6E2F4F))
                .multilineTextAlignment(.center)
                .lineSpacing(k(6))
                .minimumScaleFactor(0.6)
                .padding(.horizontal, k(80))
                .padding(.vertical, k(60))
        }
        .frame(width: k(850), height: k(442))
    }
}
