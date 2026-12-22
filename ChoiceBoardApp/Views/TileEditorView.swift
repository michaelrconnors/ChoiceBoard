import SwiftUI

/// Sheet for adding or editing a single tile.
struct TileEditorView: View {
    /// nil = creating a new tile
    var existing: ChoiceItem?

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var store: BoardStore

    @State private var label: String = ""
    @State private var symbolName: String = ""
    @State private var spokenText: String = ""

    /// A small curated set of symbols to start; families get the full
    /// SF Symbols library via the system symbol picker later if needed.
    private let symbolSuggestions = [
        ("star.fill", "Favorite"), ("heart.fill", "Love"), ("person.fill", "Person"),
        ("fork.knife", "Eat"), ("cup.and.saucer.fill", "Drink"), ("hand.point.up.fill", "Want"),
        ("stop.circle.fill", "Stop"), ("checkmark.circle.fill", "Yes"), ("xmark.circle.fill", "No"),
        ("face.smiling", "Happy"), ("house.fill", "Home"), ("car.fill", "Go"),
        ("book.fill", "Read"), ("gamecontroller.fill", "Play"), ("music.note", "Music"),
        ("sun.max.fill", "Outside"), ("moon.fill", "Bed"), ("tv.fill", "TV"),
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Word or phrase") {
                    TextField("e.g. more", text: $label)
                        .font(.title2)
                }

                Section("Symbol (optional)") {
                    TextField("SF Symbol name", text: $symbolName)
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        #endif
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(symbolSuggestions, id: \.0) { name, _ in
                                Button {
                                    symbolName = name
                                } label: {
                                    VStack {
                                        Image(systemName: name)
                                            .font(.system(size: 36))
                                        Text(name)
                                            .font(.caption2)
                                            .lineLimit(1)
                                    }
                                    .frame(width: 90)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }

                Section("Spoken differently? (optional)") {
                    TextField("Text to speak when tapped", text: $spokenText)
                }
            }
            .navigationTitle(existing == nil ? "New Tile" : "Edit Tile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .disabled(label.trimmingCharacters(in: .whitespaces).isEmpty)
                    .fontWeight(.bold)
                }
            }
            .onAppear {
                label = existing?.label ?? ""
                symbolName = existing?.symbolName ?? ""
                spokenText = existing?.spokenText ?? ""
            }
        }
    }

    private func save() {
        var item = existing ?? ChoiceItem()
        item.label = label.trimmingCharacters(in: .whitespaces)
        item.symbolName = symbolName.trimmingCharacters(in: .whitespaces).isEmpty ? nil : symbolName.trimmingCharacters(in: .whitespaces)
        item.spokenText = spokenText.trimmingCharacters(in: .whitespaces).isEmpty ? nil : spokenText.trimmingCharacters(in: .whitespaces)
        // Editing keeps the tile's original position; new tiles append.
        if let existing, let position = existing.position {
            item.position = position
        }
        store.upsert(item, inPage: store.currentPageIndex)
    }
}