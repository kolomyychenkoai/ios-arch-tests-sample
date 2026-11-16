import XCTest

final class GoodSkipTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() throws {
        throw XCTSkip("TASK-123: сервер поиска переделывают")

        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            Expect.shown(catalog.item(1))
        }
    }
}
