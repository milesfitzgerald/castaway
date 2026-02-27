import SwiftUI
import SwiftData

struct ChatView: View {
    let episode: Episode
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel = ChatViewModel()
    @Query private var allMessages: [ChatMessage]

    private var messages: [ChatMessage] {
        allMessages
            .filter { $0.episodeGUID == episode.guid }
            .sorted { $0.timestamp < $1.timestamp }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(messages) { msg in
                                ChatBubble(message: msg)
                                    .id(msg.id)
                            }
                            // Streaming bubble
                            if viewModel.isStreaming && !viewModel.streamingText.isEmpty {
                                ChatBubble(role: "assistant", text: viewModel.streamingText + "▌")
                                    .id("streaming")
                            }
                            if let error = viewModel.errorMessage {
                                Label(error, systemImage: "exclamationmark.circle")
                                    .foregroundStyle(.red)
                                    .font(.caption)
                                    .padding(.horizontal, 16)
                            }
                        }
                        .padding(.vertical, 12)
                    }
                    .onChange(of: messages.count) { _, _ in
                        withAnimation { proxy.scrollTo(messages.last?.id, anchor: .bottom) }
                    }
                    .onChange(of: viewModel.streamingText) { _, _ in
                        proxy.scrollTo("streaming", anchor: .bottom)
                    }
                }

                Divider()

                // Input bar
                HStack(spacing: 8) {
                    TextField("Ask about this episode…", text: $viewModel.inputText, axis: .vertical)
                        .lineLimit(1...5)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 20))

                    Button {
                        Task {
                            await viewModel.sendMessage(
                                episode: episode,
                                context: modelContext,
                                existingMessages: messages
                            )
                        }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(viewModel.inputText.isEmpty || viewModel.isStreaming ? .secondary : .blue)
                    }
                    .disabled(viewModel.inputText.isEmpty || viewModel.isStreaming)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .navigationTitle(episode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
