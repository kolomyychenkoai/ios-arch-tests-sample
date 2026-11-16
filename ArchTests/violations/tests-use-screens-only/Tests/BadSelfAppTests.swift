import XCTest

final class BadSelfAppTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testExample() {
        displayName("Пример")
        step("Шаг") {
            self.app.descendants(matching: .any)["item_1"].tap()
        }
    }
}
