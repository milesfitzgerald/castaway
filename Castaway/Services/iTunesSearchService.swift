import Foundation

struct iTunesSearchResponse: Codable {
    let results: [iTunesResult]
}

struct iTunesResult: Codable, Identifiable {
    let trackId: Int
    let trackName: String
    let artistName: String?
    let feedUrl: String?
    let artworkUrl600: String?
    let primaryGenreName: String?

    var id: Int { trackId }
}

struct iTunesSearchService {
    func search(query: String) async throws -> [iTunesResult] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }
        var components = URLComponents(string: "https://itunes.apple.com/search")!
        components.queryItems = [
            URLQueryItem(name: "term", value: query),
            URLQueryItem(name: "media", value: "podcast"),
            URLQueryItem(name: "entity", value: "podcast"),
            URLQueryItem(name: "limit", value: "25")
        ]
        guard let url = components.url else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(iTunesSearchResponse.self, from: data)
        return response.results.filter { $0.feedUrl != nil }
    }
}
