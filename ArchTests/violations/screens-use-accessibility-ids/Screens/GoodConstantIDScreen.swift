import XCTest

struct GoodConstantIDScreen: Screen {
    let app: XCUIApplication

    var list: XCUIElement { app.otherElements[AccessibilityID.list] }
}
