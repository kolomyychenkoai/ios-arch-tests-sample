import XCTest

struct GoodDetailsScreen: Screen {
    let app: XCUIApplication

    var list: XCUIElement { app.otherElements[AccessibilityID.list] }
}
