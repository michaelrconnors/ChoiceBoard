import Foundation

/// Owns the board pages, persists them locally, and speaks selections.
/// Local-first: everything works offline; backend sync is a later concern.
@MainActor
final class BoardStore: ObservableObject {
    @Published var pages: [BoardPage] {
        didSet { save() }
    }
    @Published var currentPageIndex: Int = 0
    /// Message built up by the user before speaking it.
    @Published var messageBuffer: [ChoiceItem] = []

    private let storageKey = "choiceboard.pages.v1"
    private let tileMinSizeKey = "choiceboard.layout.tileMinSize"
    private let tileSpacingKey = "choiceboard.layout.tileSpacing"

    /// Minimum tile width in points; gaze tuning is per-user.
    @Published var tileMinSize: Double {
        didSet {
            UserDefaults.standard.set(tileMinSize, forKey: tileMinSizeKey)
        }
    }

    /// Gap between tiles in points.
    @Published var tileSpacing: Double {
        didSet {
            UserDefaults.standard.set(tileSpacing, forKey: tileSpacingKey)
        }
    }

    init() {
        let defaults = UserDefaults.standard
        tileMinSize = defaults.object(forKey: "choiceboard.layout.tileMinSize") as? Double ?? 180
        tileSpacing = defaults.object(forKey: "choiceboard.layout.tileSpacing") as? Double ?? 24
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([BoardPage].self, from: data) {
            pages = decoded
        } else {
            pages = BoardStore.defaultPages
            save()
        }
    }

    var currentPage: BoardPage? {
        guard !pages.isEmpty else { return nil }
        return pages[min(currentPageIndex, pages.count - 1)]
    }

    func select(_ item: ChoiceItem) {
        messageBuffer.append(item)
        SpeechService.shared.speak(item.speechText)
    }

    func clearMessage() {
        messageBuffer.removeAll()
    }

    // MARK: - Editing

    func upsert(_ item: ChoiceItem, inPage pageIndex: Int) {
        guard pages.indices.contains(pageIndex) else { return }
        if let idx = pages[pageIndex].items.firstIndex(where: { $0.id == item.id }) {
            pages[pageIndex].items[idx] = item
        } else {
            pages[pageIndex].items.append(item)
        }
    }

    func delete(_ item: ChoiceItem, fromPage pageIndex: Int) {
        guard pages.indices.contains(pageIndex) else { return }
        pages[pageIndex].items.removeAll { $0.id == item.id }
    }

    func move(_ item: ChoiceItem, from source: Int, to destination: Int) {
        guard pages.indices.contains(source), pages.indices.contains(destination) else { return }
        pages[destination].items.append(item)
        pages[source].items.removeAll { $0.id == item.id }
    }

    func addPage(name: String) {
        pages.append(BoardPage(name: name, symbolName: "square.grid.2x2", items: []))
    }

    func renamePage(_ id: UUID, to name: String) {
        guard let idx = pages.firstIndex(where: { $0.id == id }) else { return }
        pages[idx].name = name
    }

    func deletePage(_ id: UUID) {
        guard pages.count > 1, let idx = pages.firstIndex(where: { $0.id == id }) else { return }
        pages.remove(at: idx)
        currentPageIndex = min(currentPageIndex, pages.count - 1)
    }

    func speakMessage() {
        let text = messageBuffer.map(\.speechText).joined(separator: ", ")
        guard !text.isEmpty else { return }
        SpeechService.shared.speak(text)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(pages) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    /// Adds the built-in gaze practice page (huge targets, few choices)
    /// so a first eye-tracking session is about the gaze system, not the UI.
    func addPracticePage() {
        pages.append(BoardStore.practicePage)
        currentPageIndex = pages.count - 1
    }

    /// A page with only four very large targets, spread for easy gaze testing.
    static let practicePage = BoardPage(
        name: "Practice",
        symbolName: "eye.circle.fill",
        items: [
            ChoiceItem(label: "YES", symbolName: "checkmark.circle.fill", spokenText: "yes"),
            ChoiceItem(label: "NO", symbolName: "xmark.circle.fill", spokenText: "no"),
            ChoiceItem(label: "MORE", symbolName: "plus.circle.fill", spokenText: "more"),
            ChoiceItem(label: "STOP", symbolName: "stop.circle.fill", spokenText: "stop"),
        ]
    )

    /// Starter vocabulary so the app is usable on first launch.
    /// Only used on first launch (or after a reset); user edits persist.
    private static let defaultPages: [BoardPage] = [
        BoardPage(name: "My Words", symbolName: "star.fill", items: [
            ChoiceItem(label: "snuggle", symbolName: "heart.fill", spokenText: "snuggle"),
            ChoiceItem(label: "read a book", symbolName: "book.fill", spokenText: "read a book"),
            ChoiceItem(label: "I", symbolName: "person.fill"),
            ChoiceItem(label: "you", symbolName: "person.2.fill"),
            ChoiceItem(label: "want", symbolName: "hand.point.up.fill"),
            ChoiceItem(label: "like", symbolName: "hand.thumbsup.fill"),
            ChoiceItem(label: "more", symbolName: "plus.circle.fill"),
            ChoiceItem(label: "stop", symbolName: "stop.circle.fill"),
        ]),
        BoardPage(name: "Feelings", symbolName: "face.smiling", items: [
            ChoiceItem(label: "happy", symbolName: "face.smiling"),
            ChoiceItem(label: "sad", symbolName: "face.dashed.fill"),
            ChoiceItem(label: "help", symbolName: "hand.raised.fill"),
            ChoiceItem(label: "yes", symbolName: "checkmark.circle.fill"),
            ChoiceItem(label: "no", symbolName: "xmark.circle.fill"),
            ChoiceItem(label: "all done", symbolName: "stop.circle.fill"),
        ]),
        BoardPage(name: "Food", symbolName: "fork.knife", items: [
            ChoiceItem(label: "eat", symbolName: "fork.knife"),
            ChoiceItem(label: "drink", symbolName: "cup.and.saucer.fill"),
            ChoiceItem(label: "hungry", symbolName: "face.smiling"),
            ChoiceItem(label: "thirsty", symbolName: "drop.fill"),
            ChoiceItem(label: "more", symbolName: "plus.circle.fill"),
            ChoiceItem(label: "all done", symbolName: "stop.circle.fill"),
        ]),
        BoardPage(name: "Activities", symbolName: "gamecontroller.fill", items: [
            ChoiceItem(label: "play", symbolName: "gamecontroller.fill"),
            ChoiceItem(label: "music", symbolName: "music.note"),
            ChoiceItem(label: "tv", symbolName: "tv.fill"),
            ChoiceItem(label: "outside", symbolName: "sun.max.fill"),
            ChoiceItem(label: "book", symbolName: "book.fill"),
            ChoiceItem(label: "bed", symbolName: "bed.double.fill"),
        ]),
    ]
}