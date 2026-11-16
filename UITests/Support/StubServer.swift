import Foundation

/// Ответы сервера для одного теста. Уходят в приложение через окружение запуска.
/// Путь — как в запросе, без `/api/`: `items`, `items?q=phone`, `items/2`.
struct StubServer {
    private var routes: [String: StubResponse] = [:]

    mutating func on(_ path: String, _ response: StubResponse) {
        routes[path] = response
    }

    func encoded() -> String {
        String(decoding: try! JSONEncoder().encode(routes), as: UTF8.self)
    }
}

enum Responses {
    static func items(_ items: [FixtureItem]) -> StubResponse { ok(items) }
    static func details(_ item: FixtureDetails) -> StubResponse { ok(item) }
    static func error(_ status: Int) -> StubResponse { StubResponse(status: status, body: #"{"error":"boom"}"#) }
    static let disconnect = StubResponse(status: 0, body: "")

    /// Сначала [first], на следующие обращения — [then].
    static func sequence(_ first: StubResponse, then: StubResponse) -> StubResponse {
        StubResponse(status: first.status, body: first.body, then: [then])
    }

    private static func ok<T: Encodable>(_ value: T) -> StubResponse {
        StubResponse(status: 200, body: String(decoding: try! JSONEncoder().encode(value), as: UTF8.self))
    }
}
