import XCTest

final class BadIDsInTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            print(AccessibilityID.list)
        }
    }
}
