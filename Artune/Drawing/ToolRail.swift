import SwiftUI

/// Pencil and eraser on the right edge.
/// Until the pencil is picked up, an animated hand taps it and drawing stays locked.
/// The tool in use slides out of the rail; tap the other one to switch.
struct ToolRail: View {
    let tool: DrawingTool
    let isUnlocked: Bool
    let k: DesignScale
    let onSelect: (DrawingTool) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tapCount = 0

    private var pencilInHand: Bool { isUnlocked && tool == .pencil }
    private var eraserInHand: Bool { isUnlocked && tool == .eraser }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Image("pencil")
                .resizable()
                .place(Layout.pencil, k)
                .offset(x: pencilInHand ? k(420) : 0)
                .accessibilityHidden(true)

            Image("eraser")
                .resizable()
                .place(Layout.eraser, k)
                .offset(x: eraserInHand ? k(260) : 0)
                .accessibilityHidden(true)

            if !isUnlocked {
                TapPulse(k: k, isAnimated: !reduceMotion)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    .transition(.opacity.combined(with: .scale(scale: 0.6)))
            }

            if !pencilInHand {
                toolButton(.pencil, area: Layout.pencilHitArea,
                           label: "Pencil",
                           hint: isUnlocked ? "Switch to the pencil" : "Tap to pick up the pencil and start drawing")
            }
            if isUnlocked && !eraserInHand {
                toolButton(.eraser, area: Layout.eraserHitArea, label: "Eraser", hint: "Switch to the eraser")
            }
        }
        .animation(.spring(duration: 0.45), value: tool)
        .animation(.spring(duration: 0.45), value: isUnlocked)
        .sensoryFeedback(.selection, trigger: tool)
    }

    private func toolButton(_ value: DrawingTool, area: CGRect, label: String, hint: String) -> some View {
        Button {
            onSelect(value)
        } label: {
            Color.clear.contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .place(area, k)
        .accessibilityLabel(label)
        .accessibilityHint(hint)
    }
}

/// Hand that presses the pencil, with a ring pulsing out from the fingertip on each tap.
private struct TapPulse: View {
    let k: DesignScale
    let isAnimated: Bool

    /// Fingertip position inside hand.png (114 x 136).
    private let fingertip = UnitPoint(x: 80 / 114, y: 33 / 136)

    var body: some View {
        if isAnimated {
            PhaseAnimator([TapPhase.rest, .press, .release]) { phase in
                content(phase)
            } animation: { phase in
                switch phase {
                case .rest: .easeOut(duration: 0.5)
                case .press: .easeIn(duration: 0.12)
                case .release: .easeOut(duration: 0.35)
                }
            }
        } else {
            content(.rest)
        }
    }

    private func content(_ phase: TapPhase) -> some View {
        let tip = CGPoint(x: Layout.hand.minX + fingertip.x * Layout.hand.width,
                          y: Layout.hand.minY + fingertip.y * Layout.hand.height)
        return ZStack(alignment: .topLeading) {
            Circle()
                .stroke(Theme.plum, lineWidth: k(4))
                .frame(width: k(36), height: k(36))
                .scaleEffect(phase == .release ? 2.2 : 0.4)
                .opacity(phase == .release ? 0 : (phase == .press ? 0.8 : 0))
                .position(x: k(tip.x), y: k(tip.y))

            Image("hand")
                .resizable()
                .place(Layout.hand, k)
                .scaleEffect(phase == .press ? 0.88 : 1, anchor: fingertip)
                .offset(x: phase == .press ? k(-3) : 0, y: phase == .press ? k(-3) : 0)
        }
    }
}

private enum TapPhase: CaseIterable {
    case rest, press, release
}
