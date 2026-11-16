import XCTest

/// Экран-класс с неправильным именем.
final class BadLoginPage: BaseScreen {
    var login: XCUIElement { app.buttons[AccessibilityID.searchButton] }
}
