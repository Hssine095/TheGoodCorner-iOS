import Foundation

nonisolated protocol ListingsRepository: Sendable {
    func fetchListings(query: String?) async throws -> [Listing]
    func fetchCategories() async throws -> [Category]
}

nonisolated struct LiveListingsRepository: ListingsRepository {
    var client: APIClient = URLSessionAPIClient()
    var baseURL = APIConfig.baseURL

    func fetchListings(query: String?) async throws -> [Listing] {
        let feed: ListingFeedDTO = try await client.get(.listings(query: query))
        return feed.items.map { Listing(dto: $0, baseURL: baseURL) }
    }

    func fetchCategories() async throws -> [Category] {
        let categories: [CategoryDTO] = try await client.get(.categories)
        return categories.map(Category.init)
    }
}
