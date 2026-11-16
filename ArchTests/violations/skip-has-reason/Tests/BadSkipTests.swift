import XCTest

final class BadSkipTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() throws {
        throw XCTSkip()

        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            Expect.shown(catalog.item(1))
        }
    }
}
