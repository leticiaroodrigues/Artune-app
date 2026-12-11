import SwiftUI

/// Design-space layout (12.9" iPad in landscape: 1366 x 1024).
/// Everything is laid out in these coordinates and scaled to the device.
enum Layout {
    static let screen = CGSize(width: 1366, height: 1024)

    static let notebook = CGRect(x: 207, y: 100, width: 952, height: 940)
    /// Drawable page area (below the rings).
    static let paper = CGRect(x: 221, y: 225, width: 924, height: 799)

    /// Top-left button (back).
    static let backButtonCenter = CGPoint(x: 88, y: 105)
    /// Top-right button (done / play / next).
    static let rightButtonCenter = CGPoint(x: 1287, y: 101)
    static let topButtonSize: CGFloat = 75

    /// Left playback controls (pause and retry).
    static let playbackPill = CGRect(x: 18, y: 440, width: 110, height: 220)

    /// Chapter 1 palette (color pairs).
    static let cyclingPalette = CGRect(x: 16, y: 230, width: 144, height: 460)
    /// Chapter 2 palette (six instruments).
    static let instrumentPalette = CGRect(x: 16, y: 200, width: 144, height: 800)

    // Full pencil and eraser images; the screen edge crops them.
    static let pencil = CGRect(x: 1012, y: 285, width: 596, height: 587)
    static let pencilHitArea = CGRect(x: 1150, y: 330, width: 216, height: 330)
    static let eraser = CGRect(x: 1184, y: 630, width: 292, height: 264)
    static let eraserHitArea = CGRect(x: 1230, y: 660, width: 136, height: 240)
    /// Hand hint; the fingertip (80, 33 in the asset) rests on the pencil.
    static let hand = CGRect(x: 1161, y: 394, width: 114, height: 136)

    /// Speech bubble at the bottom of the screen.
    static let chatBubble = CGRect(x: 118, y: 790, width: 1130, height: 198)

    static let wandSize = CGSize(width: 234, height: 992)
    static let wandTop: CGFloat = 56
}

/// Converts design-space values to points on the current screen.
struct DesignScale {
    let s: CGFloat

    init(fitting size: CGSize) {
        s = min(size.width / Layout.screen.width, size.height / Layout.screen.height)
    }

    func callAsFunction(_ value: CGFloat) -> CGFloat { value * s }
    func callAsFunction(_ size: CGSize) -> CGSize { CGSize(width: size.width * s, height: size.height * s) }
}

extension View {
    /// Places the view in a design-space rect (top-left origin).
    func place(_ rect: CGRect, _ k: DesignScale) -> some View {
        frame(width: k(rect.width), height: k(rect.height))
            .position(x: k(rect.midX), y: k(rect.midY))
    }
}

/// Lays out a screen in design space, centered and scaled to the device.
struct DesignCanvas<Content: View, Background: View>: View {
    @ViewBuilder let background: () -> Background
    @ViewBuilder let content: (DesignScale) -> Content

    var body: some View {
        GeometryReader { geometry in
            let k = DesignScale(fitting: geometry.size)
            ZStack(alignment: .topLeading) {
                content(k)
            }
            .frame(width: k(Layout.screen.width), height: k(Layout.screen.height))
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
        .background { background().ignoresSafeArea() }
        .ignoresSafeArea()
    }
}
