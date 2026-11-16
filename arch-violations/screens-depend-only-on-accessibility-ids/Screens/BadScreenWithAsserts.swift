import XCTest

struct BadScreenWithAsserts: Screen {
    let app: XCUIApplication

    func checkList() { XCTAssertTrue(app.otherElements[AccessibilityID.list].exists) }
}
