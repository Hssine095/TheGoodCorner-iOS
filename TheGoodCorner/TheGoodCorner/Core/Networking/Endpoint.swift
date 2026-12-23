import Foundation

nonisolated struct Endpoint {
    let path: String
    var queryItems: [URLQueryItem] = []

    static let categories = Endpoint(path: "categories")

    static func listings(query: String? = nil) -> Endpoint {
        let term = query?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return Endpoint(
            path: "listings",
            queryItems: term.isEmpty ? [] : [URLQueryItem(name: "query", value: term)]
        )
    }

    func urlRequest(baseURL: URL) -> URLRequest {
        var components = URLComponents(url: baseURL.appending(path: path), resolvingAgainstBaseURL: false)!
        if !queryItems.isEmpty {
            components.queryItems = queryItems
            // The server reads a literal "+" as a space.
            components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        }
        return URLRequest(url: components.url!)
    }
}
