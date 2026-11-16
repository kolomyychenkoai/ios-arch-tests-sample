import XCTest

/// Общий родитель всех UI-тестов. Архтест требует, чтобы каждый класс тестов наследовал его напрямую:
/// здесь одна точка, где задаются ответы сервера, запуск приложения, шаги и метки Allure.
@MainActor
class BaseTestCase: XCTestCase {
    /// Раздел в отчёте Allure. Каждый класс тестов переопределяет (архтест это проверяет).
    class var feature: String { "" }

    let app = XCUIApplication()
    var server = StubServer()

    override func setUp() async throws {
        continueAfterFailure = false
        XCTAssertFalse(Self.feature.isEmpty, "\(Self.self): переопределите `feature`")
        label("feature", Self.feature)
    }

    /// Запускает приложение с ответами, которые тест задал в [server].
    func launch() {
        app.launchEnvironment[LaunchKey.stubs] = server.encoded()
        app.launch()
    }

    /// Имя теста в отчёте Allure.
    func displayName(_ name: String) {
        XCTContext.runActivity(named: "allure.name:\(name)") { _ in }
    }

    /// Шаг теста: виден в отчёте Xcode и Allure.
    func step(_ name: String, _ body: () throws -> Void) rethrows {
        try XCTContext.runActivity(named: name) { _ in try body() }
    }

    private func label(_ name: String, _ value: String) {
        XCTContext.runActivity(named: "allure.label.\(name):\(value)") { _ in }
    }
}
