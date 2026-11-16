import XCTest

/// Карточка товара.
struct DetailsScreen: Screen {
    let app: XCUIApplication

    var title: XCUIElement { app.staticTexts[AccessibilityID.detailsTitle] }
    var price: XCUIElement { app.staticTexts[AccessibilityID.detailsPrice] }
    var description: XCUIElement { app.staticTexts[AccessibilityID.detailsDescription] }
    var stock: XCUIElement { app.staticTexts[AccessibilityID.detailsStock] }

    /// Кнопка «назад» в навигации — у неё нет своего идентификатора, она первая в панели.
    var back: XCUIElement { app.navigationBars.buttons.element(boundBy: 0) }

    func goBack() -> CatalogScreen {
        back.tap()
        return CatalogScreen(app: app)
    }
}
