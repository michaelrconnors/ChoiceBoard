import SwiftUI

@main
struct ChoiceBoardApp: App {
    @StateObject private var store: BoardStore

    init() {
        _store = StateObject(wrappedValue: BoardStore())
    }

    var body: some Scene {
        WindowGroup {
            BoardGridView()
                .environmentObject(store)
        }
    }
}