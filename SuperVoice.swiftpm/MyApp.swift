import SwiftUI

@main
struct SuperVoiceApp: App {
    @StateObject private var store = AppStore()
    @StateObject private var speech = SpeechService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(speech)
        }
    }
}
