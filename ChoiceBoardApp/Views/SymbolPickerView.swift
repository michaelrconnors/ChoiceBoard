import SwiftUI

/// Searchable grid of SF Symbols for choosing a tile icon.
struct SymbolPickerView: View {
    @Binding var selection: String
    @Environment(\.dismiss) private var dismiss

    @State private var search = ""

    /// Curated AAC-friendly symbols, grouped by theme. Families can still
    /// type any SF Symbol name in the search field.
    private static let curated: [(String, [String])] = [
        ("People & feelings", ["person.fill", "person.2.fill", "person.3.fill", "heart.fill", "face.smiling", "face.dashed.fill", "hand.thumbsup.fill", "hand.point.up.fill"]),
        ("Yes / No / More", ["checkmark.circle.fill", "xmark.circle.fill", "plus.circle.fill", "minus.circle.fill", "stop.circle.fill", "arrow.clockwise", "questionmark.circle.fill"]),
        ("Food & drink", ["fork.knife", "cup.and.saucer.fill", "drop.fill", "birthday.cake.fill", "carrot.fill", "leaf.fill"]),
        ("Home & places", ["house.fill", "bed.double.fill", "sofa.fill", "car.fill", "tree.fill", "sun.max.fill", "moon.fill", "cloud.fill"]),
        ("Activities", ["book.fill", "gamecontroller.fill", "music.note", "tv.fill", "paintbrush.fill", "figure.walk", "pawprint.fill", "teddybear.fill"]),
        ("Communication", ["speaker.wave.3.fill", "ear.fill", "eye.fill", "hand.raised.fill", "bell.fill", "star.fill", "flag.fill"]),
    ]

    private var filteredGroups: [(String, [String])] {
        guard !search.trimmingCharacters(in: .whitespaces).isEmpty else {
            return staticCurated
        }
        let q = search.lowercased()
        return Self.curated.compactMap { group, symbols in
            let matches = symbols.filter { $0.lowercased().contains(q) }
            return matches.isEmpty ? nil : (group, matches)
        }
    }

    private let staticCurated = Self.curated

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredGroups, id: \.0) { group, symbols in
                    Section(group) {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 12)], spacing: 12) {
                            ForEach(symbols, id: \.self) { name in
                                Button {
                                    selection = name
                                    dismiss()
                                } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: name)
                                            .font(.system(size: 32))
                                            .frame(height: 40)
                                        Text(name.replacingOccurrences(of: ".fill", with: ""))
                                            .font(.caption2)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(
                                        selection == name ? Color.accentColor.opacity(0.3) : Color(.secondarySystemBackground),
                                        in: RoundedRectangle(cornerRadius: 12)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .searchable(text: $search, prompt: "Search symbols (e.g. heart, book)")
            .navigationTitle("Choose Symbol")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}
