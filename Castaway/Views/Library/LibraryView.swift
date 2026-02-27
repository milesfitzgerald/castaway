import SwiftUI
import SwiftData

struct LibraryView: View {
    @Environment(LibraryService.self) private var libraryService
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Podcast.subscribedAt, order: .reverse) private var podcasts: [Podcast]

    @State private var viewModel = LibraryViewModel()

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if podcasts.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(podcasts) { podcast in
                                NavigationLink(destination: EpisodeBrowserView(podcast: podcast)) {
                                    PodcastGridCell(podcast: podcast)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        viewModel.unsubscribe(podcast: podcast, context: modelContext)
                                    } label: {
                                        Label("Unsubscribe", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    }
                    .refreshable {
                        await viewModel.refresh(using: libraryService, context: modelContext)
                    }
                }
            }
            .navigationTitle("Library")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showAddFeed = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddFeed) {
                AddFeedSheet()
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil), actions: {
                Button("OK") { viewModel.errorMessage = nil }
            }, message: {
                Text(viewModel.errorMessage ?? "")
            })
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No Podcasts Yet")
                .font(.title2.bold())
            Text("Tap + to search for or add a podcast feed.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
