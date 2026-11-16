/// Настройки архтестов этой репы. При переносе правится только этот файл, код правил не трогается.
/// Что значит каждое поле — в `ArchSettings`.
public enum ArchConfig {
    public static let settings = ArchSettings(
        uiTestsDir: "UITests",
        testsFolder: "Tests",
        screensFolder: "Screens",
        supportFolder: "Support",
        baseTestCase: "BaseTestCase",
        screenParents: ["Screen"],
        accessibilityIDs: "AccessibilityID",
        forbiddenInTests: ["LaunchKey"],
        appModule: "Catalog",
        stepFunction: "step",
        displayNameFunction: "displayName",
        featureProperty: "feature",
        disabledRules: []
    )
}
