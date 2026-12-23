import XCTest
@testable import TheGoodCorner

final class EndpointTests: XCTestCase {
    private let baseURL = URL(string: "http://localhost:8080")!

    private func url(for endpoint: Endpoint) -> String? {
        endpoint.urlRequest(baseURL: baseURL).url?.absoluteString
    }

    func testBuildsPaths() {
        XCTAssertEqual(url(for: .listings()), "http://localhost:8080/listings")
        XCTAssertEqual(url(for: .categories), "http://localhost:8080/categories")
    }

    func testEncodesQuery() {
        XCTAssertEqual(
            url(for: .listings(query: "vélo & c++")),
            "http://localhost:8080/listings?query=v%C3%A9lo%20%26%20c%2B%2B"
        )
    }

    func testOmitsBlankQuery() {
        XCTAssertEqual(url(for: .listings(query: "")), "http://localhost:8080/listings")
        XCTAssertEqual(url(for: .listings(query: "   ")), "http://localhost:8080/listings")
    }
}
