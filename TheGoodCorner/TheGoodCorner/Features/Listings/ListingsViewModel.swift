import Combine
import Foundation

@MainActor
final class ListingsViewModel: ObservableObject {
    enum State {
        case loading, loaded, empty, error
    }

    enum Search {
        case idle, searching, results([Listing]), failed
    }

    @Published private(set) var state = State.loading
    @Published private(set) var search = Search.idle
    @Published var searchText = ""
    @Published private(set) var listings: [Listing] = []
    @Published private(set) var categories: [Category] = []
    @Published private(set) var refreshFailed = false
    @Published var selectedCategoryID: Int?

    private let repository: ListingsRepository
    private let searchDelay: Duration

    init(repository: ListingsRepository, searchDelay: Duration = .milliseconds(300)) {
        self.repository = repository
        self.searchDelay = searchDelay
    }

    var query: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var filteredListings: [Listing] {
        let source: [Listing] = switch search {
        case .idle: listings
        case .results(let results): results
        case .searching, .failed: []
        }
        guard let selectedCategoryID else { return source }
        return source.filter { $0.categoryID == selectedCategoryID }
    }

    func categoryName(for id: Int) -> String? {
        categories.first { $0.id == id }?.name
    }

    func runSearch() async {
        let term = query
        guard !term.isEmpty else {
            search = .idle
            return
        }
        search = .searching
        do {
            try await Task.sleep(for: searchDelay)
            let results = try await repository.fetchListings(query: term)
            // A newer search owns the screen now.
            guard term == query else { return }
            search = .results(results)
        } catch is CancellationError {
        } catch {
            guard term == query else { return }
            search = .failed
        }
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
