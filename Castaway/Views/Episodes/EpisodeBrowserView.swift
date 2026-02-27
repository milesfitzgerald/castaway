import SwiftUI

struct EpisodeBrowserView: View {
    let podcast: Podcast
    @Environment(AudioPlayerService.self) private var audioPlayer
    @State private var viewModel = EpisodeBrowserViewModel()

    var body: some View {
        List {
            ForEach(viewModel.sortedEpisodes(podcast.episodes)) { episode in
                EpisodeRow(episode: episode)
            }
        }
        .listStyle(.plain)
        .navigationTitle(podcast.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.sortNewestFirst.toggle()
                } label: {
                    Image(systemName: viewModel.sortNewestFirst ? "arrow.down.circle" : "arrow.up.circle")
                }
            }
        }
    }
}
