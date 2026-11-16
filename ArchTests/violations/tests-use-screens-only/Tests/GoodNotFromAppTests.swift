import XCTest

/// `.children`, `.images`, `.cells` у своих объектов — не запросы элементов: правило смотрит только цепочки от app.
final class GoodNotFromAppTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        let tree = Fixtures.tree()
        step("Шаг") {
            XCTAssertEqual(tree.children.count, 2)
            XCTAssertTrue(tree.images.isEmpty)
            Expect.shown(CatalogScreen(app: app).item(1))
        }
    }
}
