import SwiftUI

struct AddFeedSheet: View {
    @Environment(LibraryService.self) private var libraryService
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var feedURL = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("https://feeds.example.com/podcast.rss", text: $feedURL)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("RSS Feed URL")
                } footer: {
                    Text("Paste a direct RSS or Atom feed URL to subscribe.")
                }

                if let error = errorMessage {
                    Section {
                        Label(error, systemImage: "exclamationmark.circle")
                            .foregroundStyle(.red)
                            .font(.callout)
                    }
                }
            }
            .navigationTitle("Add Feed")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Button("Subscribe") {
                            Task { await subscribe() }
                        }
                        .disabled(feedURL.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
    }

    private func subscribe() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await libraryService.subscribe(to: feedURL.trimmingCharacters(in: .whitespaces), context: modelContext)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
