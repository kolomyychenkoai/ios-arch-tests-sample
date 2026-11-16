import SwiftSyntax

/// Правила для UI-тестов. Каждое правило — `Rule`: одно и то же проверяет настоящие тесты (`UITestsArchTests`),
/// плохие примеры (`RulesCatchViolationsTests`) и заполняет списки исключений.
///
/// Все имена папок и типов — из `ArchSettings` (свои — в `ArchConfig.swift`). Здесь их менять не нужно.
public struct UITestRules {
    let s: ArchSettings

    public init(_ settings: ArchSettings) { s = settings }

    // ---------- выборки ----------

    func testFiles(_ c: Codebase) -> [SourceFile] { c.files.filter { $0.inFolder(s.testsFolder) } }
    func screenFiles(_ c: Codebase) -> [SourceFile] { c.files.filter { $0.inFolder(s.screensFolder) } }

    /// Родители, по которым класс считается классом тестов.
    var testRoots: Set<String> { [s.baseTestCase, "XCTestCase"] }

    /// Классы тестов: тип, чьи предки (с учётом `extension` и цепочки наследования) ведут к `XCTestCase`
    /// или базовому классу. Помощник с `func testData()` без такого родителя — не тест.
    func isTestType(_ name: String, in c: Codebase) -> Bool {
        name != s.baseTestCase && !c.ancestors(of: name).isDisjoint(with: testRoots)
    }

    /// Объявления классов тестов (сами классы, без расширений) — для правил про имя, место, родителя.
    func testClasses(_ c: Codebase) -> [TypeDecl] {
        c.allTypes.filter { $0.kind == .class && isTestType($0.name, in: c) }
    }

    /// Все тесты — из классов и из их расширений.
    func testFunctions(_ c: Codebase) -> [(TypeDecl, FunctionDeclSyntax)] {
        c.allTypes.filter { isTestType($0.name, in: c) }.flatMap { decl in decl.testFunctions.map { (decl, $0) } }
    }

    /// Экраны: тип (не расширение), у которого среди предков есть что-то из `screenParents`.
    func isScreen(_ name: String, in c: Codebase) -> Bool {
        !s.screenParents.contains(name) && !c.ancestors(of: name).isDisjoint(with: s.screenParents)
    }

    func screens(_ c: Codebase) -> [TypeDecl] {
        c.allTypes.filter { $0.kind != .extension && isScreen($0.name, in: c) }
    }

    func calls(_ file: SourceFile) -> [FunctionCallExprSyntax] { nodes(FunctionCallExprSyntax.self, in: file.tree) }
    func calls(in fn: FunctionDeclSyntax) -> [String] { nodes(FunctionCallExprSyntax.self, in: fn).map(\.callee) }

    // ---------- 1. Тест не трогает элементы напрямую ----------

    /// Запросы элементов XCUITest. В тестах их быть не должно — только в экранах.
    static let elementQueries: Set<String> = [
        "buttons", "staticTexts", "textFields", "secureTextFields", "textViews", "otherElements", "cells",
        "tables", "collectionViews", "scrollViews", "images", "switches", "sliders", "links", "navigationBars",
        "tabBars", "toolbars", "alerts", "sheets", "pickers", "descendants", "children", "coordinate",
    ]

    /// Цепочка начинается от приложения: `app.…`, `self.app.…`, `XCUIApplication().…`.
    static func startsFromApp(_ expr: ExprSyntax?) -> Bool {
        guard let text = expr?.trimmedDescription else { return false }
        return text == "app" || text.hasPrefix("app.") || text.hasPrefix("self.app") || text.contains("XCUIApplication(")
    }

    public var testsUseScreensOnly: Rule {
        Rule(name: "tests-use-screens-only",
             summary: "В тестах нет app.buttons[…], app.descendants(…), XCUIApplication() — только экраны.",
             subjects: { testFiles($0).count }) { c, r in
            for file in testFiles(c) {
                for access in nodes(MemberAccessExprSyntax.self, in: file.tree)
                where Self.elementQueries.contains(access.declName.baseName.text) && Self.startsFromApp(access.base) {
                    r.report(file, access, "тест ищет элемент сам (`\(access.trimmedDescription)`) — добавьте элемент в экран")
                }
                for ref in nodes(DeclReferenceExprSyntax.self, in: file.tree) where ref.baseName.text == "XCUIApplication" {
                    r.report(file, ref, "тест создаёт XCUIApplication — приложение даёт \(s.baseTestCase)")
                }
            }
        }
    }

    // ---------- 2. Без пауз ----------

    static let sleepCalls: Set<String> = ["sleep", "usleep", "Thread.sleep", "Task.sleep", "RunLoop.current.run", "RunLoop.main.run"]

    public var noSleeps: Rule {
        Rule(name: "no-sleeps",
             summary: "Нигде в UI-тестах нет sleep, usleep, Thread.sleep, Task.sleep, RunLoop.run — ждём элемент.",
             subjects: { $0.files.count }) { c, r in
            for file in c.files {
                for call in calls(file) where Self.sleepCalls.contains(call.callee) {
                    r.report(file, call, "пауза `\(call.callee)` — замените ожиданием элемента (waitForExistence)")
                }
            }
        }
    }

    // ---------- 3. Экраны: имя и место ----------

    public var screensAreNamedAndPlaced: Rule {
        Rule(name: "screens-are-named-and-placed",
             summary: "Экран (наследник \(s.screenParents.sorted().joined(separator: "/"))) лежит в \(s.screensFolder)/ и называется …Screen.",
             subjects: { screens($0).count }) { c, r in
            for screen in screens(c) where !screen.file.inFolder(s.screensFolder) || !screen.name.hasSuffix("Screen") {
                r.report(screen.file, screen.node, "экран \(screen.name) должен лежать в \(s.screensFolder)/ и называться …Screen")
            }
        }
    }

    public var screensFolderHoldsOnlyScreens: Rule {
        Rule(name: "screens-folder-holds-only-screens",
             summary: "В \(s.screensFolder)/ нет ничего, кроме экранов (и их базового класса).",
             subjects: { screenFiles($0).count }) { c, r in
            for file in screenFiles(c) {
                for type in file.types where type.kind != .extension
                    && !s.screenParents.contains(type.name) && !isScreen(type.name, in: c) {
                    r.report(file, type.node, "\(type.name) в \(s.screensFolder)/ — не экран; помощникам место в \(s.supportFolder)/")
                }
            }
        }
    }

    // ---------- 4. Тесты: имя, место, родитель ----------

    public var testsAreNamedAndPlaced: Rule {
        Rule(name: "tests-are-named-and-placed",
             summary: "Класс тестов лежит в \(s.testsFolder)/ и называется …Tests.",
             subjects: { testClasses($0).count }) { c, r in
            for type in testClasses(c) where !type.file.inFolder(s.testsFolder) || !type.name.hasSuffix("Tests") {
                r.report(type.file, type.node, "класс тестов \(type.name) должен лежать в \(s.testsFolder)/ и называться …Tests")
            }
        }
    }

    public var testsExtendBaseTestCase: Rule {
        Rule(name: "tests-extend-base-test-case",
             summary: "Класс тестов наследует \(s.baseTestCase) напрямую — не XCTestCase и не другой тест.",
             subjects: { testClasses($0).count }) { c, r in
            for type in testClasses(c) where type.inherited.first != s.baseTestCase {
                r.report(type.file, type.node, "\(type.name) наследует \(type.inherited.first ?? "ничего"), нужно \(s.baseTestCase)")
            }
        }
    }

    // ---------- 5. Направление зависимостей ----------

    public var screensDependOnlyOnAccessibilityIDs: Rule {
        Rule(name: "screens-depend-only-on-accessibility-ids",
             summary: "Экраны не знают о тестах и помощниках: не ссылаются на типы из \(s.testsFolder)/ и \(s.supportFolder)/ и не делают XCTAssert.",
             subjects: { screenFiles($0).count }) { c, r in
            let forbidden = Set(c.files.filter { $0.inFolder(s.testsFolder) || $0.inFolder(s.supportFolder) }.flatMap(\.types).map(\.name))
                .union([s.baseTestCase, "XCTestCase", "XCTAssert", "XCTAssertEqual", "XCTAssertTrue", "XCTAssertFalse"])
            for file in screenFiles(c) {
                for ref in nodes(DeclReferenceExprSyntax.self, in: file.tree) where forbidden.contains(ref.baseName.text) {
                    r.report(file, ref, "экран ссылается на \(ref.baseName.text) — экрану можно только элементы и \(s.accessibilityIDs)")
                }
                for type in nodes(IdentifierTypeSyntax.self, in: file.tree) where forbidden.contains(type.name.text) {
                    r.report(file, Syntax(type), "экран ссылается на \(type.name.text) — экрану можно только элементы и \(s.accessibilityIDs)")
                }
            }
        }
    }

    public var testsDoNotUseAppCode: Rule {
        Rule(name: "tests-do-not-use-app-code",
             summary: "Тест не импортирует приложение и не берёт \(s.accessibilityIDs) — идентификаторы живут в экранах.",
             subjects: { testFiles($0).count }) { c, r in
            let forbidden = s.forbiddenInTests.union([s.accessibilityIDs])
            for file in testFiles(c) {
                for imp in file.imports where imp.path.trimmedDescription == s.appModule
                    || imp.attributes.contains(where: { $0.trimmedDescription == "@testable" }) {
                    r.report(file, imp, "тест импортирует код приложения (`\(imp.trimmedDescription)`)")
                }
                for ref in nodes(DeclReferenceExprSyntax.self, in: file.tree) where forbidden.contains(ref.baseName.text) {
                    r.report(file, ref, "тест берёт \(ref.baseName.text) — идентификаторы только в экранах, запуск — в \(s.baseTestCase)")
                }
            }
        }
    }

    // ---------- 6. Метки Allure ----------

    public var testClassesHaveFeature: Rule {
        Rule(name: "test-classes-have-feature",
             summary: "Класс тестов переопределяет `\(s.featureProperty)` — раздел в отчёте Allure.",
             subjects: { testClasses($0).count }) { c, r in
            for type in testClasses(c) {
                let all = c.allTypes.filter { $0.name == type.name }.flatMap(\.variables)
                if !all.contains(where: { $0.names.contains(s.featureProperty) }) {
                    r.report(type.file, type.node, "\(type.name): нет `override class var \(s.featureProperty)` — тест не попадёт в раздел отчёта")
                }
            }
        }
    }

    public var testsHaveDisplayName: Rule {
        Rule(name: "tests-have-display-name",
             summary: "Каждый тест вызывает \(s.displayNameFunction)(\"…\") — понятное имя в отчёте.",
             subjects: { testFunctions($0).count }) { c, r in
            for (type, fn) in testFunctions(c) where !calls(in: fn).contains(s.displayNameFunction) {
                r.report(type.file, fn, "\(type.name).\(fn.name.text): нет \(s.displayNameFunction)(\"…\") — в отчёте будет имя метода")
            }
        }
    }

    // ---------- 7. Идентификаторы — из одного места ----------

    public var screensUseAccessibilityIDs: Rule {
        Rule(name: "screens-use-accessibility-ids",
             summary: "В экранах идентификаторы — из \(s.accessibilityIDs), а не строкой: app.buttons[\"x\"] запрещено.",
             subjects: { screenFiles($0).count }) { c, r in
            for file in screenFiles(c) {
                for sub in nodes(SubscriptCallExprSyntax.self, in: file.tree)
                where sub.arguments.contains(where: { $0.expression.is(StringLiteralExprSyntax.self) }) {
                    r.report(file, sub, "идентификатор строкой (`\(sub.trimmedDescription)`) — возьмите константу из \(s.accessibilityIDs)")
                }
                for call in calls(file) where call.arguments.contains(where: {
                    $0.label?.text == "identifier" && $0.expression.is(StringLiteralExprSyntax.self)
                }) {
                    r.report(file, call, "идентификатор строкой — возьмите константу из \(s.accessibilityIDs)")
                }
            }
        }
    }

    // ---------- 8. Тест разбит на шаги ----------

    public var testsAreSplitIntoSteps: Rule {
        Rule(name: "tests-are-split-into-steps",
             summary: "Тело теста — шаги \(s.stepFunction)(\"…\") { … }: видны в отчёте Xcode и Allure.",
             subjects: { testFunctions($0).count }) { c, r in
            for (type, fn) in testFunctions(c) where !calls(in: fn).contains(s.stepFunction) {
                r.report(type.file, fn, "\(type.name).\(fn.name.text): тест без шагов — оберните в \(s.stepFunction)(\"…\") { … }")
            }
        }
    }

    // ---------- 9. Нет общего состояния ----------

    public var noSharedMutableState: Rule {
        Rule(name: "no-shared-mutable-state",
             summary: "В файлах тестов нет хранимых static var и var на уровне файла: тесты не зависят от порядка.",
             subjects: { testFiles($0).count }) { c, r in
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
    }

    // ---------- 10. Пропуск — с причиной ----------

    /// Аргумент — непустая строка или выражение (переменная с текстом). Пустая строка `""` причиной не считается.
    static func isReason(_ arg: LabeledExprSyntax?) -> Bool {
        guard let arg else { return false }
        guard let literal = arg.expression.as(StringLiteralExprSyntax.self) else { return true }
        return !literal.segments.trimmedDescription.trimmingCharacters(in: .whitespaces).isEmpty
    }

    public var skipHasReason: Rule {
        Rule(name: "skip-has-reason",
             summary: "XCTSkip / XCTSkipIf / XCTSkipUnless — только с непустой причиной: XCTSkip(\"TASK-123: …\").",
             subjects: { testFunctions($0).count }) { c, r in
            // Номер аргумента с причиной: у XCTSkip — первый, у XCTSkipIf/Unless — второй.
            let reasonIndex = ["XCTSkip": 0, "XCTSkipIf": 1, "XCTSkipUnless": 1]
            for file in c.files {
                for call in calls(file) {
                    guard let index = reasonIndex[call.callee] else { continue }
                    let args = Array(call.arguments)
                    if !Self.isReason(index < args.count ? args[index] : nil) {
                        r.report(file, call, "\(call.callee) без причины — напишите, почему и до какой задачи")
                    }
                }
            }
        }
    }

    /// Все правила по порядку, включая выключенные.
    public var all: [Rule] {
        [testsUseScreensOnly, noSleeps, screensAreNamedAndPlaced, screensFolderHoldsOnlyScreens,
         testsAreNamedAndPlaced, testsExtendBaseTestCase, screensDependOnlyOnAccessibilityIDs, testsDoNotUseAppCode,
         testClassesHaveFeature, testsHaveDisplayName, screensUseAccessibilityIDs, testsAreSplitIntoSteps,
         noSharedMutableState, skipHasReason]
    }

    /// Правила без выключенных в `disabledRules`.
    public var enabled: [Rule] { all.filter { !s.disabledRules.contains($0.name) } }
}
