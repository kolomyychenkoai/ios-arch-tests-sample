import XCTest

final class BadSleepTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            sleep(2)
            Expect.shown(catalog.item(1))
        }
    }
}
