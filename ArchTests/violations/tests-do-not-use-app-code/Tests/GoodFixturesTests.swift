import XCTest

final class GoodFixturesTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            server.on("items", Responses.items(Fixtures.items(1)))
        }
    }
}
