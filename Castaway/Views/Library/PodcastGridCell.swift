import SwiftUI

struct PodcastGridCell: View {
    let podcast: Podcast

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AsyncImage(url: URL(string: podcast.artworkURL ?? "")) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(1, contentMode: .fill)
                case .failure, .empty:
                    RoundedRectangle(cornerRadius: 10)
                        .fill(.quaternary)
                        .overlay {
                            Image(systemName: "headphones")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                        }
                @unknown default:
                    RoundedRectangle(cornerRadius: 10).fill(.quaternary)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .aspectRatio(1, contentMode: .fit)

            Text(podcast.title)
                .font(.caption.bold())
                .lineLimit(2)
                .foregroundStyle(.primary)

            if let author = podcast.author, !author.isEmpty {
                Text(author)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}
