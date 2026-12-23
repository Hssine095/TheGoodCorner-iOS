import XCTest
@testable import TheGoodCorner

@MainActor
final class ListingsViewModelTests: XCTestCase {
    func testFiltersByCategoryKeepingOrder() async {
        let viewModel = ListingsViewModel(repository: FakeListingsRepository(listings: .success([
            listing(id: 1, categoryID: 2),
            listing(id: 2, categoryID: 3),
            listing(id: 3, categoryID: 2)
        ])))
        await viewModel.load()

        viewModel.selectedCategoryID = 2
        XCTAssertEqual(viewModel.filteredListings.map(\.id), [1, 3])

        viewModel.selectedCategoryID = 9
        XCTAssertEqual(viewModel.filteredListings, [])

        viewModel.selectedCategoryID = nil
        XCTAssertEqual(viewModel.filteredListings.map(\.id), [1, 2, 3])
    }

    func testLoadingEndsInLoadedOrError() async {
        let repository = FakeListingsRepository(listings: .success([listing(id: 1)]))
        let success = ListingsViewModel(repository: repository)
        let failure = ListingsViewModel(repository: FakeListingsRepository(listings: .failure(APIError.badStatus(500))))
        XCTAssertEqual(success.state, .loading)
        XCTAssertEqual(failure.state, .loading)

        await success.load()
        await failure.load()

        XCTAssertEqual(success.state, .loaded)
        XCTAssertEqual(failure.state, .error)

        repository.listings = .failure(APIError.badStatus(500))
        await success.load()
        XCTAssertEqual(success.state, .loaded)
        XCTAssertEqual(success.listings.map(\.id), [1])
        XCTAssertTrue(success.refreshFailed)

        repository.listings = .success([listing(id: 2)])
        await success.load()
        XCTAssertEqual(success.listings.map(\.id), [2])
        XCTAssertFalse(success.refreshFailed)
    }

    func testShowsOnlyLastSearchResults() async {
        let repository = FakeListingsRepository(listings: .success([listing(id: 1)]))
        repository.searches = ["bi": [listing(id: 2)], "bike": [listing(id: 3)]]
        repository.heldQuery = "bi"
        repository.holding = expectation(description: "first search in flight")
        let viewModel = ListingsViewModel(repository: repository, searchDelay: .zero)

        viewModel.searchText = "bi"
        let first = Task { await viewModel.runSearch() }
        await fulfillment(of: [repository.holding!])
        viewModel.searchText = "bike"
        await viewModel.runSearch()
        repository.held?.resume()
        await first.value

        XCTAssertEqual(viewModel.filteredListings.map(\.id), [3])
    }

    private func listing(id: Int, categoryID: Int = 1) -> Listing {
        Listing(
            id: id, title: "Bike", description: "", categoryID: categoryID, price: 10,
            creationDate: Date(), isUrgent: false, smallImageURL: nil, thumbImageURL: nil, siret: nil
        )
    }
}

private final class FakeListingsRepository: ListingsRepository, @unchecked Sendable {
    var listings: Result<[Listing], Error>
    var searches: [String: [Listing]] = [:]
    var heldQuery: String?
    var holding: XCTestExpectation?
    var held: CheckedContinuation<Void, Never>?

    init(listings: Result<[Listing], Error>) {
        self.listings = listings
    }

    func fetchListings(query: String?) async throws -> [Listing] {
        guard let query else { return try listings.get() }
        if query == heldQuery {
            await withCheckedContinuation {
                held = $0
                holding?.fulfill()
            }
        }
        return searches[query] ?? []
    }

    func fetchCategories() async throws -> [TheGoodCorner.Category] {
        []
    }
}
