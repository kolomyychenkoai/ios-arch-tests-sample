import XCTest

/// Экраны-классы: общий родитель. Сам он экраном не считается.
class BaseScreen {
    let app: XCUIApplication
    init(app: XCUIApplication) { self.app = app }
}
