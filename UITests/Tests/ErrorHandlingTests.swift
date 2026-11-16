import XCTest

final class ErrorHandlingTests: BaseTestCase {
    override class var feature: String { "Ошибки" }

    func testServerErrorShowsMessage() {
        displayName("Ошибка сервера — текст ошибки и кнопка «Повторить»")
        let catalog = CatalogScreen(app: app)
        step("Сервер отвечает 500, открываем приложение") {
            server.on("items", Responses.error(500))
            launch()
        }
        step("Текст ошибки — Server error (500)") {
            Expect.text(catalog.errorMessage, "Server error (500)")
            Expect.shown(catalog.retry)
        }
    }

    func testRetryLoadsList() {
        displayName("«Повторить» после ошибки загружает список")
        let catalog = CatalogScreen(app: app)
        step("Первый ответ — 500, второй — список") {
            server.on("items", Responses.sequence(Responses.error(500), then: Responses.items(Fixtures.items(2))))
            launch()
        }
        step("Жмём «Повторить» — список на экране") {
            catalog.retry.tap()
            Expect.shown(catalog.item(1))
        }
    }

    func testDisconnectShowsNoConnection() {
        displayName("Обрыв связи — «No connection»")
        let catalog = CatalogScreen(app: app)
        step("Сервер рвёт соединение, открываем приложение") {
            server.on("items", Responses.disconnect)
            launch()
        }
        step("Текст ошибки — No connection") {
            Expect.text(catalog.errorMessage, "No connection")
        }
    }
}
