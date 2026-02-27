import SwiftUI

struct MiniPlayerView: View {
    @Binding var showFullPlayer: Bool
    @Environment(AudioPlayerService.self) private var audioPlayer

    var progress: Double {
        guard audioPlayer.duration > 0 else { return 0 }
        return audioPlayer.currentTime / audioPlayer.duration
    }

    var body: some View {
        VStack(spacing: 0) {
            // Progress strip
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(.quaternary).frame(height: 2)
                    Rectangle()
                        .fill(.blue)
                        .frame(width: geo.size.width * progress, height: 2)
                }
            }
            .frame(height: 2)

            HStack(spacing: 12) {
                // Artwork
                AsyncImage(url: URL(string: audioPlayer.currentEpisode?.podcast?.artworkURL ?? "")) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().aspectRatio(contentMode: .fill)
                    default:
                        RoundedRectangle(cornerRadius: 6)
                            .fill(.quaternary)
                            .overlay { Image(systemName: "headphones").foregroundStyle(.secondary) }
                    }
                }
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 6))

                // Title
                VStack(alignment: .leading, spacing: 2) {
                    Text(audioPlayer.currentEpisode?.title ?? "")
                        .font(.caption.bold())
                        .lineLimit(1)
                    Text(audioPlayer.currentEpisode?.podcast?.title ?? "")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                // Controls
                HStack(spacing: 16) {
                    Button {
                        audioPlayer.skip(by: -15)
                    } label: {
                        Image(systemName: "gobackward.15")
                            .font(.title3)
                    }

                    Button {
                        audioPlayer.togglePlayPause()
                    } label: {
                        if audioPlayer.isLoading {
                            ProgressView().tint(.primary)
                        } else {
                            Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                                .font(.title2)
                        }
                    }

                    Button {
                        audioPlayer.skip(by: 15)
                    } label: {
                        Image(systemName: "goforward.15")
                            .font(.title3)
                    }
                }
                .foregroundStyle(.primary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(height: 62)
        }
        .background(.ultraThinMaterial)
        .contentShape(Rectangle())
        .onTapGesture {
            showFullPlayer = true
        }
    }
}
