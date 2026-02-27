import SwiftUI
import Observation

@Observable
final class EpisodeBrowserViewModel {
    var sortNewestFirst = true

    func sortedEpisodes(_ episodes: [Episode]) -> [Episode] {
        episodes.sorted {
            let a = $0.publishDate ?? .distantPast
            let b = $1.publishDate ?? .distantPast
            return sortNewestFirst ? a > b : a < b
        }
    }
}
