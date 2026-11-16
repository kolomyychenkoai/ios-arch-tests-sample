import XCTest

final class GoodClassScreen: BaseScreen {
    var login: XCUIElement { app.buttons[AccessibilityID.searchButton] }
}
