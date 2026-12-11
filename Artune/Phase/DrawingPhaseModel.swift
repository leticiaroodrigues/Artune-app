import SwiftUI
import PencilKit
import Observation

/// Steps of a chapter, in order.
enum PhaseStep: Equatable {
    case intro           // speech bubble before drawing
    case prompt          // drawing
    case shaped(Int)     // speech bubbles after drawing, one at a time
    case playing         // wand sweeps the drawing while the music plays
    case finished        // music ended; the arrow leads to the closing message
    case ending          // closing speech bubble
}

@MainActor
@Observable
final class DrawingPhaseModel {
    let config: PhaseConfig

    var step: PhaseStep = .intro
    var drawing = PKDrawing()
    var tool: DrawingTool = .pencil
    /// Drawing is locked until the pencil is picked up.
    var pencilPicked = false
    /// Color of the next stroke (index into `config.swatches`).
    var swatchIndex = 0
    var isPaused = false

    private(set) var melody: Melody?

    let synth = Synth.shared
    @ObservationIgnored private var renderTask: Task<Synth.RenderedAudio, Never>?
    @ObservationIgnored private var playTask: Task<Void, Never>?

    init(config: PhaseConfig) {
        self.config = config
    }

    var hasDrawing: Bool { !drawing.strokes.isEmpty }

    /// Requires at least one non-empty stroke.
    var canFinish: Bool {
        drawing.strokes.contains { $0.path.count > 0 } && !drawing.bounds.isEmpty
    }

    var currentSwatch: InkSwatch { config.swatches[swatchIndex] }

    /// Seconds since the music started (nil before it starts).
    var playbackTime: Double? { synth.currentTime }

    var isShowingDialog: Bool {
        switch step {
        case .intro, .shaped, .ending: true
        default: false
        }
    }

    // MARK: - Drawing

    func startDrawing() {
        step = .prompt
    }

    func pickPencil() {
        pencilPicked = true
        tool = .pencil
    }

    func selectTool(_ newTool: DrawingTool) {
        if !pencilPicked { pickPencil() }
        tool = newTool
    }

    func toggleTool() {
        guard pencilPicked else { return }
        tool = tool.toggled
    }

    /// Chapter 1: after each stroke, pick one of the pair's colors at random.
    func strokeEnded() {
        guard tool == .pencil, config.paletteStyle == .cyclingPairs else { return }
        let pair = swatchIndex / 2
        swatchIndex = pair * 2 + Int.random(in: 0...1)
    }

    /// Chapter 1: choose a color pair. No sound until the end.
    func selectPair(_ pair: Int) {
        swatchIndex = pair * 2 + Int.random(in: 0...1)
        selectTool(.pencil)
    }

    /// Chapter 2: choose an instrument and play a short preview.
    func selectSwatch(_ index: Int) {
        swatchIndex = index
        selectTool(.pencil)
        let swatch = config.swatches[index]
        synth.playPreview(of: swatch.instrument, octaveShift: swatch.octaveShift)
    }

    // MARK: - Music

    /// Saves the artwork, builds the melody and starts rendering the audio.
    func finishDrawing(canvasSize: CGSize) {
        guard canFinish else { return }
        let melody = MelodyMapper.makeMelody(from: drawing, canvasSize: canvasSize, swatches: config.swatches)
        self.melody = melody
        ArtworkStore.shared.save(drawing: drawing, phase: config.number, canvasSize: canvasSize)
        renderTask = Task.detached(priority: .userInitiated) {
            Synth.render(melody)
        }
        step = config.shapedTexts.isEmpty ? .playing : .shaped(0)
        if step == .playing { listen() }
    }

    /// Advances to the next bubble, or starts the music.
    func nextShapedText() {
        guard case .shaped(let index) = step else { return }
        if index + 1 < config.shapedTexts.count {
            step = .shaped(index + 1)
        } else {
            listen()
        }
    }

    /// Plays from the start.
    func listen() {
        guard let melody, let renderTask else { return }
        playTask?.cancel()
        synth.stop()
        isPaused = false
        step = .playing

        playTask = Task {
            let audio = await renderTask.value
            guard !Task.isCancelled else { return }
            synth.play(audio)
            // Wait for the wand to reach the end (time stops while paused).
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(50))
                if let time = synth.currentTime, time >= melody.sweepDuration + 0.4 { break }
            }
            guard !Task.isCancelled else { return }
            step = .finished
        }
    }

    func togglePause() {
        switch step {
        case .playing:
            if isPaused { synth.resume() } else { synth.pause() }
            isPaused.toggle()
        case .finished:
            listen()
        default:
            break
        }
    }

    /// Available once the music ends.
    func showFinal() {
        guard step == .finished else { return }
        step = .ending
    }

    /// Clears the drawing and goes back to drawing.
    func retry() {
        stopAudio()
        melody = nil
        renderTask = nil
        isPaused = false
        drawing = PKDrawing()
        tool = .pencil
        swatchIndex = 0
        step = .prompt
    }

    func stopAudio() {
        playTask?.cancel()
        synth.stop()
    }

    /// Accessibility action: draws a sample wave for people who can't draw.
    func drawSample(canvasSize: CGSize, inkWidth: CGFloat) {
        pickPencil()
        var strokes: [PKStroke] = []
        let count = 90
        for wave in 0..<2 {
            let swatch = config.swatches[(swatchIndex + wave) % config.swatches.count]
            let points = (0...count).map { i -> PKStrokePoint in
                let t = CGFloat(i) / CGFloat(count)
                let location = CGPoint(
                    x: canvasSize.width * (0.12 + 0.76 * t),
                    y: canvasSize.height * (0.45 + 0.2 * CGFloat(wave) + 0.15 * sin(t * .pi * CGFloat(3 + wave)))
                )
                return PKStrokePoint(location: location, timeOffset: TimeInterval(i) * 0.01,
                                     size: CGSize(width: inkWidth, height: inkWidth),
                                     opacity: 1, force: 1, azimuth: 0, altitude: .pi / 2)
            }
            let path = PKStrokePath(controlPoints: points, creationDate: Date())
            strokes.append(PKStroke(ink: PKInk(.monoline, color: swatch.uiColor), path: path))
        }
        drawing = PKDrawing(strokes: strokes)
    }
}
