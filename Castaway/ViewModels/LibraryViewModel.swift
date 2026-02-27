import SwiftUI
import SwiftData
import Observation

@Observable
@MainActor
final class LibraryViewModel {
    var errorMessage: String?
    var showAddFeed = false

    func refresh(using libraryService: LibraryService, context: ModelContext) async {
        await libraryService.refreshAll(context: context)
        if let err = libraryService.lastError {
            errorMessage = err
        }
    }

    func unsubscribe(podcast: Podcast, context: ModelContext) {
        context.delete(podcast)
        try? context.save()
    }
}
