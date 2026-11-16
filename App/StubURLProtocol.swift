import Foundation

#if DEBUG
/// Подменный сервер для UI-тестов. Тест кладёт ответы в окружение запуска (`LaunchKey.stubs`),
/// приложение отдаёт их вместо сети. Ключ — путь запроса с параметрами: `items`, `items?q=phone`, `items/2`.
/// Есть только в сборке Debug.
final class StubURLProtocol: URLProtocol {
    typealias Stub = StubResponse

    nonisolated(unsafe) static var stubs: [String: Stub] = [:]
    nonisolated(unsafe) private static var calls: [String: Int] = [:]
    private static let lock = NSLock()

    static func install(from environment: [String: String]) -> URLSession? {
        guard let raw = environment[LaunchKey.stubs], let data = raw.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([String: Stub].self, from: data) else { return nil }
        stubs = decoded
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        return URLSession(configuration: config)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url else { return }
        var key = url.path.replacingOccurrences(of: "/api/", with: "")
        if let query = url.query { key += "?\(query)" }

        Self.lock.lock()
        let call = Self.calls[key, default: 0]
        Self.calls[key] = call + 1
        Self.lock.unlock()

        guard let stub = Self.stubs[key] else {
            respond(url: url, status: 404, body: "{}")
            return
        }
        let chain = [stub] + (stub.then ?? [])
        let current = chain[min(call, chain.count - 1)]
        if current.status == 0 {
            client?.urlProtocol(self, didFailWithError: URLError(.networkConnectionLost))
            return
        }
        respond(url: url, status: current.status, body: current.body)
    }

    private func respond(url: URL, status: Int, body: String) {
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil,
                                       headerFields: ["Content-Type": "application/json"])!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
#endif
