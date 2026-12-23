import Foundation
@testable import TheGoodCorner

extension URLSessionAPIClient {
    static func stub(status: Int = 200, body: String) -> URLSessionAPIClient {
        URLSessionAPIClient(transport: { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (Data(body.utf8), response)
        })
    }
}
