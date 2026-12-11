import SwiftUI

/// "My Art's Gallery": every saved artwork in a colored frame.
/// Tapping an artwork opens it full size and plays its melody.
struct GalleryView: View {
    let onBack: () -> Void

    @State private var store = ArtworkStore.shared
    @State private var selected: Artwork?
    @State private var isPlaying = false
    @State private var playTask: Task<Void, Never>?

    var body: some View {
        DesignCanvas {
            PaperBackground()
        } content: { k in
            CircleButton(systemImage: "chevron.left", accessibilityLabel: "Back", k: k) {
                stopMusic()
                onBack()
            }
            .position(x: k(Layout.backButtonCenter.x), y: k(Layout.backButtonCenter.y))

            Text("My Art's Gallery")
                .font(Theme.title(k(38)))
                .foregroundStyle(Theme.plum)
                .position(x: k(683), y: k(110))
                .accessibilityAddTraits(.isHeader)

            grid(k)
                .place(CGRect(x: 40, y: 190, width: 1286, height: 834), k)
        }
        .overlay {
            if let selected {
                DesignCanvas {
                    Color.clear
                } content: { k in
                    detail(selected, k)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: selected?.id)
        .onDisappear { stopMusic() }
    }

    private func frameName(for artwork: Artwork) -> String {
        let index = store.artworks.firstIndex { $0.id == artwork.id } ?? 0
        return "frame-\(index % 5 + 1)"
    }

    @ViewBuilder
    private func grid(_ k: DesignScale) -> some View {
        if store.artworks.isEmpty {
            VStack(spacing: k(16)) {
                Image(systemName: "scribble.variable")
                    .font(.system(size: k(60)))
                Text("Your drawings will live here.\nFinish a chapter to save your first one!")
                    .font(Theme.body(k(26)))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(Theme.plum.opacity(0.8))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, k(160))
        } else {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(k(404)), spacing: k(24)), count: 3), spacing: k(20)) {
                    ForEach(store.artworks) { artwork in
                        framed(artwork, width: k(404), height: k(328), k: k)
                            .contentShape(Rectangle())
                            .onTapGesture { open(artwork) }
                            .contextMenu {
                                Button(role: .destructive) { store.delete(artwork) } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .accessibilityElement()
                            .accessibilityAddTraits(.isButton)
                            .accessibilityAction { open(artwork) }
                            .accessibilityLabel("Drawing from chapter \(artwork.phase), \(artwork.date.formatted(date: .long, time: .omitted))")
                            .accessibilityHint("Opens the drawing and plays its music")
                    }
                }
                .padding(.bottom, k(40))
            }
            .scrollIndicators(.hidden)
        }
    }

    /// Artwork inside its frame.
    private func framed(_ artwork: Artwork, width: CGFloat, height: CGFloat, k: DesignScale) -> some View {
        ZStack {
            Image(frameName(for: artwork)).resizable()
            if let image = store.image(for: artwork) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                // Inner area of the frame asset (818 x 664), with a small margin.
                .padding(.leading, width * 75 / 818)
                .padding(.trailing, width * 78 / 818)
                .padding(.top, height * 175 / 664)
                .padding(.bottom, height * 78 / 664)
                .transition(.opacity)
            }
        }
        .frame(width: width, height: height)
    }

    private func detail(_ artwork: Artwork, _ k: DesignScale) -> some View {
        ZStack(alignment: .topLeading) {
            // Tap anywhere to close.
            Color.black.opacity(0.45)
                .frame(width: k(3000), height: k(3000))
                .position(x: k(683), y: k(512))
                .contentShape(Rectangle())
                .onTapGesture { close() }
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel("Close")

            Text(artwork.date.formatted(date: .long, time: .omitted))
                .font(Theme.title(k(32)))
                .foregroundStyle(.white)
                .position(x: k(683), y: k(165))

            framed(artwork, width: k(1027), height: k(707), k: k)
                .shadow(color: .black.opacity(0.25), radius: k(16))
                .position(x: k(213 + 513), y: k(190 + 353))
                .allowsHitTesting(false)
                .accessibilityLabel("Your drawing")

            VStack(spacing: k(22)) {
                CircleButton(systemImage: isPlaying ? "pause.fill" : "play.fill",
                             accessibilityLabel: isPlaying ? "Pause music" : "Play music", k: k) {
                    if isPlaying { pauseOrResume() } else if Synth.shared.currentTime != nil { pauseOrResume() } else { play(artwork) }
                }
                CircleButton(systemImage: "arrow.counterclockwise", accessibilityLabel: "Play from the start", k: k) {
                    play(artwork)
                }
            }
            .frame(width: k(110), height: k(220))
            .background(Capsule().fill(.white))
            .position(x: k(69 + 55), y: k(367 + 140))

            Text("Tap anywhere to close")
                .font(Theme.body(k(24)))
                .foregroundStyle(.white)
                .position(x: k(683), y: k(985))
                .allowsHitTesting(false)
        }
        .frame(width: k(Layout.screen.width), height: k(Layout.screen.height), alignment: .topLeading)
    }

    private func open(_ artwork: Artwork) {
        selected = artwork
        play(artwork)
    }

    private func play(_ artwork: Artwork) {
        stopMusic()
        guard let config = PhaseConfig.number(artwork.phase) else { return }
        let melody = MelodyMapper.makeMelody(from: artwork.drawing, canvasSize: artwork.canvasSize, swatches: config.swatches)
        isPlaying = true
        playTask = Task {
            let audio = await Task.detached(priority: .userInitiated) { Synth.render(melody) }.value
            guard !Task.isCancelled else { return }
            Synth.shared.play(audio)
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                if let time = Synth.shared.currentTime, time >= melody.sweepDuration + 1.5 { break }
            }
            guard !Task.isCancelled else { return }
            Synth.shared.stop()
            isPlaying = false
        }
    }

    private func pauseOrResume() {
        if isPlaying {
            Synth.shared.pause()
            isPlaying = false
        } else {
            Synth.shared.resume()
            isPlaying = true
        }
    }

    private func stopMusic() {
        playTask?.cancel()
        Synth.shared.stop()
        isPlaying = false
    }

    private func close() {
        stopMusic()
        selected = nil
    }
}
