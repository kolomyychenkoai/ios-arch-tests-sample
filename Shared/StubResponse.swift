/// Ответ подменного сервера. Общий для приложения (отдаёт) и UI-тестов (задают).
/// `status == 0` — обрыв соединения.
struct StubResponse: Codable {
    let status: Int
    let body: String
    /// Ответы на 2-е, 3-е… обращение к тому же пути. Последний повторяется.
    var then: [StubResponse]? = nil
}
