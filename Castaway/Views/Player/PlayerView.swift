import SwiftUI

struct PlayerView: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    @Environment(\.dismiss) private var dismiss

    @State private var seekDragging = false
    @State private var seekPosition: Double = 0
    @State private var showChat = false

    var progress: Double {
        guard audioPlayer.duration > 0 else { return 0 }
        return audioPlayer.currentTime / audioPlayer.duration
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer()

                // Artwork
                AsyncImage(url: URL(string: audioPlayer.currentEpisode?.podcast?.artworkURL ?? "")) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().aspectRatio(contentMode: .fit)
                    default:
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.quaternary)
                            .overlay {
                                Image(systemName: "headphones")
                                    .font(.system(size: 60))
                                    .foregroundStyle(.secondary)
                            }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.2), radius: 20, y: 8)
                .padding(.horizontal, 32)
                .frame(maxHeight: 320)

                Spacer().frame(height: 32)

                // Episode info
                VStack(spacing: 4) {
                    Text(audioPlayer.currentEpisode?.title ?? "")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                    Text(audioPlayer.currentEpisode?.podcast?.title ?? "")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 32)

                Spacer().frame(height: 24)

                // Scrubber
                VStack(spacing: 4) {
                    Slider(
                        value: seekDragging ? $seekPosition : .init(
                            get: { progress },
                            set: { seekPosition = $0 }
                        ),
                        in: 0...1
                    ) { editing in
                        seekDragging = editing
                        if !editing {
                            audioPlayer.seek(to: seekPosition)
                        }
                    }
                    .tint(.primary)

                    HStack {
                        Text(audioPlayer.currentTime.formattedDuration)
                        Spacer()
                        if audioPlayer.duration > 0 {
                            Text("-" + (audioPlayer.duration - audioPlayer.currentTime).formattedDuration)
                        }
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 32)

                Spacer().frame(height: 24)

                // Main controls
                HStack(spacing: 44) {
                    Button { audioPlayer.skip(by: -15) } label: {
                        Image(systemName: "gobackward.15").font(.title)
                    }

                    Button { audioPlayer.togglePlayPause() } label: {
                        if audioPlayer.isLoading {
                            ProgressView()
                                .frame(width: 64, height: 64)
                        } else {
                            Image(systemName: audioPlayer.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.system(size: 64))
                        }
                    }

                    Button { audioPlayer.skip(by: 15) } label: {
                        Image(systemName: "goforward.15").font(.title)
                    }
                }
                .foregroundStyle(.primary)

                Spacer().frame(height: 32)

                // AI Chat button
                if let episode = audioPlayer.currentEpisode {
                    Button {
                        audioPlayer.pause()
                        showChat = true
                    } label: {
                        Label("Chat About This Episode", systemImage: "bubble.left.and.bubble.right")
                            .font(.subheadline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(.blue.opacity(0.12))
                            .foregroundStyle(.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal, 32)
                    .sheet(isPresented: $showChat) {
                        ChatView(episode: episode)
                    }
                }

                Spacer().frame(height: 24)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.down")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}
