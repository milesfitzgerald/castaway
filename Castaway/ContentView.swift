import SwiftUI

struct ContentView: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    @State private var showFullPlayer = false
    @State private var selectedTab: Tab = .library

    enum Tab { case library, search, settings }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                LibraryView()
                    .tabItem { Label("Library", systemImage: "books.vertical.fill") }
                    .tag(Tab.library)

                SearchView()
                    .tabItem { Label("Search", systemImage: "magnifyingglass") }
                    .tag(Tab.search)

                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gear") }
                    .tag(Tab.settings)
            }
            .safeAreaInset(edge: .bottom) {
                if audioPlayer.currentEpisode != nil {
                    Color.clear.frame(height: 64)
                }
            }

            if audioPlayer.currentEpisode != nil {
                MiniPlayerView(showFullPlayer: $showFullPlayer)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: audioPlayer.currentEpisode != nil)
        .sheet(isPresented: $showFullPlayer) {
            PlayerView()
        }
    }
}
