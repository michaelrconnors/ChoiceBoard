import SwiftUI

/// A single selectable item on a communication board.
struct ChoiceItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var label: String
    /// SF Symbol name shown on the tile (nil = text-only tile).
    var symbolName: String?
    /// Optional spoken text; falls back to `label` when nil.
    var spokenText: String?
    /// Grid position; nil means "place anywhere".
    var position: Int?

    var displayText: String { label }
    var speechText: String { speechText ?? label }
}

/// A page of choices, e.g. "Favorites", "Food", "Activities".
struct BoardPage: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var symbolName: String?
    var items: [ChoiceItem]
}