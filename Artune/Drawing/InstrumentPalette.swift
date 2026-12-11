import SwiftUI

/// Chapter 2 palette: picks the instrument and ink color.
struct InstrumentPalette: View {
    let swatches: [InkSwatch]
    let selectedIndex: Int
    let k: DesignScale
    let onSelect: (Int) -> Void

    var body: some View {
        CollapsibleMenu(
            count: swatches.count,
            selectedIndex: selectedIndex,
            k: k,
            menuLabel: "Instrument",
            itemLabel: { swatches[$0].instrument.displayName },
            onSelect: onSelect
        ) { index, isSelected in
            let swatch = swatches[index]
            VStack(spacing: k(4)) {
                ZStack {
                    Circle().fill(swatch.paletteColor)
                    if let icon = swatch.iconName {
                        Image(icon)
                            .resizable()
                            .scaledToFit()
                            .padding(k(19))
                    }
                }
                .frame(width: k(86), height: k(86))
                .overlay {
                    if isSelected {
                        Circle().stroke(swatch.color, lineWidth: k(4)).padding(k(-6))
                    }
                }

                Text(swatch.instrument.displayName)
                    .font(Theme.body(k(16)))
                    .foregroundStyle(Theme.plum)
            }
        }
    }
}
