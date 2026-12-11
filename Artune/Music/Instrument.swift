/// Synthesized instruments (no audio files).
enum Instrument: String, CaseIterable {
    case guitar
    case bass
    case marimba
    case musicBox
    case piano
    case trumpet
    case violin
    case percussion

    var displayName: String {
        switch self {
        case .guitar: "Guitar"
        case .bass: "Bass"
        case .marimba: "Marimba"
        case .musicBox: "Music box"
        case .piano: "Piano"
        case .trumpet: "Trumpet"
        case .violin: "Violin"
        case .percussion: "Percussion"
        }
    }

    /// Wind and bowed instruments sustain; the others are plucked or struck.
    var isSustained: Bool { self == .trumpet || self == .violin }
}
