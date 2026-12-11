import SwiftUI

/// Root navigation.
/// Play flow: intro, chapter 1, chapter 2, closing notes, gallery.
/// 
struct AppRootView: View {
    private enum Screen: Equatable {
        case home
        case chapters
        case about
        case gallery
        case intro
        case phase(Int)
        case finale
    }

    @State private var screen: Screen = .home
    /// "Chapters" is shown after chapter 1 is completed.
    @AppStorage("chaptersUnlocked") private var chaptersUnlocked = false

    var body: some View {
        ZStack {
            switch screen {
            case .home:
                HomeView(showsChapters: chaptersUnlocked,
                         onPlay: { go(to: .intro) },
                         onChapters: { go(to: .chapters) },
                         onGallery: { go(to: .gallery) },
                         onAbout: { go(to: .about) })
            case .chapters:
                ChaptersView(onBack: { go(to: .home) }, onStart: { go(to: .phase($0)) })
            case .about:
                AboutView(onBack: { go(to: .home) })
            case .gallery:
                GalleryView(onBack: { go(to: .home) })
            case .intro:
                StoryNotesView(notes: StoryText.intro) { go(to: .phase(1)) }
            case .phase(let number):
                if let config = PhaseConfig.number(number) {
                    DrawingPhaseView(config: config, onHome: { go(to: .home) }) {
                        if number == 1 { chaptersUnlocked = true }
                        // Next chapter, or the closing notes after the last one.
                        go(to: PhaseConfig.number(number + 1) != nil ? .phase(number + 1) : .finale)
                    }
                    .id(number) // new chapter = fresh canvas
                }
            case .finale:
                StoryNotesView(notes: StoryText.finale) { go(to: .gallery) }
            }
        }
        .transition(.opacity)
    }

    private func go(to newScreen: Screen) {
        withAnimation(.easeInOut(duration: 0.6)) {
            screen = newScreen
        }
    }
}
