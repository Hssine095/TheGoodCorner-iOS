import XCTest
@testable import TheGoodCorner

final class APIClientTests: XCTestCase {
    func testBadStatus() async {
        await assertFailure(of: .stub(status: 500, body: "[]")) { error in
            guard case .badStatus(500) = error else { return false }
            return true
        }
    }

    func testUnexpectedBody() async {
        await assertFailure(of: .stub(body: "{}")) { error in
            guard case .decoding = error else { return false }
            return true
        }
    }

    func testTransportFailure() async {
        let client = URLSessionAPIClient(transport: { _ in throw URLError(.cannotConnectToHost) })

        await assertFailure(of: client) { error in
            guard case .transport = error else { return false }
            return true
        }
    }

    private func assertFailure(of client: URLSessionAPIClient, matches: (APIError) -> Bool) async {
        do {
            let _: [CategoryDTO] = try await client.get(.categories)
            XCTFail("Expected an error")
        } catch let error as APIError {
            XCTAssertTrue(matches(error), "Unexpected \(error)")
        } catch {
            XCTFail("Unexpected \(error)")
        }
    }
}
