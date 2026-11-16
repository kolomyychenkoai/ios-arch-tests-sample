import XCTest

final class GoodLoginScreen: BaseScreen {
    var login: XCUIElement { app.buttons[AccessibilityID.searchButton] }
}
