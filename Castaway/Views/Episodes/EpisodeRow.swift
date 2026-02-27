import SwiftUI

struct EpisodeRow: View {
    let episode: Episode
    @Environment(AudioPlayerService.self) private var audioPlayer

    var isCurrentEpisode: Bool {
        audioPlayer.currentEpisode?.guid == episode.guid
    }

    var body: some View {
        HStack(spacing: 12) {
            // Play/pause button
            Button {
                if isCurrentEpisode {
                    audioPlayer.togglePlayPause()
                } else {
                    audioPlayer.play(episode: episode)
                }
            } label: {
                Image(systemName: isCurrentEpisode && audioPlayer.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(isCurrentEpisode ? .blue : .primary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(episode.title)
                    .font(.subheadline.bold())
                    .lineLimit(2)
                    .foregroundStyle(episode.isPlayed ? .secondary : .primary)

                HStack(spacing: 8) {
                    if let date = episode.publishDate {
                        Text(date.formattedPublishDate)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let dur = episode.duration {
                        Text("·")
                            .foregroundStyle(.secondary)
                        Text(dur.formattedDuration)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if episode.playbackPosition > 0 && !episode.isPlayed {
                        Text("·")
                            .foregroundStyle(.secondary)
                        Text("In Progress")
                            .font(.caption)
                            .foregroundStyle(.blue)
                    }
                }
            }
            Spacer()
        }
        .padding(.vertical, 4)
        .listRowBackground(isCurrentEpisode ? Color.blue.opacity(0.05) : Color.clear)
    }
}
