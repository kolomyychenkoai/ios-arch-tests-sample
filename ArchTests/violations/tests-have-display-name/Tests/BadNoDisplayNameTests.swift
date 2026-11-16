import XCTest

final class BadNoDisplayNameTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            Expect.shown(catalog.item(1))
        }
    }
}
