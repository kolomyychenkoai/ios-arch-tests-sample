import XCTest

final class GoodSkipIfTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() throws {
        try XCTSkipIf(ProcessInfo.processInfo.environment["CI"] != nil, "TASK-77: на CI нет камеры")

        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            Expect.shown(catalog.item(1))
        }
    }
}
