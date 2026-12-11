import SwiftUI

/// Dashed face + "Pick up the pencil and start drawing here".
/// Hidden after the first stroke.
struct PromptHint: View {
    let k: DesignScale

    var body: some View {
        VStack(spacing: k(40)) {
            ZStack {
                Circle()
                    .stroke(Theme.plum.opacity(0.8), style: StrokeStyle(lineWidth: k(3), dash: [k(8), k(7)]))
                HStack(spacing: k(36)) {
                    Circle().fill(Theme.plum.opacity(0.8)).frame(width: k(9), height: k(11))
                    Circle().fill(Theme.plum.opacity(0.8)).frame(width: k(9), height: k(11))
                }
                .offset(y: k(-14))
                SmileArc()
                    .stroke(Theme.plum.opacity(0.8), style: StrokeStyle(lineWidth: k(3), lineCap: .round, dash: [k(6), k(6)]))
                    .frame(width: k(86), height: k(30))
                    .offset(y: k(18))
            }
            .frame(width: k(160), height: k(160))

            Text("Pick up the pencil and start\ndrawing here")
                .font(Theme.body(k(22)))
                .foregroundStyle(Theme.plum.opacity(0.85))
                .multilineTextAlignment(.center)
        }
        .allowsHitTesting(false)
    }
}

private struct SmileArc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                          control: CGPoint(x: rect.midX, y: rect.maxY * 1.6))
        return path
    }
}
