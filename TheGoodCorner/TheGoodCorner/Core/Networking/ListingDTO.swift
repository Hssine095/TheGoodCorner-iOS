import Foundation

nonisolated struct ListingFeedDTO: Decodable {
    let items: [ListingDTO]
    let total: Int
    let page: Int
    let limit: Int
    let hasMore: Bool

    enum CodingKeys: String, CodingKey {
        case items, total, page, limit
        case hasMore = "has_more"
    }
}

nonisolated struct ListingDTO: Decodable {
    let id: Int
    let title: String
    let description: String
    let categoryID: Int
    let price: Double
    let creationDate: Date
    let isUrgent: Bool
    let imagesURL: ImagesDTO?
    let siret: String?

    struct ImagesDTO: Decodable {
        let small: String?
        let thumb: String?
    }

    enum CodingKeys: String, CodingKey {
        case id, title, description, price, siret
        case categoryID = "category_id"
        case creationDate = "creation_date"
        case isUrgent = "is_urgent"
        case imagesURL = "images_url"
    }
}
