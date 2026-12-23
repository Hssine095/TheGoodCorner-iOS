import Foundation

nonisolated protocol APIClient: Sendable {
    func get<Response: Decodable>(_ endpoint: Endpoint) async throws -> Response
}

nonisolated struct URLSessionAPIClient: APIClient {
    typealias Transport = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    var baseURL = APIConfig.baseURL
    var transport: Transport = { try await URLSession.shared.data(for: $0) }

    func get<Response: Decodable>(_ endpoint: Endpoint) async throws -> Response {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await transport(endpoint.urlRequest(baseURL: baseURL))
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw APIError.transport(error)
        }

        if let status = (response as? HTTPURLResponse)?.statusCode, !(200..<300).contains(status) {
            throw APIError.badStatus(status)
        }

        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }
}
