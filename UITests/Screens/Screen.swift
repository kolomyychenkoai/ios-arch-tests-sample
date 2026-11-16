import XCTest

/// Экран: все элементы и действия одного экрана приложения. Тесты обращаются к элементам только через экраны.
@MainActor
protocol Screen {
    var app: XCUIApplication { get }
}
