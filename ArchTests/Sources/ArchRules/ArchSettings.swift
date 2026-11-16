/// Настройки правил. Свои значения — в `ArchConfig.swift` (единственный файл, который правится при переносе).
///
/// `example` — настройки образца, под них написаны плохие примеры в `ArchTests/violations/`.
/// Самопроверки правил идут на них, поэтому не ломаются, когда в `ArchConfig` свои папки и имена.
public struct ArchSettings {
    /// Папка с исходниками UI-тестов, от корня репозитория.
    public var uiTestsDir: String
    /// Папка с классами тестов (имя папки где угодно в пути).
    public var testsFolder: String
    /// Папка с экранами.
    public var screensFolder: String
    /// Папка с помощниками (данные, подменный сервер, базовый класс).
    public var supportFolder: String
    /// Общий родитель всех классов тестов.
    public var baseTestCase: String
    /// Что делает тип экраном: протокол или базовый класс. Учитываются наследники наследников и `extension`.
    public var screenParents: Set<String>
    /// Тип с идентификаторами элементов — его берут только экраны.
    public var accessibilityIDs: String
    /// Ещё типы, которые тестам брать нельзя (ключи запуска и т. п.).
    public var forbiddenInTests: Set<String>
    /// Модуль приложения: UI-тесты его не импортируют.
    public var appModule: String
    /// Функция-шаг (`step("…") { … }`).
    public var stepFunction: String
    /// Функция имени теста в отчёте (`displayName("…")`).
    public var displayNameFunction: String
    /// Свойство раздела Allure у класса тестов (`override class var feature`).
    public var featureProperty: String
    /// Выключенные правила — имена из таблицы в README.
    public var disabledRules: Set<String>

    public init(
        uiTestsDir: String, testsFolder: String, screensFolder: String, supportFolder: String,
        baseTestCase: String, screenParents: Set<String>, accessibilityIDs: String,
        forbiddenInTests: Set<String> = [], appModule: String,
        stepFunction: String = "step", displayNameFunction: String = "displayName", featureProperty: String = "feature",
        disabledRules: Set<String> = []
    ) {
        self.uiTestsDir = uiTestsDir
        self.testsFolder = testsFolder
        self.screensFolder = screensFolder
        self.supportFolder = supportFolder
        self.baseTestCase = baseTestCase
        self.screenParents = screenParents
        self.accessibilityIDs = accessibilityIDs
        self.forbiddenInTests = forbiddenInTests
        self.appModule = appModule
        self.stepFunction = stepFunction
        self.displayNameFunction = displayNameFunction
        self.featureProperty = featureProperty
        self.disabledRules = disabledRules
    }

    public static let example = ArchSettings(
        uiTestsDir: "UITests", testsFolder: "Tests", screensFolder: "Screens", supportFolder: "Support",
        baseTestCase: "BaseTestCase", screenParents: ["Screen", "BaseScreen"], accessibilityIDs: "AccessibilityID",
        forbiddenInTests: ["LaunchKey"], appModule: "Catalog"
    )
}
