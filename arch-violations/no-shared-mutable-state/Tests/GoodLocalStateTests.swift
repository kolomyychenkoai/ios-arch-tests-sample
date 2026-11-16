import XCTest

final class GoodLocalStateTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    static let timeout = 10.0

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            var opened = 0
            opened += 1
        }
    }
}
