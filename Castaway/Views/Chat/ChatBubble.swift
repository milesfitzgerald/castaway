import SwiftUI

struct ChatBubble: View {
    let role: String
    let text: String

    init(message: ChatMessage) {
        self.role = message.role
        self.text = message.content
    }

    init(role: String, text: String) {
        self.role = role
        self.text = text
    }

    private var isUser: Bool { role == "user" }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 60) }

            Text(text)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isUser ? Color.blue : Color(.secondarySystemBackground))
                .foregroundStyle(isUser ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .textSelection(.enabled)

            if !isUser { Spacer(minLength: 60) }
        }
        .padding(.horizontal, 12)
    }
}
