import XCTest

final class BadQueryInTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            app.buttons["search_button"].tap()
        }
    }
}
