import Foundation

nonisolated struct Listing: Identifiable, Equatable {
    let id: Int
    let title: String
    let description: String
    let categoryID: Int
    let price: Double
    let creationDate: Date
    let isUrgent: Bool
    let smallImageURL: URL?
    let thumbImageURL: URL?
    let siret: String?
}

extension Listing {
    nonisolated init(dto: ListingDTO, baseURL: URL) {
        func resolve(_ path: String?) -> URL? {
            guard let path, !path.isEmpty else { return nil }
            return URL(string: path, relativeTo: baseURL)?.absoluteURL
        }

        self.init(
            id: dto.id,
            title: dto.title,
            description: dto.description,
            categoryID: dto.categoryID,
            price: dto.price,
            creationDate: dto.creationDate,
            isUrgent: dto.isUrgent,
            smallImageURL: resolve(dto.imagesURL?.small),
            thumbImageURL: resolve(dto.imagesURL?.thumb),
            siret: dto.siret
        )
    }
}
