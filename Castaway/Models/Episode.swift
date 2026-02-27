import SwiftData
import Foundation

@Model
final class Episode {
    @Attribute(.unique) var guid: String
    var title: String
    var episodeDescription: String
    var audioURL: String
    var publishDate: Date?
    var duration: TimeInterval?
    var playbackPosition: TimeInterval = 0
    var isPlayed: Bool = false

    var podcast: Podcast?

    init(guid: String, title: String, episodeDescription: String = "",
         audioURL: String, publishDate: Date? = nil, duration: TimeInterval? = nil) {
        self.guid = guid
        self.title = title
        self.episodeDescription = episodeDescription
        self.audioURL = audioURL
        self.publishDate = publishDate
        self.duration = duration
    }
}
