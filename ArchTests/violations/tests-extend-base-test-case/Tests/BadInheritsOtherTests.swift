import XCTest

final class BadInheritsOtherTests: GoodParentTests {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        let catalog = CatalogScreen(app: app)
        step("Шаг") {
            Expect.shown(catalog.item(1))
        }
    }
}
