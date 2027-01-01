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
    @State private var showingSymbolPicker = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Word or phrase") {
                    TextField("e.g. more", text: $label)
                        .font(.title2)
                }

                Section("Symbol (optional)") {
                    if symbolName.isEmpty {
                        Button {
                            showingSymbolPicker = true
                        } label: {
                            Label("Browse symbols…", systemImage: "photo.on.rectangle.angled")
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    } else {
                        HStack {
                            Image(systemName: symbolName)
                                .font(.system(size: 36))
                            Text(symbolName)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button {
                                symbolName = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                            }
                        }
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
            .sheet(isPresented: $showingSymbolPicker) {
                SymbolPickerView(selection: $symbolName)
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