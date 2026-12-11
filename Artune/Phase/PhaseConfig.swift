import UIKit

/// Side palette behavior.
enum PaletteStyle {
    /// Chapter 1: pick a color pair; each stroke uses one of the two at random.
    case cyclingPairs
    /// Chapter 2: pick an instrument.
    case instrumentPicker
}

/// Per-chapter content: texts, colors and instruments.
struct PhaseConfig {
    let number: Int
    /// Chapter name.
    let title: String
    /// Speech bubble shown before drawing.
    let introText: String
    /// Prompt shown on the page before the pencil is picked up.
    let question: String
    /// Speech bubbles after drawing, before the music, one at a time.
    let shapedTexts: [String]
    let soundTitle: String
    let finalText: String
    let paletteStyle: PaletteStyle
    /// SF Symbol for the done button (top right).
    let doneSymbol: String
    let swatches: [InkSwatch]
}

extension PhaseConfig {
    /// Available chapters, in order.
    static let all: [PhaseConfig] = [.phase1, .phase2]

    static func number(_ number: Int) -> PhaseConfig? {
        all.first { $0.number == number }
    }

    // Chapter 1: three color pairs, one instrument each. The second color plays an octave up.
    static let phase1 = PhaseConfig(
        number: 1,
        title: "The Shape of a Feeling",
        introText: "If what you're feeling right now had a shape, what would it look like? Don't think too much! Just draw!",
        question: "Don't think too much.\nJust draw your feelings!",
        shapedTexts: [
            "So this is what your feeling looks like...",
            "But now I'm curious...",
            "If a feeling can have a shape, could it also have a melody? Let's find out!"
        ],
        soundTitle: "The sound of your feeling",
        finalText: "You just turned a feeling into a drawing, and a drawing into music. Isn't it amazing how art can connect different ways of expressing ourselves?",
        paletteStyle: .cyclingPairs,
        doneSymbol: "checkmark",
        swatches: [
            InkSwatch(id: "green", uiColor: UIColor(hex: 0x6FC48A), paletteUIColor: UIColor(hex: 0x7ACC94), instrument: .guitar, octaveShift: 0),
            InkSwatch(id: "blue", uiColor: UIColor(hex: 0x5FAAE0), paletteUIColor: UIColor(hex: 0x6CB5E8), instrument: .guitar, octaveShift: 12),
            InkSwatch(id: "purple", uiColor: UIColor(hex: 0x8D6CE8), paletteUIColor: UIColor(hex: 0x8D6CE8), instrument: .marimba, octaveShift: 0),
            InkSwatch(id: "lilac", uiColor: UIColor(hex: 0xE683BA), paletteUIColor: UIColor(hex: 0xEB8BBE), instrument: .marimba, octaveShift: 12),
            InkSwatch(id: "orange", uiColor: UIColor(hex: 0xE87D6C), paletteUIColor: UIColor(hex: 0xE87D6C), instrument: .musicBox, octaveShift: 12),
            InkSwatch(id: "yellow", uiColor: UIColor(hex: 0xE6C44E), paletteUIColor: UIColor(hex: 0xF0E088), instrument: .musicBox, octaveShift: 24)
        ]
    )

    // Chapter 2: six instruments, each with its own color.
    static let phase2 = PhaseConfig(
        number: 2,
        title: "Every Color Has a Voice",
        introText: "We just discovered that colors can sing... But what if you could choose the voice of every color?",
        question: "If your feelings had colors and a\nmelody, what would they be?",
        shapedTexts: ["Look at all those colors! Let's hear how they sound together."],
        soundTitle: "The sound of your feeling",
        finalText: "There are countless ways to express yourself. Shapes, colors and sounds can all live together in what you feel.",
        paletteStyle: .instrumentPicker,
        doneSymbol: "play.fill",
        swatches: [
            InkSwatch(id: "piano", uiColor: UIColor(hex: 0x5FA8E0), paletteUIColor: UIColor(hex: 0x96C2E9), instrument: .piano, octaveShift: 0, iconName: "icon-piano"),
            InkSwatch(id: "guitar", uiColor: UIColor(hex: 0x6FC48A), paletteUIColor: UIColor(hex: 0xC7E5CF), instrument: .guitar, octaveShift: 0, iconName: "icon-guitar"),
            InkSwatch(id: "bass", uiColor: UIColor(hex: 0x7F62D9), paletteUIColor: UIColor(hex: 0xC3B6EF), instrument: .bass, octaveShift: -12, iconName: "icon-bass"),
            InkSwatch(id: "violin", uiColor: UIColor(hex: 0xDE78B2), paletteUIColor: UIColor(hex: 0xE7A5C9), instrument: .violin, octaveShift: 12, iconName: "icon-violin"),
            InkSwatch(id: "trumpet", uiColor: UIColor(hex: 0xE57F68), paletteUIColor: UIColor(hex: 0xECC0B7), instrument: .trumpet, octaveShift: 0, iconName: "icon-trumpet"),
            InkSwatch(id: "percussion", uiColor: UIColor(hex: 0xE0B93C), paletteUIColor: UIColor(hex: 0xFDF3B9), instrument: .percussion, octaveShift: 0, iconName: "icon-percussion")
        ]
    )
}
