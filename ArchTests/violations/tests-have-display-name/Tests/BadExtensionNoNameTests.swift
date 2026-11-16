import XCTest

extension GoodDisplayNameTests {
    func testFromExtension() {
        step("Шаг") {
            Expect.shown(CatalogScreen(app: app).item(1))
        }
    }
}
