import PencilKit

/// Reads the drawing like a score, left to right:
/// - x = time (the page is split into columns, one eighth note each)
/// - y = pitch (higher on the page = higher note)
/// - stroke color = instrument
/// Where a column crosses the drawing more than once, notes play together.
enum MelodyMapper {
    static let columns = 42           // 42 columns x 0.25 s = 10.5 s of music
    static let stepDuration = 0.25
    static let maxNotesPerColumn = 5

    private struct Hit {
        var x: CGFloat
        var y: CGFloat
        var force: CGFloat
    }

    private struct Key: Hashable {
        let instrument: Instrument
        let midi: Int
    }

    static func makeMelody(from drawing: PKDrawing, canvasSize: CGSize, swatches: [InkSwatch]) -> Melody {
        let width = max(canvasSize.width, 1)
        let height = max(canvasSize.height, 1)
        let columnWidth = width / CGFloat(columns)

        // 1. Bucket every stroke point into its column, grouped by color.
        var hits = Array(repeating: [Int: [Hit]](), count: columns) // column -> color -> points
        for stroke in drawing.strokes {
            let swatchIndex = InkSwatch.index(of: stroke.ink.color, in: swatches)
            for point in stroke.path.interpolatedPoints(by: .distance(4)) {
                let location = point.location.applying(stroke.transform)
                guard location.x >= 0, location.x < width, location.y >= 0, location.y <= height else { continue }
                let column = min(columns - 1, Int(location.x / columnWidth))
                hits[column][swatchIndex, default: []].append(Hit(x: location.x, y: location.y, force: point.force))
            }
        }

        // 2. Turn each column into a set of notes.
        var notes: [MelodyNote] = []
        var ringing: [Key: Int] = [:] // ringing note -> index in `notes`
        for column in 0..<columns {
            var chord: [(key: Key, hit: Hit)] = []
            for (swatchIndex, columnHits) in hits[column].sorted(by: { $0.key < $1.key }) {
                let swatch = swatches[swatchIndex]
                for hit in cluster(columnHits, gap: height * 0.03) {
                    let midi = min(96, MusicScale.midi(forHeight: 1 - hit.y / height) + swatch.octaveShift)
                    let key = Key(instrument: swatch.instrument, midi: midi)
                    if !chord.contains(where: { $0.key == key }) {
                        chord.append((key, hit))
                    }
                }
            }
            chord = thin(chord.sorted { $0.key.midi < $1.key.midi }, to: maxNotesPerColumn)

            var stillRinging: [Key: Int] = [:]
            for (key, hit) in chord {
                let maxTied = key.instrument.isSustained ? 8 : 4
                if let index = ringing[key], notes[index].lengthInSteps < maxTied {
                    // Same note in the previous column: extend it (horizontal line = long note).
                    notes[index].lengthInSteps += 1
                    stillRinging[key] = index
                } else {
                    notes.append(MelodyNote(
                        step: column,
                        lengthInSteps: 1,
                        midi: key.midi,
                        instrument: key.instrument,
                        velocity: velocity(forForce: hit.force),
                        point: CGPoint(x: hit.x, y: hit.y)
                    ))
                    stillRinging[key] = notes.count - 1
                }
            }
            ringing = stillRinging
        }

        return Melody(notes: notes, stepCount: columns, stepDuration: stepDuration)
    }

    /// Merges vertically close points (same piece of a stroke) into one.
    private static func cluster(_ hits: [Hit], gap: CGFloat) -> [Hit] {
        let sorted = hits.sorted { $0.y < $1.y }
        var result: [Hit] = []
        var group: [Hit] = []

        func closeGroup() {
            guard !group.isEmpty else { return }
            let count = CGFloat(group.count)
            result.append(Hit(
                x: group.map(\.x).reduce(0, +) / count,
                y: group.map(\.y).reduce(0, +) / count,
                force: group.map(\.force).max() ?? 1
            ))
            group.removeAll()
        }

        for hit in sorted {
            if let last = group.last, hit.y - last.y > gap { closeGroup() }
            group.append(hit)
        }
        closeGroup()
        return result
    }

    /// Keeps at most `limit` notes, spread across low, mid and high.
    private static func thin<T>(_ items: [T], to limit: Int) -> [T] {
        guard items.count > limit, limit > 1 else { return items }
        return (0..<limit).map { items[$0 * (items.count - 1) / (limit - 1)] }
    }

    /// Finger touches report force 1; Apple Pencil ranges from ~0 to ~4.
    private static func velocity(forForce force: CGFloat) -> Float {
        Float(0.6 + min(max(force, 0), 2) / 2 * 0.4)
    }
}
