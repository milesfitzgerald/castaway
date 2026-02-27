import SwiftUI
import SwiftData
import Observation

@Observable
final class SearchViewModel {
    var query = ""
    var results: [iTunesResult] = []
    var isSearching = false
    var errorMessage: String?
    var subscribingIDs = Set<Int>()

    private let service = iTunesSearchService()

    func performSearch() async {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            results = []
            return
        }
        isSearching = true
        errorMessage = nil
        defer { isSearching = false }
        do {
            results = try await service.search(query: query)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func subscribe(to result: iTunesResult, libraryService: LibraryService, context: ModelContext) async {
        guard let feedURL = result.feedUrl else { return }
        subscribingIDs.insert(result.id)
        defer { subscribingIDs.remove(result.id) }
        do {
            try await libraryService.subscribe(to: feedURL, context: context)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func isSubscribed(result: iTunesResult, podcasts: [Podcast]) -> Bool {
        guard let feedURL = result.feedUrl else { return false }
        return podcasts.contains { $0.feedURL == feedURL }
    }
}
