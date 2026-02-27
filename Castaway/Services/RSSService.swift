import Foundation

enum RSSError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case parseError
    case noAudioEpisodes

    var errorDescription: String? {
        switch self {
        case .invalidURL:       return "The feed URL is invalid."
        case .networkError(let e): return "Network error: \(e.localizedDescription)"
        case .parseError:       return "Failed to parse the RSS feed."
        case .noAudioEpisodes:  return "No audio episodes found in this feed."
        }
    }
}

struct RSSService {
    func fetchAndParse(urlString: String) async throws -> (podcast: PodcastMeta, episodes: [EpisodeMeta]) {
        guard let url = URL(string: urlString) else { throw RSSError.invalidURL }

        let data: Data
        do {
            let (d, _) = try await URLSession.shared.data(from: url)
            data = d
        } catch {
            throw RSSError.networkError(error)
        }

        let parser = RSSParser(feedURL: urlString)
        guard parser.parse(data: data) else { throw RSSError.parseError }
        return (parser.podcastMeta, parser.episodes)
    }
}
