import XCTest
@testable import ChoiceBoardApp

/// Tests for the core board logic: models, persistence round-trips,
/// and BoardStore editing operations. These run on the simulator and
/// protect the app's behavior as it grows.
final class BoardLogicTests: XCTestCase {

    // MARK: - ChoiceItem

    func testSpeechTextFallsBackToLabel() {
        let item = ChoiceItem(label: "snuggle")
        XCTAssertEqual(item.speechText, "snuggle")

        let overridden = ChoiceItem(label: "snuggle", spokenText: "I want a snuggle")
        XCTAssertEqual(overridden.speechText, "I want a snuggle")
    }

    func testChoiceItemIdentityIsStableAcrossEdits() {
        var item = ChoiceItem(label: "more")
        let originalID = item.id
        item.label = "even more"
        XCTAssertEqual(item.id, originalID, "Editing a tile must keep its identity")
    }

    // MARK: - Export / import round-trip

    @MainActor
    func testExportImportRoundTripPreservesBoards() throws {
        let pages = [
            BoardPage(name: "My Words", symbolName: "star.fill", items: [
                ChoiceItem(label: "snuggle", symbolName: "heart.fill", spokenText: "snuggle"),
                ChoiceItem(label: "read a book", symbolName: "book.fill"),
            ]),
            BoardPage(name: "Feelings", items: [
                ChoiceItem(label: "happy"),
                ChoiceItem(label: "help", spokenText: "I need help"),
            ]),
        ]

        let data = try XCTUnwrap(BoardFileService.exportData(pages: pages))
        let imported = try XCTUnwrap(BoardFileService.importData(data))

        XCTAssertEqual(imported, pages, "Round-trip must preserve pages, items, and IDs")
    }

    @MainActor
    func testImportRejectsGarbageData() {
        let garbage = Data("not json at all".utf8)
        XCTAssertNil(BoardFileService.importData(garbage))
    }

    @MainActor
    func testImportRejectsEmptyData() {
        XCTAssertNil(BoardFileService.importData(Data()))
    }

    // MARK: - BoardStore editing

    @MainActor
    func testUpsertAddsThenUpdatesInPlace() {
        let store = BoardStore()
        store.pages = [BoardPage(name: "Test", items: [])]

        let item = ChoiceItem(label: "more")
        store.upsert(item, inPage: 0)
        XCTAssertEqual(store.pages[0].items.count, 1)

        var edited = item
        edited.label = "even more"
        store.upsert(edited, inPage: 0)
        XCTAssertEqual(store.pages[0].items.count, 1, "Upsert with same ID must not duplicate")
        XCTAssertEqual(store.pages[0].items.first?.label, "even more")
    }

    @MainActor
    func testUpsertIgnoresInvalidPageIndex() {
        let store = BoardStore()
        store.pages = [BoardPage(name: "Test", items: [])]
        store.upsert(ChoiceItem(label: "x"), inPage: 99)
        XCTAssertTrue(store.pages[0].items.isEmpty)
    }

    @MainActor
    func testDeleteRemovesOnlyTheTargetItem() {
        let store = BoardStore()
        let keep = ChoiceItem(label: "keep")
        let remove = ChoiceItem(label: "remove")
        store.pages = [BoardPage(name: "Test", items: [keep, remove])]

        store.delete(remove, fromPage: 0)
        XCTAssertEqual(store.pages[0].items.map(\.label), ["keep"])
    }

    @MainActor
    func testMoveTransfersItemBetweenPages() {
        let store = BoardStore()
        let item = ChoiceItem(label: "mover")
        store.pages = [
            BoardPage(name: "A", items: [item]),
            BoardPage(name: "B", items: []),
        ]

        store.move(item, from: 0, to: 1)
        XCTAssertTrue(store.pages[0].items.isEmpty)
        XCTAssertEqual(store.pages[1].items.map(\.label), ["mover"])
    }

    @MainActor
    func testDeletePageKeepsAtLeastOnePage() {
        let store = BoardStore()
        let only = BoardPage(name: "Only", items: [])
        store.pages = [only, BoardPage(name: "Second", items: [])]

        store.deletePage(only.id)
        XCTAssertEqual(store.pages.count, 1)

        store.deletePage(store.pages[0].id)
        XCTAssertEqual(store.pages.count, 1, "Must never delete the last page")
    }

    @MainActor
    func testDeletePageClampsCurrentPageIndex() {
        let store = BoardStore()
        store.pages = [
            BoardPage(name: "A", items: []),
            BoardPage(name: "B", items: []),
            BoardPage(name: "C", items: []),
        ]
        store.currentPageIndex = 2

        store.deletePage(store.pages[1].id) // delete middle page
        XCTAssertEqual(store.currentPageIndex, 1, "Index must stay in range after deletion")
        XCTAssertNotNil(store.currentPage)
    }

    @MainActor
    func testMessageBufferAccumulatesAndClears() {
        let store = BoardStore()
        store.pages = [BoardPage(name: "Test", items: [])]

        store.select(ChoiceItem(label: "I"))
        store.select(ChoiceItem(label: "want", spokenText: "I want"))
        XCTAssertEqual(store.messageBuffer.map(\.speechText), ["I", "I want"])

        store.clearMessage()
        XCTAssertTrue(store.messageBuffer.isEmpty)
    }

    @MainActor
    func testCurrentPageIndexIsAlwaysClamped() {
        let store = BoardStore()
        store.pages = [BoardPage(name: "Only", items: [])]
        store.currentPageIndex = 50
        XCTAssertNotNil(store.currentPage, "currentPage must survive an out-of-range index")
    }

    // MARK: - Persistence

    func testPagesSurviveJSONEncodeDecode() throws {
        let pages = [BoardPage(name: "Persisted", items: [ChoiceItem(label: "hello")])]
        let data = try XCTUnwrap(try? JSONEncoder().encode(pages))
        let decoded = try XCTUnwrap(try? JSONDecoder().decode([BoardPage].self, from: data))
        XCTAssertEqual(decoded, pages)
    }
}