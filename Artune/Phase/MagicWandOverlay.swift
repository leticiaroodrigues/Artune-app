import SwiftUI

/// Magic wand that sweeps the page left to right in time with the music,
/// dropping stars where it touches the drawing.
struct MagicWandOverlay: View {
    let model: DrawingPhaseModel
    let k: DesignScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let starLifetime = 0.5

    var body: some View {
        TimelineView(.animation(paused: model.isPaused || model.step == .finished)) { _ in
            let time = model.playbackTime
            let melody = model.melody
            let progress = wandProgress(time: time, melody: melody)
            let lineX = k(Layout.paper.minX) + progress * k(Layout.paper.width)

            ZStack(alignment: .topLeading) {
                Image("wand")
                    .resizable()
                    .frame(width: k(Layout.wandSize.width), height: k(Layout.wandSize.height))
                    .position(x: lineX, y: k(Layout.wandTop + Layout.wandSize.height / 2))

                // Stars come after the wand so they render on top.
                if let melody, let time {
                    ForEach(Array(melody.notes.enumerated()), id: \.offset) { _, note in
                        let age = time - melody.startTime(of: note)
                        if age >= 0, age < starLifetime {
                            star(age: age)
                                .position(x: k(Layout.paper.minX) + note.point.x,
                                          y: k(Layout.paper.minY) + note.point.y)
                        }
                    }
                }
            }
            .frame(width: k(Layout.screen.width), height: k(Layout.screen.height), alignment: .topLeading)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func wandProgress(time: Double?, melody: Melody?) -> CGFloat {
        if model.step == .finished { return 1 }
        guard let time, let melody, melody.sweepDuration > 0 else { return 0 }
        return CGFloat(min(max(time / melody.sweepDuration, 0), 1))
    }

    private func star(age: Double) -> some View {
        let t = age / starLifetime
        let scale = reduceMotion ? 1 : 0.7 + 0.6 * sin(min(t, 1) * .pi / 2)
        return ZStack {
            StarShape().fill(Theme.starPink)
            StarShape().stroke(.white, style: StrokeStyle(lineWidth: k(3), lineJoin: .round))
        }
        .frame(width: k(44), height: k(44))
        .shadow(color: Theme.plum.opacity(0.35), radius: k(3))
        .scaleEffect(scale)
        .opacity(1 - t * t)
    }
}
