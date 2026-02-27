import Foundation

enum ClaudeError: LocalizedError {
    case missingAPIKey
    case httpError(Int)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:   return "No API key set. Please add your key in Settings."
        case .httpError(let code): return "API error (HTTP \(code))."
        case .decodingError:   return "Failed to decode the AI response."
        }
    }
}

private struct StreamEvent: Decodable {
    let type: String
    let delta: Delta?

    struct Delta: Decodable {
        let type: String?
        let text: String?
    }
}

struct ClaudeService {
    private let baseURL = URL(string: "https://api.anthropic.com/v1/messages")!

    var apiKey: String {
        UserDefaults.standard.string(forKey: "claudeAPIKey") ?? ""
    }

    func stream(messages: [ChatMessage], systemPrompt: String) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    guard !apiKey.isEmpty else {
                        throw ClaudeError.missingAPIKey
                    }

                    var request = URLRequest(url: baseURL)
                    request.httpMethod = "POST"
                    request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
                    request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
                    request.setValue("application/json", forHTTPHeaderField: "content-type")
                    request.httpBody = try buildBody(messages: messages, systemPrompt: systemPrompt)

                    let (bytes, response) = try await URLSession.shared.bytes(for: request)

                    if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                        throw ClaudeError.httpError(http.statusCode)
                    }

                    for try await line in bytes.lines {
                        guard line.hasPrefix("data: ") else { continue }
                        let jsonString = String(line.dropFirst(6))
                        guard jsonString != "[DONE]" else { break }
                        guard let data = jsonString.data(using: .utf8),
                              let event = try? JSONDecoder().decode(StreamEvent.self, from: data),
                              event.type == "content_block_delta",
                              let text = event.delta?.text
                        else { continue }
                        continuation.yield(text)
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    private func buildBody(messages: [ChatMessage], systemPrompt: String) throws -> Data {
        let apiMessages: [[String: String]] = messages.map { ["role": $0.role, "content": $0.content] }
        let body: [String: Any] = [
            "model": "claude-haiku-4-5",
            "max_tokens": 1024,
            "stream": true,
            "system": systemPrompt,
            "messages": apiMessages
        ]
        return try JSONSerialization.data(withJSONObject: body)
    }

    static func buildSystemPrompt(for episode: Episode) -> String {
        let desc = episode.episodeDescription
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let truncated = desc.count > 2000 ? String(desc.prefix(2000)) + "…" : desc
        return """
        You are a helpful podcast companion. You help the listener understand, discuss, and reflect on podcast episodes.

        Currently playing: \(episode.title)
        Podcast: \(episode.podcast?.title ?? "Unknown")

        Episode description:
        \(truncated)

        Answer questions about this episode's topics, summarize content, or chat about what the listener is hearing. Be concise and conversational.
        """
    }
}
