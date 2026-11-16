import XCTest

struct BadMatchingLiteralScreen: Screen {
    let app: XCUIApplication

    var list: XCUIElement { app.descendants(matching: .any).matching(identifier: "item_list").firstMatch }
}
