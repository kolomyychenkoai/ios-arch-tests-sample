import XCTest

struct BadScreenWithFixtures: Screen {
    let app: XCUIApplication

    var first: XCUIElement { app.buttons[AccessibilityID.item(Fixtures.items(1)[0].id)] }
}
