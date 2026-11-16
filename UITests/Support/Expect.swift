import XCTest

/// Проверки с ожиданием. Ждём появления элемента, а не спим: правило `no-sleeps`.
enum Expect {
    static let timeout: TimeInterval = 10

    static func shown(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "не появился: \(element)", file: file, line: line)
    }

    static func gone(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        XCTAssertEqual(XCTWaiter.wait(for: [gone], timeout: timeout), .completed, "не исчез: \(element)", file: file, line: line)
    }

    static func text(_ element: XCUIElement, _ expected: String, file: StaticString = #filePath, line: UInt = #line) {
        shown(element, file: file, line: line)
        XCTAssertEqual(element.label, expected, file: file, line: line)
    }

    static func textContains(_ element: XCUIElement, _ part: String, file: StaticString = #filePath, line: UInt = #line) {
        shown(element, file: file, line: line)
        XCTAssertTrue(element.label.contains(part), "«\(element.label)» не содержит «\(part)»", file: file, line: line)
    }
}
