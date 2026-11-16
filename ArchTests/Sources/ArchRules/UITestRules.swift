import SwiftSyntax

/// Правила для UI-тестов. Каждое правило — функция от набора файлов: одна и та же проверяет
/// настоящие тесты (`UITestsArchTests`) и плохие примеры (`RulesCatchViolationsTests`).
///
/// Чтобы перенести в рабочую репу — поменять константы ниже под свои папки и базовый класс.
public enum UITestRules {
    public static let testsFolder = "Tests"
    public static let screensFolder = "Screens"
    public static let supportFolder = "Support"
    public static let baseTestCase = "BaseTestCase"
    public static let screenProtocol = "Screen"
    public static let accessibilityIDs = "AccessibilityID"
    /// Модуль приложения: UI-тесты его не импортируют.
    public static let appModule = "Catalog"

    // ---------- выборки ----------

    static func testFiles(_ c: Codebase) -> [SourceFile] { c.files.filter { $0.inFolder(testsFolder) } }
    static func screenFiles(_ c: Codebase) -> [SourceFile] { c.files.filter { $0.inFolder(screensFolder) } }
    static func testClasses(_ c: Codebase) -> [TypeDecl] { c.files.flatMap(\.types).filter { !$0.testFunctions.isEmpty } }
    static func testFunctions(_ c: Codebase) -> [(TypeDecl, FunctionDeclSyntax)] {
        testClasses(c).flatMap { type in type.testFunctions.map { (type, $0) } }
    }
    static func screens(_ c: Codebase) -> [TypeDecl] { c.files.flatMap(\.types).filter { $0.inherited.contains(screenProtocol) } }

    static func calls(_ file: SourceFile) -> [FunctionCallExprSyntax] { nodes(FunctionCallExprSyntax.self, in: file.tree) }
    static func calls(in fn: FunctionDeclSyntax) -> [String] { nodes(FunctionCallExprSyntax.self, in: fn).map(\.callee) }

    // ---------- 1. Тест не трогает элементы напрямую ----------

    /// Запросы элементов XCUITest. В тестах их быть не должно — только в экранах.
    static let elementQueries: Set<String> = [
        "buttons", "staticTexts", "textFields", "secureTextFields", "textViews", "otherElements", "cells",
        "tables", "collectionViews", "scrollViews", "images", "switches", "sliders", "links", "navigationBars",
        "tabBars", "toolbars", "alerts", "sheets", "pickers", "descendants", "children", "coordinate",
    ]

    public static let testsUseScreensOnly = Rule(
        name: "tests-use-screens-only",
        summary: "В тестах нет app.buttons[…], descendants(…), XCUIApplication() — только экраны.",
        subjects: { testFiles($0).count }
    ) { c, r in
        for file in testFiles(c) {
            for access in nodes(MemberAccessExprSyntax.self, in: file.tree) where elementQueries.contains(access.declName.baseName.text) {
                r.report(file, access, "тест ищет элемент сам (`.\(access.declName.baseName.text)`) — добавьте элемент в экран")
            }
            for ref in nodes(DeclReferenceExprSyntax.self, in: file.tree) where ref.baseName.text == "XCUIApplication" {
                r.report(file, ref, "тест создаёт XCUIApplication — приложение даёт \(baseTestCase)")
            }
        }
    }

    // ---------- 2. Без пауз ----------

    static let sleepCalls: Set<String> = ["sleep", "usleep", "Thread.sleep", "Task.sleep", "RunLoop.current.run", "RunLoop.main.run"]

    public static let noSleeps = Rule(
        name: "no-sleeps",
        summary: "Нигде в UI-тестах нет sleep, usleep, Thread.sleep, Task.sleep, RunLoop.run — ждём элемент.",
        subjects: { $0.files.count }
    ) { c, r in
        for file in c.files {
            for call in calls(file) where sleepCalls.contains(call.callee) {
                r.report(file, call, "пауза `\(call.callee)` — замените ожиданием элемента (Expect.shown, waitForExistence)")
            }
        }
    }

    // ---------- 3. Экраны: имя и место ----------

    public static let screensAreNamedAndPlaced = Rule(
        name: "screens-are-named-and-placed",
        summary: "Экран (тип с протоколом Screen) лежит в Screens/ и называется …Screen.",
        subjects: { screens($0).count }
    ) { c, r in
        for screen in screens(c) where !screen.file.inFolder(screensFolder) || !screen.name.hasSuffix("Screen") {
            r.report(screen.file, screen.node, "экран \(screen.name) должен лежать в \(screensFolder)/ и называться …Screen")
        }
    }

    public static let screensFolderHoldsOnlyScreens = Rule(
        name: "screens-folder-holds-only-screens",
        summary: "В Screens/ нет ничего, кроме экранов.",
        subjects: { screenFiles($0).count }
    ) { c, r in
        for file in screenFiles(c) {
            for type in file.types where !type.inherited.contains(screenProtocol) {
                r.report(file, type.node, "\(type.name) в \(screensFolder)/ — не экран; помощникам место в \(supportFolder)/")
            }
        }
    }

    // ---------- 4. Тесты: имя, место, родитель ----------

    public static let testsAreNamedAndPlaced = Rule(
        name: "tests-are-named-and-placed",
        summary: "Класс с func test… лежит в Tests/ и называется …Tests.",
        subjects: { testClasses($0).count }
    ) { c, r in
        for type in testClasses(c) where !type.file.inFolder(testsFolder) || !type.name.hasSuffix("Tests") {
            r.report(type.file, type.node, "класс тестов \(type.name) должен лежать в \(testsFolder)/ и называться …Tests")
        }
    }

    public static let testsExtendBaseTestCase = Rule(
        name: "tests-extend-base-test-case",
        summary: "Класс тестов наследует BaseTestCase напрямую — не XCTestCase и не другой тест.",
        subjects: { testClasses($0).count }
    ) { c, r in
        for type in testClasses(c) where type.inherited.first != baseTestCase {
            r.report(type.file, type.node, "\(type.name) наследует \(type.inherited.first ?? "ничего"), нужно \(baseTestCase)")
        }
    }

    // ---------- 5. Направление зависимостей ----------

    public static let screensDependOnlyOnAccessibilityIDs = Rule(
        name: "screens-depend-only-on-accessibility-ids",
        summary: "Экраны не знают о тестах и помощниках: не ссылаются на типы из Tests/ и Support/.",
        subjects: { screenFiles($0).count }
    ) { c, r in
        let forbidden = Set(c.files.filter { $0.inFolder(testsFolder) || $0.inFolder(supportFolder) }.flatMap(\.types).map(\.name))
            .union([baseTestCase, "XCTestCase", "XCTAssert", "XCTAssertEqual", "XCTAssertTrue"])
        for file in screenFiles(c) {
            for ref in nodes(DeclReferenceExprSyntax.self, in: file.tree) where forbidden.contains(ref.baseName.text) {
                r.report(file, ref, "экран ссылается на \(ref.baseName.text) — экрану можно только элементы и \(accessibilityIDs)")
            }
            for type in nodes(IdentifierTypeSyntax.self, in: file.tree) where forbidden.contains(type.name.text) {
                r.report(file, Syntax(type), "экран ссылается на \(type.name.text) — экрану можно только элементы и \(accessibilityIDs)")
            }
        }
    }

    public static let testsDoNotUseAppCode = Rule(
        name: "tests-do-not-use-app-code",
        summary: "Тест не импортирует приложение и не берёт AccessibilityID — идентификаторы живут в экранах.",
        subjects: { testFiles($0).count }
    ) { c, r in
        for file in testFiles(c) {
            for imp in file.imports where imp.path.trimmedDescription == appModule
                || imp.attributes.contains(where: { $0.trimmedDescription == "@testable" }) {
                r.report(file, imp, "тест импортирует код приложения (`\(imp.trimmedDescription)`)")
            }
            for ref in nodes(DeclReferenceExprSyntax.self, in: file.tree) where ref.baseName.text == accessibilityIDs || ref.baseName.text == "LaunchKey" {
                r.report(file, ref, "тест берёт \(ref.baseName.text) — идентификаторы только в экранах, запуск — в \(baseTestCase)")
            }
        }
    }

    // ---------- 6. Метки Allure ----------

    public static let testClassesHaveFeature = Rule(
        name: "test-classes-have-feature",
        summary: "Класс тестов переопределяет `feature` — раздел в отчёте Allure.",
        subjects: { testClasses($0).count }
    ) { c, r in
        for type in testClasses(c) where !type.variables.contains(where: { $0.names.contains("feature") }) {
            r.report(type.file, type.node, "\(type.name): нет `override class var feature` — тест не попадёт в раздел отчёта")
        }
    }

    public static let testsHaveDisplayName = Rule(
        name: "tests-have-display-name",
        summary: "Каждый тест вызывает displayName(\"…\") — понятное имя в отчёте.",
        subjects: { testFunctions($0).count }
    ) { c, r in
        for (type, fn) in testFunctions(c) where !calls(in: fn).contains("displayName") {
            r.report(type.file, fn, "\(type.name).\(fn.name.text): нет displayName(\"…\") — в отчёте будет имя метода")
        }
    }

    // ---------- 7. Идентификаторы — из одного места ----------

    public static let screensUseAccessibilityIDs = Rule(
        name: "screens-use-accessibility-ids",
        summary: "В экранах идентификаторы — из AccessibilityID, а не строкой: app.buttons[\"x\"] запрещено.",
        subjects: { screenFiles($0).count }
    ) { c, r in
        for file in screenFiles(c) {
            for sub in nodes(SubscriptCallExprSyntax.self, in: file.tree)
            where sub.arguments.contains(where: { $0.expression.is(StringLiteralExprSyntax.self) }) {
                r.report(file, sub, "идентификатор строкой (`\(sub.trimmedDescription)`) — возьмите константу из \(accessibilityIDs)")
            }
            for call in calls(file) where call.arguments.contains(where: {
                $0.label?.text == "identifier" && $0.expression.is(StringLiteralExprSyntax.self)
            }) {
                r.report(file, call, "идентификатор строкой — возьмите константу из \(accessibilityIDs)")
            }
        }
    }

    // ---------- 8. Тест разбит на шаги ----------

    public static let testsAreSplitIntoSteps = Rule(
        name: "tests-are-split-into-steps",
        summary: "Тело теста — шаги step(\"…\") { … }: видны в отчёте Xcode и Allure.",
        subjects: { testFunctions($0).count }
    ) { c, r in
        for (type, fn) in testFunctions(c) where !calls(in: fn).contains("step") {
            r.report(type.file, fn, "\(type.name).\(fn.name.text): тест без шагов — оберните в step(\"…\") { … }")
        }
    }

    // ---------- 9. Нет общего состояния ----------

    public static let noSharedMutableState = Rule(
        name: "no-shared-mutable-state",
        summary: "В файлах тестов нет static var и var на уровне файла: тесты не зависят от порядка.",
        subjects: { testFiles($0).count }
    ) { c, r in
        for file in testFiles(c) {
            for v in file.topLevelVars {
                r.report(file, v, "var на уровне файла (\(v.names.joined(separator: ", "))) — общее состояние между тестами")
            }
            for type in file.types {
                for v in type.variables where v.isStatic && v.isVar && !v.isComputed {
                    r.report(file, v, "\(type.name): static var \(v.names.joined(separator: ", ")) — общее состояние между тестами")
                }
            }
        }
    }

    // ---------- 10. Пропуск — с причиной ----------

    public static let skipHasReason = Rule(
        name: "skip-has-reason",
        summary: "XCTSkip / XCTSkipIf / XCTSkipUnless — только с причиной: XCTSkip(\"TASK-123: …\").",
        subjects: { testFunctions($0).count }
    ) { c, r in
        let needed = ["XCTSkip": 1, "XCTSkipIf": 2, "XCTSkipUnless": 2]
        for file in c.files {
            for call in calls(file) {
                if let min = needed[call.callee], call.arguments.count < min {
                    r.report(file, call, "\(call.callee) без причины — напишите, почему и до какой задачи")
                }
            }
        }
    }

    /// Все правила по порядку. По этому списку идут оба набора тестов.
    public static let all: [Rule] = [
        testsUseScreensOnly, noSleeps, screensAreNamedAndPlaced, screensFolderHoldsOnlyScreens,
        testsAreNamedAndPlaced, testsExtendBaseTestCase, screensDependOnlyOnAccessibilityIDs, testsDoNotUseAppCode,
        testClassesHaveFeature, testsHaveDisplayName, screensUseAccessibilityIDs, testsAreSplitIntoSteps,
        noSharedMutableState, skipHasReason,
    ]
}
