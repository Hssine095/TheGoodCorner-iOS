nonisolated enum APIError: Error {
    case transport(Error)
    case badStatus(Int)
    case decoding(Error)
}
