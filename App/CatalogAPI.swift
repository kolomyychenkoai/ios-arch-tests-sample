import Foundation

enum APIError: Error {
    case http(Int)
    case network
    case decoding

    var userMessage: String {
        switch self {
        case .http(404): "Not found"
        case .http(let code): "Server error (\(code))"
        case .network: "No connection"
        case .decoding: "Unexpected response"
        }
    }
}

struct CatalogAPI {
    var baseURL = URL(string: "https://catalog.example.com/api/")!
    var session: URLSession = .shared

    func items(query: String?) async throws -> [Item] {
        var components = URLComponents(url: baseURL.appendingPathComponent("items"), resolvingAgainstBaseURL: false)!
        if let query, !query.isEmpty { components.queryItems = [URLQueryItem(name: "q", value: query)] }
        return try await get(components.url!)
    }

    func item(id: Int) async throws -> ItemDetails {
        try await get(baseURL.appendingPathComponent("items/\(id)"))
    }

    private func get<T: Decodable>(_ url: URL) async throws -> T {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw APIError.network
        }
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw APIError.http(http.statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}
