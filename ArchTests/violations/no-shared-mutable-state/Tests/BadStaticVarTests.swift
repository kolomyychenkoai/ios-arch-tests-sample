import XCTest

final class BadStaticVarTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    static var openedItems = 0

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            Expect.shown(catalog.item(1))
        }
    }
}
