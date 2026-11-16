import XCTest

final class BadSkipIfTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() throws {
        try XCTSkipIf(ProcessInfo.processInfo.environment["CI"] != nil)

        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            Expect.shown(catalog.item(1))
        }
    }
}
