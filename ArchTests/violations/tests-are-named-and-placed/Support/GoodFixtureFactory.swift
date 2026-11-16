/// Помощник с методом `testData()` — не класс тестов: у него нет родителя XCTestCase/BaseTestCase.
enum GoodFixtureFactory {
    static func testData() -> [Int] { [1, 2, 3] }
}

struct GoodRequestBuilder {
    func testRequest() -> String { "items" }
}
