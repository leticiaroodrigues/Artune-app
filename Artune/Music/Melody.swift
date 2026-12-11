import CoreGraphics

/// A melody note, tied to the point in the drawing that produced it.
struct MelodyNote {
    /// Score column (0 = left edge of the page).
    let step: Int
    /// Number of columns the note lasts (horizontal lines become long notes).
    var lengthInSteps: Int
    /// MIDI note (60 = middle C), including the swatch's transposition.
    let midi: Int
    let instrument: Instrument
    /// 0...1, from Apple Pencil pressure.
    let velocity: Float
    /// Position in the drawing (page coordinates), used for the wand stars.
    let point: CGPoint
}

struct Melody {
    let notes: [MelodyNote]
    let stepCount: Int
    let stepDuration: Double

    /// Time the wand takes to cross the page.
    var sweepDuration: Double { Double(stepCount) * stepDuration }

    func startTime(of note: MelodyNote) -> Double { Double(note.step) * stepDuration }
}
