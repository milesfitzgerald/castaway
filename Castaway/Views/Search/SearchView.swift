import SwiftUI
import SwiftData

struct SearchView: View {
    @Environment(LibraryService.self) private var libraryService
    @Environment(\.modelContext) private var modelContext
    @Query private var podcasts: [Podcast]

    @State private var viewModel = SearchViewModel()
    @State private var showAddFeed = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isSearching {
                    ProgressView("Searching…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.results.isEmpty && !viewModel.query.isEmpty {
                    ContentUnavailableView.search(text: viewModel.query)
                } else {
                    List(viewModel.results) { result in
                        SearchResultRow(
                            result: result,
                            isSubscribed: viewModel.isSubscribed(result: result, podcasts: podcasts),
                            isSubscribing: viewModel.subscribingIDs.contains(result.id)
                        ) {
                            Task {
                                await viewModel.subscribe(
                                    to: result,
                                    libraryService: libraryService,
                                    context: modelContext
                                )
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Search")
            .searchable(text: $viewModel.query, prompt: "Search podcasts…")
            .task(id: viewModel.query) {
                try? await Task.sleep(for: .milliseconds(400))
                await viewModel.performSearch()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddFeed = true
                    } label: {
                        Image(systemName: "link.badge.plus")
                    }
                }
            }
            .sheet(isPresented: $showAddFeed) {
                AddFeedSheet()
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil), actions: {
                Button("OK") { viewModel.errorMessage = nil }
            }, message: {
                Text(viewModel.errorMessage ?? "")
            })
        }
    }
}
