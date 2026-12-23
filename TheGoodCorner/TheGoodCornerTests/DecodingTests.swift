import XCTest
@testable import TheGoodCorner

final class DecodingTests: XCTestCase {
    func testDecodesNullImagesAndOptionalSiret() async throws {
        let client = URLSessionAPIClient.stub(body: """
        {"total": 3, "page": 1, "limit": 3, "has_more": false, "items": [
          {"id": 1, "title": "Bike", "description": "Red", "category_id": 2, "price": 140.5,
           "creation_date": "2019-11-05T15:56:59Z", "is_urgent": true,
           "images_url": {"small": null, "thumb": null}, "siret": "123 323 002"},
          {"id": 2, "title": "Sofa", "description": "Blue", "category_id": 3, "price": 10,
           "creation_date": "2019-11-05T15:56:59Z", "is_urgent": false, "images_url": null},
          {"id": 3, "title": "Lamp", "description": "Old", "category_id": 3, "price": 5,
           "creation_date": "2019-11-05T15:56:59Z", "is_urgent": false}
        ]}
        """)

        let feed: ListingFeedDTO = try await client.get(.listings())

        XCTAssertEqual(feed.items.map(\.siret), ["123 323 002", nil, nil])
        XCTAssertNil(feed.items[0].imagesURL?.small)
        XCTAssertNil(feed.items[1].imagesURL)
        XCTAssertNil(feed.items[2].imagesURL)
        XCTAssertEqual(feed.items[0].price, 140.5)
        XCTAssertEqual(feed.items[0].creationDate, Date(timeIntervalSince1970: 1_572_969_419))
        XCTAssertFalse(feed.hasMore)
    }
}
