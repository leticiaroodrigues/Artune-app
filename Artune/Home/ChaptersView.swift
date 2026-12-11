import SwiftUI

/// Chapter picker. Tapping a chapter shows its wand
/// and starts it shortly after.
struct ChaptersView: View {
    let onBack: () -> Void
    let onStart: (Int) -> Void

    private struct Chapter: Identifiable {
        let id: Int
        let title: String
        let symbol: String
        let wand: String
        var isAvailable: Bool { PhaseConfig.number(id) != nil }
    }

    private let chapters = [
        Chapter(id: 1, title: "The Shape of a Feeling", symbol: "square.on.circle", wand: "wand"),
        Chapter(id: 2, title: "Every Color Has a Voice", symbol: "music.quarternote.3", wand: "wand-salmon"),
        Chapter(id: 3, title: "Art Has No Borders", symbol: "hand.tap", wand: "wand-green")
    ]

    @State private var selected: Int?
    @State private var startTask: Task<Void, Never>?

    var body: some View {
        DesignCanvas {
            PaperBackground()
        } content: { k in
            CircleButton(systemImage: "chevron.left", accessibilityLabel: "Back", k: k) {
                startTask?.cancel()
                onBack()
            }
            .position(x: k(Layout.backButtonCenter.x), y: k(Layout.backButtonCenter.y))

            Text("Chapters")
                .font(Theme.title(k(36)))
                .foregroundStyle(Theme.plum)
                .position(x: k(690), y: k(105))
                .accessibilityAddTraits(.isHeader)

            if let selected, let chapter = chapters.first(where: { $0.id == selected }) {
                Image(chapter.wand)
                    .resizable()
                    .frame(width: k(490), height: k(2078))
                    .position(x: k(140 + 245), y: k(205 + 1039))
                    .id(chapter.id)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .accessibilityHidden(true)
            } else {
                Text("Choose a chapter\nto play")
                    .font(Theme.body(k(28)))
                    .foregroundStyle(Theme.plum)
                    .multilineTextAlignment(.center)
                    .position(x: k(300), y: k(420))
                    .transition(.opacity)
            }

            ForEach(Array(chapters.enumerated()), id: \.element.id) { index, chapter in
                Button { choose(chapter) } label: {
                    card(chapter, isSelected: selected == chapter.id, k: k)
                }
                .buttonStyle(.plain)
                .rotationEffect(.degrees(index == 1 ? 1 : -1))
                .place(CGRect(x: 687, y: 220 + CGFloat(index) * 250, width: 560, height: 177), k)
                .accessibilityLabel("Chapter \(chapter.id): \(chapter.title)")
                .accessibilityHint(chapter.isAvailable ? "Starts this chapter" : "Coming soon")
            }
        }
        .animation(.spring(duration: 0.6), value: selected)
        .onDisappear { startTask?.cancel() }
    }

    private func card(_ chapter: Chapter, isSelected: Bool, k: DesignScale) -> some View {
        HStack(spacing: k(24)) {
            Image(systemName: chapter.symbol)
                .font(.system(size: k(46)))
                .frame(width: k(70))
            VStack(alignment: .leading, spacing: k(8)) {
                Text("Chapter \(chapter.id)")
                    .font(Theme.title(k(34)))
                Text(chapter.isAvailable ? chapter.title : "\(chapter.title) · Coming soon")
                    .font(Theme.body(k(25)))
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(isSelected ? .white : Theme.plum)
        .padding(.horizontal, k(28))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: k(18)).fill(isSelected ? Theme.plum : .white)
            RoundedRectangle(cornerRadius: k(18)).stroke(Theme.plum, lineWidth: k(3))
        }
    }

    /// Shows the chapter's wand, then starts it after a short delay.
    private func choose(_ chapter: Chapter) {
        selected = chapter.id
        startTask?.cancel()
        guard chapter.isAvailable else { return }
        startTask = Task {
            try? await Task.sleep(for: .seconds(1.2))
            guard !Task.isCancelled else { return }
            onStart(chapter.id)
        }
    }
}
