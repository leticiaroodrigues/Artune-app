import SwiftUI
import PencilKit
import UIKit

/// PencilKit canvas. Accepts Apple Pencil and finger.
struct DrawingCanvas: UIViewRepresentable {
    @Binding var drawing: PKDrawing
    var tool: DrawingTool
    var inkColor: UIColor
    var inkWidth: CGFloat
    var eraserWidth: CGFloat
    var isEnabled: Bool
    /// Called when a stroke ends.
    var onStrokeEnded: () -> Void
    /// Apple Pencil double tap toggles pencil and eraser.
    var onPencilDoubleTap: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.drawingPolicy = .anyInput          // Pencil and finger
        canvas.isScrollEnabled = false
        canvas.overrideUserInterfaceStyle = .light // keeps PencilKit from inverting ink colors in dark mode
        canvas.drawing = drawing
        canvas.delegate = context.coordinator

        let pencilInteraction = UIPencilInteraction()
        pencilInteraction.delegate = context.coordinator
        canvas.addInteraction(pencilInteraction)
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        context.coordinator.parent = self
        if canvas.drawing != drawing {
            canvas.drawing = drawing
        }
        canvas.tool = makeTool()
        canvas.isUserInteractionEnabled = isEnabled
    }

    private func makeTool() -> PKTool {
        switch tool {
        case .pencil:
            let range = PKInkingTool.InkType.monoline.validWidthRange
            let width = min(max(inkWidth, range.lowerBound), range.upperBound)
            return PKInkingTool(.monoline, color: inkColor, width: width)
        case .eraser:
            // .bitmap erases parts of a stroke instead of whole strokes.
            return PKEraserTool(.bitmap, width: eraserWidth)
        }
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate, UIPencilInteractionDelegate {
        var parent: DrawingCanvas

        init(parent: DrawingCanvas) {
            self.parent = parent
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            if parent.drawing != canvasView.drawing {
                parent.drawing = canvasView.drawing
            }
        }

        func canvasViewDidEndUsingTool(_ canvasView: PKCanvasView) {
            // Let PencilKit commit the stroke first.
            DispatchQueue.main.async { [parent] in
                parent.onStrokeEnded()
            }
        }

        func pencilInteractionDidTap(_ interaction: UIPencilInteraction) {
            parent.onPencilDoubleTap()
        }
    }
}
