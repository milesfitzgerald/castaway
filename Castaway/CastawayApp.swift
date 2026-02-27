import SwiftUI
import SwiftData

@main
struct CastawayApp: App {
    @State private var audioPlayer = AudioPlayerService()
    @State private var libraryService = LibraryService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(audioPlayer)
                .environment(libraryService)
        }
        .modelContainer(for: [Podcast.self, Episode.self, ChatMessage.self])
    }
}
