import XCTest

struct GoodIDsScreen: Screen {
    let app: XCUIApplication

    var list: XCUIElement { app.otherElements[AccessibilityID.list] }
}
