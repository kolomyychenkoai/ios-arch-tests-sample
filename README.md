# Архтесты для UI-тестов iOS: образец

Маленькое приложение на SwiftUI, UI-тесты на XCUITest, написанные по правилам, и архтесты, которые эти правила
проверяют. Образец, чтобы перенести архтесты в рабочие репозитории с автотестами. Пара к
`android-arch-tests-sample` — те же 14 правил, то же приложение «Каталог».

Архтест читает исходники UI-тестов (через [SwiftSyntax](https://github.com/swiftlang/swift-syntax), на нём же
построен Harmonize) и падает, если тест написан не по правилам: ищет элемент сам, а не через экран, ставит паузу,
лежит не в той папке, без метки Allure и т. д. Симулятор и проект Xcode для этого не нужны — это отдельный пакет
Swift, идёт за секунду.

## Что внутри

| Папка | Что там |
|---|---|
| `App/` | Приложение «Каталог»: SwiftUI, список, поиск, карточка, экран ошибки. |
| `Shared/` | `AccessibilityID` — идентификаторы элементов, общие для приложения и тестов; формат подменных ответов. |
| `UITests/Screens` | Экраны (протокол `Screen`). Все элементы — только здесь. |
| `UITests/Tests` | 12 UI-тестов: каждый наследует `BaseTestCase`, разбит на `step`, с `feature` и `displayName`. |
| `UITests/Support` | `BaseTestCase`, подменные ответы сервера, тестовые данные, проверки с ожиданием. |
| `ArchTests/` | Пакет архтестов: правила (`UITestRules.swift`), их запуск на настоящих тестах и на плохих примерах, список исключений. |
| `arch-violations/` | Плохие примеры, по папке на правило. В проект Xcode не входят. |
| `project.yml` | Описание проекта для [XcodeGen](https://github.com/yonaskolb/XcodeGen): `Catalog.xcodeproj` собирается из него и в git не лежит. |

Подменный сервер: тест кладёт ответы в окружение запуска (`server.on("items", …)`), приложение в сборке Debug
отдаёт их вместо сети (`App/StubURLProtocol.swift`). Своих портов и HTTP-сервера нет.

## Правила

| Имя | Что требует |
|---|---|
| `tests-use-screens-only` | В тестах нет `app.buttons[…]`, `descendants(…)`, `coordinate(…)`, `XCUIApplication()` — только экраны. |
| `no-sleeps` | Нигде в UI-тестах нет `sleep`, `usleep`, `Thread.sleep`, `Task.sleep`, `RunLoop.run`. Ждём элемент. |
| `screens-are-named-and-placed` | Экран (тип с `Screen`) лежит в `Screens/` и называется `…Screen`. |
| `screens-folder-holds-only-screens` | В `Screens/` нет ничего, кроме экранов. |
| `tests-are-named-and-placed` | Класс с `func test…` лежит в `Tests/` и называется `…Tests`. |
| `tests-extend-base-test-case` | Класс тестов наследует `BaseTestCase` напрямую — не `XCTestCase` и не другой тест. |
| `screens-depend-only-on-accessibility-ids` | Экран не ссылается на типы из `Tests/` и `Support/` и не делает `XCTAssert`. |
| `tests-do-not-use-app-code` | Тест не импортирует приложение (`@testable import`) и не берёт `AccessibilityID` — только экраны. |
| `test-classes-have-feature` | Класс тестов переопределяет `feature` — раздел в Allure. |
| `tests-have-display-name` | Каждый тест вызывает `displayName("…")`. |
| `screens-use-accessibility-ids` | В экранах нет `app.buttons["строка"]` и `identifier: "строка"` — только `AccessibilityID`. |
| `tests-are-split-into-steps` | Тело теста — `step("…") { … }`. |
| `no-shared-mutable-state` | В файлах тестов нет `static var` (хранимых) и `var` на уровне файла. |
| `skip-has-reason` | `XCTSkip`, `XCTSkipIf`, `XCTSkipUnless` — только с причиной. |

## Как устроено

- Каждое правило — значение `Rule` в `UITestRules.swift`: что проверяет и как. Одно и то же правило проверяет
  настоящие тесты (`UITestsArchTests`) и плохие примеры (`RulesCatchViolationsTests`).
- Правило возвращает список нарушений «файл:строка: [правило] что не так» — так его видно и в Xcode, и в CI.
- `RulesCatchViolationsTests`: правило обязано назвать каждый `arch-violations/<правило>/**/Bad*.swift` и не жаловаться
  на остальные файлы в папке. Так видно, что правило ловит, а не просто зелёное.
- Если правилу нечего проверять (переименовали папку или базовый класс), это нарушение, а не зелёный тест.
- Новое правило: значение в `UITestRules`, строка в `UITestRules.all`, папка `arch-violations/<имя>/` с `Bad*.swift`.

## Запуск

```bash
scripts/arch-tests.sh            # архтесты: с Xcode — swift test, без него — в контейнере Swift (Docker)
scripts/ui-tests.sh              # сами UI-тесты: нужны Xcode и XcodeGen (brew install xcodegen)
scripts/ui-tests.sh SearchTests  # один класс
```

Или открыть в Xcode: `xcodegen generate && open Catalog.xcodeproj`, схема `Catalog`, ⌘U.
Архтесты — `open ArchTests/Package.swift`, ⌘U.

Метки Allure пишутся шагами с особыми именами: `allure.label.feature:…`, `allure.name:…` — их понимает
конвертер `.xcresult` в Allure. Сам конвертер в этом образце не подключён.

## Как перенести в рабочую репу

1. Скопировать папку `ArchTests/` целиком (пакет Swift, от проекта Xcode не зависит).
2. В `UITestRules.swift` поменять константы сверху: имена папок `Tests`/`Screens`/`Support`, базовый класс,
   протокол экрана, тип с идентификаторами, модуль приложения.
3. В `UITestsArchTests` указать папку UI-тестов (`Codebase.load("UITests")`), в `Codebase.repoRoot` — файл,
   по которому искать корень репозитория (сейчас `project.yml`).
4. Если экраны у вас — классы-наследники, а не протокол, поменять выборку `screens(_:)` (одна строка).
   Если шаги и имя в отчёте пишутся по-другому (свой `step`, `XCTContext.runActivity`), поменять имена в
   `testsAreSplitIntoSteps` и `testsHaveDisplayName`.
5. Убрать правила, которые у вас не нужны, добавить свои — с плохим примером на каждое.
6. Запустить. На старом коде правила почти наверняка упадут: записать нарушающие файлы в
   `ArchTests/baseline/<правило>.txt` (см. `ArchTests/baseline/README.md`) — новые тесты проверяются сразу,
   а список чистить задачами.
7. Включить `cd ArchTests && swift test` в CI на каждый PR — пример в `.github/workflows/tests.yml`.

## Версии

Swift 6.3, SwiftSyntax 602–604, iOS 17+, XcodeGen 2.46.
