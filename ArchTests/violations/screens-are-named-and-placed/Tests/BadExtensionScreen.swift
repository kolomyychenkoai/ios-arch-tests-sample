import XCTest

/// Протокол экрана добавлен через extension — всё равно экран, и лежит не в Screens/.
struct BadExtensionScreen {
    let app: XCUIApplication
}

extension BadExtensionScreen: Screen {}
