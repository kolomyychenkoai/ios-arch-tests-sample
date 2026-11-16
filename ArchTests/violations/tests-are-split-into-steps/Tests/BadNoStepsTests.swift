import XCTest

final class BadNoStepsTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        Expect.shown(catalog.item(1))
    }
}
