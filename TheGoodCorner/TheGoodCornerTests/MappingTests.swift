import XCTest
@testable import TheGoodCorner

final class MappingTests: XCTestCase {
    private let baseURL = URL(string: "http://localhost:8080")!

    private func dto(images: ListingDTO.ImagesDTO?) -> ListingDTO {
        ListingDTO(
            id: 1, title: "Bike", description: "Red", categoryID: 2, price: 140,
            creationDate: Date(timeIntervalSince1970: 0), isUrgent: true,
            imagesURL: images, siret: nil
        )
    }

    func testResolvesRelativeImagePaths() {
        let listing = Listing(
            dto: dto(images: .init(small: "/images/ad-small/a.jpg", thumb: "/images/ad-thumb/a.jpg")),
            baseURL: baseURL
        )

        XCTAssertEqual(listing.smallImageURL?.absoluteString, "http://localhost:8080/images/ad-small/a.jpg")
        XCTAssertEqual(listing.thumbImageURL?.absoluteString, "http://localhost:8080/images/ad-thumb/a.jpg")
        XCTAssertEqual(listing.categoryID, 2)
        XCTAssertTrue(listing.isUrgent)
    }

    func testMissingImagesMapToNil() {
        for images in [nil, ListingDTO.ImagesDTO(small: nil, thumb: "")] {
            let listing = Listing(dto: dto(images: images), baseURL: baseURL)

            XCTAssertNil(listing.smallImageURL)
            XCTAssertNil(listing.thumbImageURL)
        }
    }
}
