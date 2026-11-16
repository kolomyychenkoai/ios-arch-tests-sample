import XCTest

struct BadLiteralIDScreen: Screen {
    let app: XCUIApplication

    var list: XCUIElement { app.otherElements["item_list"] }
}
