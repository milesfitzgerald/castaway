import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class LibraryService {
    var isRefreshing = false
    var lastError: String?

    private let rssService = RSSService()

    func refreshAll(context: ModelContext) async {
        guard !isRefreshing else { return }
        isRefreshing = true
        lastError = nil
        defer { isRefreshing = false }

        let descriptor = FetchDescriptor<Podcast>()
        let podcasts = (try? context.fetch(descriptor)) ?? []
        let feedURLs = podcasts.map(\.feedURL)

        // Fetch all feeds concurrently (task group uses a local copy of rssService struct)
        let service = rssService
        typealias FeedResult = (url: String, episodes: [EpisodeMeta])
        let results: [FeedResult] = await withTaskGroup(of: FeedResult?.self) { group in
            for url in feedURLs {
                group.addTask {
                    guard let parsed = try? await service.fetchAndParse(urlString: url) else { return nil }
                    return (url, parsed.episodes)
                }
            }
            var collected: [FeedResult] = []
            for await item in group {
                if let item { collected.append(item) }
            }
            return collected
        }

        // Apply results back on main actor (we're already here)
        for result in results {
            let url = result.url
            let podDescriptor = FetchDescriptor<Podcast>(predicate: #Predicate { $0.feedURL == url })
            if let podcast = try? context.fetch(podDescriptor).first {
                upsertEpisodes(result.episodes, into: podcast, context: context)
            }
        }
        try? context.save()
    }

    func subscribe(to feedURL: String, context: ModelContext) async throws {
        let result = try await rssService.fetchAndParse(urlString: feedURL)
        let meta = result.podcast

        let url = feedURL
        let descriptor = FetchDescriptor<Podcast>(predicate: #Predicate { $0.feedURL == url })
        if let existing = try? context.fetch(descriptor).first {
            upsertEpisodes(result.episodes, into: existing, context: context)
            try context.save()
            return
        }

        let podcast = Podcast(
            feedURL: meta.feedURL,
            title: meta.title.isEmpty ? "Untitled Podcast" : meta.title,
            podcastDescription: meta.description,
            artworkURL: meta.artworkURL,
            author: meta.author
        )
        context.insert(podcast)
        upsertEpisodes(result.episodes, into: podcast, context: context)
        try context.save()
    }

    private func upsertEpisodes(_ metas: [EpisodeMeta], into podcast: Podcast, context: ModelContext) {
        let existingGUIDs = Set(podcast.episodes.map(\.guid))
        for meta in metas {
            guard !existingGUIDs.contains(meta.guid) else { continue }
            let episode = Episode(
                guid: meta.guid,
                title: meta.title.isEmpty ? "Untitled Episode" : meta.title,
                episodeDescription: meta.description,
                audioURL: meta.audioURL,
                publishDate: meta.publishDate,
                duration: meta.duration
            )
            episode.podcast = podcast
            context.insert(episode)
        }
    }
}
