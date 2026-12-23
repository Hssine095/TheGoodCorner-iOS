import Combine

@MainActor
final class ListingsViewModel: ObservableObject {
    enum State {
        case loading, loaded, empty, error
    }

    @Published private(set) var state = State.loading
    @Published private(set) var listings: [Listing] = []
    @Published private(set) var categories: [Category] = []
    @Published private(set) var refreshFailed = false
    @Published var selectedCategoryID: Int?

    private let repository: ListingsRepository

    init(repository: ListingsRepository) {
        self.repository = repository
    }

    var filteredListings: [Listing] {
        guard let selectedCategoryID else { return listings }
        return listings.filter { $0.categoryID == selectedCategoryID }
    }

    func categoryName(for id: Int) -> String? {
        categories.first { $0.id == id }?.name
    }

    func load() async {
        refreshFailed = false
        // Keep the list on screen while reloading it.
        if state != .loaded {
            state = .loading
        }
        do {
            async let fetchedListings = repository.fetchListings(query: nil)
            async let fetchedCategories = repository.fetchCategories()
            (listings, categories) = try await (fetchedListings, fetchedCategories)
            state = listings.isEmpty ? .empty : .loaded
        } catch is CancellationError {
        } catch {
            if state == .loaded {
                refreshFailed = true
            } else {
                state = .error
            }
        }
    }
}
