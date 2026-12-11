import SwiftUI

/// Side menu. Always expanded by default;
/// set `isCollapsible` to show only the selected item until tapped.
struct CollapsibleMenu<Item: View>: View {
    let count: Int
    let selectedIndex: Int
    let k: DesignScale
    let menuLabel: String
    let itemLabel: (Int) -> String
    let onSelect: (Int) -> Void
    @ViewBuilder let item: (_ index: Int, _ isSelected: Bool) -> Item

    var isCollapsible = false

    @State private var openState = false
    private var isOpen: Bool { !isCollapsible || openState }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: k(16)) {
            if isOpen {
                ForEach(0..<count, id: \.self) { index in
                    Button {
                        onSelect(index)
                        openState = false
                    } label: {
                        item(index, index == selectedIndex)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(itemLabel(index))
                    .accessibilityAddTraits(index == selectedIndex ? .isSelected : [])
                    .transition(.scale(scale: 0.6, anchor: .top).combined(with: .opacity))
                }
            } else {
                Button {
                    openState = true
                } label: {
                    item(selectedIndex, false)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(menuLabel): \(itemLabel(selectedIndex))")
                .accessibilityHint("Opens the list to choose another one")
            }
        }
        .padding(k(14))
        .background(
            Capsule()
                .fill(.white)
                .shadow(color: .black.opacity(0.1), radius: k(6), y: k(2))
        )
        .animation(reduceMotion ? nil : .spring(duration: 0.4), value: isOpen)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .sensoryFeedback(.selection, trigger: selectedIndex)
    }
}
