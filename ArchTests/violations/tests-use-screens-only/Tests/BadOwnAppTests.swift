import XCTest

final class BadOwnAppTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            let other = XCUIApplication()
            other.launch()
        }
    }
}
