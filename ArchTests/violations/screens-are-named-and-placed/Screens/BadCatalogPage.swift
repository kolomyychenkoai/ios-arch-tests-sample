import XCTest

struct BadCatalogPage: Screen {
    let app: XCUIApplication

    var list: XCUIElement { app.otherElements[AccessibilityID.list] }
}
