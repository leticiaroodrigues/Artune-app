import Foundation
import CoreGraphics

/// C major pentatonic: there are no "wrong" notes,
/// so any scribble sounds good.
enum MusicScale {
    /// C3 (48) to E5 (76).
    static let notes: [Int] = [48, 50, 52, 55, 57, 60, 62, 64, 67, 69, 72, 74, 76]

    /// height: 0 = bottom of the page (low), 1 = top (high).
    static func midi(forHeight height: CGFloat) -> Int {
        let clamped = min(max(height, 0), 1)
        let index = Int((clamped * CGFloat(notes.count - 1)).rounded())
        return notes[index]
    }

    static func frequency(ofMidi midi: Int) -> Double {
        440 * pow(2, Double(midi - 69) / 12)
    }
}
