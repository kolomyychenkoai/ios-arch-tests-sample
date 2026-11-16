import XCTest

final class BadThreadSleepTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            Thread.sleep(forTimeInterval: 0.5)
        }
    }
}
