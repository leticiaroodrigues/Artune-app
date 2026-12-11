import SwiftUI

/// Undeveloped polaroid. Rubbing it with a finger or Apple Pencil
/// reveals the photo underneath.
struct RevealPolaroid: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Rubbed points in unit coordinates.
    @State private var strokes: [CGPoint] = []
    /// Grid cells already rubbed, used to measure progress.
    @State private var touchedCells: Set<Int> = []
    @State private var isRevealed = false
    @State private var bounce = false

    // Photo area inside the polaroid asset (456 x 415).
    private let photoArea = CGRect(x: 38 / 456, y: 48 / 415, width: 340 / 456, height: 252 / 415)
    private let columns = 10
    private let rows = 8
    /// Fraction rubbed before the rest reveals automatically.
    private let revealThreshold = 0.45

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                Image("polaroid-hello")
                    .resizable()

                Image("polaroid-photo")
                    .resizable()
                    .mask {
                        ZStack {
                            Canvas { context, canvasSize in
                                let radius = canvasSize.width * 0.075
                                context.addFilter(.blur(radius: radius * 0.45))
                                for p in strokes {
                                    let c = CGPoint(x: p.x * canvasSize.width, y: p.y * canvasSize.height)
                                    context.fill(
                                        Path(ellipseIn: CGRect(x: c.x - radius, y: c.y - radius,
                                                               width: radius * 2, height: radius * 2)),
                                        with: .color(.black)
                                    )
                                }
                            }
                            Rectangle().opacity(isRevealed ? 1 : 0)
                        }
                    }
            }
            .scaleEffect(bounce ? 1.04 : 1)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in rub(at: value.location, in: size) }
            )
        }
        .sensoryFeedback(.success, trigger: isRevealed)
        .accessibilityElement()
        .accessibilityLabel(isRevealed ? "Photo of Letícia saying hello" : "Undeveloped photo. Rub it to reveal.")
        .accessibilityAddTraits(.isImage)
        .accessibilityAction(named: "Reveal photo") { reveal() }
    }

    private func rub(at location: CGPoint, in size: CGSize) {
        guard !isRevealed, size.width > 0, size.height > 0 else { return }
        let p = CGPoint(x: location.x / size.width, y: location.y / size.height)

        // Skip points that are too close to the last one.
        if let last = strokes.last, hypot(last.x - p.x, last.y - p.y) < 0.012 { return }
        strokes.append(p)

        // Mark the grid cells under the brush.
        let brush = 0.075 * size.width / size.height // radius in height units
        for col in 0..<columns {
            for row in 0..<rows {
                let cx = photoArea.minX + (Double(col) + 0.5) / Double(columns) * photoArea.width
                let cy = photoArea.minY + (Double(row) + 0.5) / Double(rows) * photoArea.height
                let dx = (cx - p.x) * size.width / size.height
                if hypot(dx, cy - p.y) < brush { touchedCells.insert(row * columns + col) }
            }
        }

        if Double(touchedCells.count) / Double(columns * rows) >= revealThreshold {
            reveal()
        }
    }

    private func reveal() {
        guard !isRevealed else { return }
        withAnimation(reduceMotion ? .none : .easeInOut(duration: 1.2)) {
            isRevealed = true
        }
        guard !reduceMotion else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5).delay(0.9)) { bounce = true }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6).delay(1.2)) { bounce = false }
    }
}
