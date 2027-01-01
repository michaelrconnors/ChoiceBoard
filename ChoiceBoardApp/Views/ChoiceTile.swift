import SwiftUI

/// A single large, high-contrast tile. Big touch/gaze target with an
/// optional symbol above the label.
struct ChoiceTile: View {
    let item: ChoiceItem
    /// Called with the item when the user chooses "Edit Tile" from the
    /// long-press menu. Optional so the tile still works without an editor.
    var onEdit: ((ChoiceItem) -> Void)? = nil
    @EnvironmentObject var store: BoardStore
    @State private var pressed = false

    var body: some View {
        Button {
            pressed = true
            store.select(item)
            // Brief visual confirmation; reset after the animation.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation { pressed = false }
            }
        } label: {
            VStack(spacing: 10) {
                if let symbol = item.symbolName {
                    Image(systemName: symbol)
                        .font(.system(size: 52))
                }
                Text(item.displayText)
                    .font(.title.weight(.bold))
                    .minimumScaleFactor(0.5)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: store.tileMinSize * 0.9)
            .padding(12)
            .background(pressed ? Color.accentColor.opacity(0.4) : Color(.secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color.accentColor.opacity(0.5), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isButton)
        .contextMenu {
            Button {
                onEdit?(item)
            } label: {
                Label("Edit Tile", systemImage: "pencil")
            }
            Button(role: .destructive) {
                store.delete(item, fromPage: store.currentPageIndex)
            } label: {
                Label("Delete Tile", systemImage: "trash")
            }
        }
    }
}