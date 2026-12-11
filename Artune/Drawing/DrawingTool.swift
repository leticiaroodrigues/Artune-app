import Foundation

/// Drawing tools.
enum DrawingTool {
    case pencil
    case eraser

    var toggled: DrawingTool { self == .pencil ? .eraser : .pencil }
}
