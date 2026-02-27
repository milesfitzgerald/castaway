import SwiftData
import Foundation

@Model
final class ChatMessage {
    var id: UUID
    var role: String      // "user" or "assistant"
    var content: String
    var timestamp: Date
    var episodeGUID: String

    init(role: String, content: String, episodeGUID: String) {
        self.id = UUID()
        self.role = role
        self.content = content
        self.timestamp = Date()
        self.episodeGUID = episodeGUID
    }
}
