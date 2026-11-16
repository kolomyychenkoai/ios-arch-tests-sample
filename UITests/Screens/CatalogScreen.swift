import XCTest

/// Экран списка. Идентификаторы — только из `AccessibilityID`, строк в экране нет.
struct CatalogScreen: Screen {
    let app: XCUIApplication

    var searchField: XCUIElement { app.textFields[AccessibilityID.searchField] }
    var searchButton: XCUIElement { app.buttons[AccessibilityID.searchButton] }
    var clearButton: XCUIElement { app.buttons[AccessibilityID.clearButton] }
    var empty: XCUIElement { app.staticTexts[AccessibilityID.empty] }
    var errorMessage: XCUIElement { app.staticTexts[AccessibilityID.errorMessage] }
    var retry: XCUIElement { app.buttons[AccessibilityID.retry] }

    /// Строка списка. Её подпись — название, категория и цена вместе.
    func item(_ id: Int) -> XCUIElement { app.buttons[AccessibilityID.item(id)].firstMatch }

    func search(_ text: String) {
        searchField.tap()
        searchField.typeText(text)
        searchButton.tap()
    }

    func open(_ id: Int) -> DetailsScreen {
        item(id).tap()
        return DetailsScreen(app: app)
    }
}
