import SwiftUI
import SwiftData
import Observation

@Observable
final class ChatViewModel {
    var inputText = ""
    var isStreaming = false
    var errorMessage: String?
    var streamingText = ""

    private let claude = ClaudeService()

    func sendMessage(episode: Episode, context: ModelContext, existingMessages: [ChatMessage]) async {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isStreaming else { return }
        inputText = ""

        // Insert user message
        let userMsg = ChatMessage(role: "user", content: text, episodeGUID: episode.guid)
        context.insert(userMsg)

        // Build messages array for API (existing history + new user message)
        var apiMessages = existingMessages
        apiMessages.append(userMsg)

        let systemPrompt = ClaudeService.buildSystemPrompt(for: episode)
        isStreaming = true
        streamingText = ""
        errorMessage = nil

        // Placeholder assistant message that we'll update as chunks arrive
        let assistantMsg = ChatMessage(role: "assistant", content: "", episodeGUID: episode.guid)
        context.insert(assistantMsg)

        do {
            for try await chunk in claude.stream(messages: apiMessages, systemPrompt: systemPrompt) {
                streamingText += chunk
                assistantMsg.content = streamingText
            }
        } catch {
            errorMessage = error.localizedDescription
            context.delete(assistantMsg)
        }

        isStreaming = false
        streamingText = ""
        try? context.save()
    }
}
