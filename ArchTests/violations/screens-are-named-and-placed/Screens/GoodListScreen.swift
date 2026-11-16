import XCTest

struct GoodListScreen: Screen {
    let app: XCUIApplication

    var list: XCUIElement { app.otherElements[AccessibilityID.list] }
}
