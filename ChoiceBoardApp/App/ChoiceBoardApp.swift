import SwiftUI

@main
struct ChoiceBoardApp: App {
    @StateObject private var store = BoardStore()
    @StateObject private var speech = SpeechService.shared

    var body: some Scene {
        WindowGroup {
            BoardGridView()
                .environmentObject(store)
                .environmentObject(speech)
        }
    }
}