import SwiftData
import Foundation

@Model
final class Podcast {
    @Attribute(.unique) var feedURL: String
    var title: String
    var podcastDescription: String
    var artworkURL: String?
    var author: String?
    var subscribedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Episode.podcast)
    var episodes: [Episode] = []

    init(feedURL: String, title: String, podcastDescription: String = "",
         artworkURL: String? = nil, author: String? = nil) {
        self.feedURL = feedURL
        self.title = title
        self.podcastDescription = podcastDescription
        self.artworkURL = artworkURL
        self.author = author
        self.subscribedAt = Date()
    }
}
