import XCTest

/// Тест в расширении класса тестов — тоже тест: правило видит его и без шагов ругается.
extension GoodStepsTests {
    func testFromExtension() {
        displayName("Из расширения")
        let catalog = CatalogScreen(app: app)
        Expect.shown(catalog.item(1))
    }
}
