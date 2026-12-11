import SwiftUI

/// Home screen: logo, Play, Chapters, Gallery and the About me polaroid.
struct HomeView: View {
    let showsChapters: Bool
    let onPlay: () -> Void
    let onChapters: () -> Void
    let onGallery: () -> Void
    let onAbout: () -> Void

    var body: some View {
        DesignCanvas {
            PaperBackground()
        } content: { k in
            Image("notebook-cover")
                .resizable()
                .place(CGRect(x: 545, y: 115, width: 831, height: 893), k)
                .accessibilityHidden(true)

            Button(action: onAbout) {
                Image("polaroid-about").resizable()
            }
            .buttonStyle(.plain)
            .place(CGRect(x: 1048, y: 505, width: 318, height: 302), k)
            .accessibilityLabel("About me")

            Image("wand")
                .resizable()
                .frame(width: k(210), height: k(890))
                .rotationEffect(.degrees(-22), anchor: .top)
                .position(x: k(587), y: k(333 + 445))
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            Image("logo")
                .resizable()
                .place(CGRect(x: 40, y: 130, width: 447, height: 221), k)
                .accessibilityLabel("Artune, Colors Within")
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: k(52)) {
                MenuButton(title: "Play", systemImage: "play.fill", filled: true, k: k, action: onPlay)
                if showsChapters {
                    MenuButton(title: "Chapters", systemImage: "star.fill", tilt: 2, k: k, action: onChapters)
                }
                MenuButton(title: "Gallery", systemImage: "photo", tilt: -1, k: k, action: onGallery)
            }
            .frame(width: k(340))
            .position(x: k(275), y: k(showsChapters ? 640 : 560))
        }
    }
}
