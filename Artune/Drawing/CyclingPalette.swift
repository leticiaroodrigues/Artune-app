import SwiftUI

/// Chapter 1 palette: color pairs, one instrument per pair.
/// Each stroke picks one of the pair's two colors at random. No sound here.
struct CyclingPalette: View {
    let swatches: [InkSwatch]
    let activeIndex: Int
    let k: DesignScale
    let onSelectPair: (Int) -> Void

    var body: some View {
        CollapsibleMenu(
            count: swatches.count / 2,
            selectedIndex: activeIndex / 2,
            k: k,
            menuLabel: "Colors",
            itemLabel: { pair in
                "\(swatches[pair * 2].id) and \(swatches[pair * 2 + 1].id), \(swatches[pair * 2].instrument.displayName)"
            },
            onSelect: onSelectPair
        ) { pair, isSelected in
            HStack(spacing: 0) {
                half(swatches[pair * 2], isActive: activeIndex == pair * 2 || activeIndex / 2 != pair)
                half(swatches[pair * 2 + 1], isActive: activeIndex == pair * 2 + 1 || activeIndex / 2 != pair)
            }
            .frame(width: k(100), height: k(100))
            .clipShape(Circle())
            .overlay {
                if isSelected {
                    Circle().stroke(swatches[activeIndex].color, lineWidth: k(4)).padding(k(-6))
                }
            }
        }
        .animation(.spring(duration: 0.3), value: activeIndex)
    }

    /// The next stroke's color is solid; the other one is faded.
    private func half(_ swatch: InkSwatch, isActive: Bool) -> some View {
        Rectangle()
            .fill(swatch.paletteColor)
            .opacity(isActive ? 1 : 0.45)
    }
}
