import SwiftUI

/// A single selectable item on a communication board.
struct ChoiceItem: Identifiable, Codable, Equatable {
    var id: UUID

    init(id: UUID = UUID(), label: String = "", symbolName: String? = nil, spokenText: String? = nil, position: Int? = nil) {
        self.id = id
        self.label = label
        self.symbolName = symbolName
        self.spokenText = spokenText
        self.position = position
    }
    var label: String
    /// SF Symbol name shown on the tile (nil = text-only tile).
    var symbolName: String?
    /// Optional spoken text; falls back to `label` when nil.
    var spokenText: String?
    /// Grid position; nil means "place anywhere".
    var position: Int?

    var displayText: String { label }
    var speechText: String { spokenText ?? label }
}

/// A page of choices, e.g. "Favorites", "Food", "Activities".
struct BoardPage: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var symbolName: String?
    var items: [ChoiceItem]
}