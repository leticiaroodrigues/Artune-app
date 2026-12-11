import SwiftUI

/// Sequence of story notes on the blue background.
struct StoryNotesView: View {
    let notes: [String]
    let onFinish: () -> Void

    @State private var index = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        DesignCanvas {
            BlueBackground()
        } content: { k in
            NoteCard(text: notes[index], k: k)
                .rotationEffect(.degrees(index.isMultiple(of: 2) ? -2.5 : 0))
                .position(x: k(683), y: k(512))
                .id(index)
                .transition(reduceMotion ? .opacity : .asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)))
                .accessibilityElement(children: .combine)

            CircleButton(systemImage: "chevron.right",
                         accessibilityLabel: index + 1 < notes.count ? "Next" : "Continue",
                         k: k) {
                next()
            }
            .position(x: k(Layout.rightButtonCenter.x), y: k(Layout.rightButtonCenter.y))
        }
        .animation(.spring(duration: 0.5), value: index)
    }

    private func next() {
        if index + 1 < notes.count {
            index += 1
        } else {
            onFinish()
        }
    }
}
