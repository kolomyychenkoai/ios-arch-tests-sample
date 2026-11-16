# Архтесты для UI-тестов iOS: образец

Маленькое приложение на SwiftUI, UI-тесты на XCUITest, написанные по правилам, и архтесты, которые эти правила
проверяют. Образец, чтобы перенести архтесты в рабочие репозитории с автотестами. Пара к
`android-arch-tests-sample` — те же 14 правил, то же приложение «Каталог».

Архтест читает исходники UI-тестов (через [SwiftSyntax](https://github.com/swiftlang/swift-syntax), на нём же
построен Harmonize) и падает, если тест написан не по правилам: ищет элемент сам, а не через экран, ставит паузу,
лежит не в той папке, без метки Allure и т. д. Симулятор и проект Xcode для этого не нужны — это отдельный пакет
Swift, идёт за секунду.

## Перенос в рабочую репу — четыре шага

1. Скопировать папку `ArchTests/` в корень репы. В ней пакет Swift с правилами, самопроверками и плохими примерами,
   от проекта Xcode он не зависит.
2. Поправить один файл — `ArchTests/Sources/ArchRules/ArchConfig.swift`: папка UI-тестов, имена папок
   тестов/экранов/помощников, базовый класс теста, что делает тип экраном (протокол или базовый класс), тип с
   идентификаторами, модуль приложения. Ненужные правила — в `disabledRules`.
3. `scripts/arch-tests.sh --update-baseline` (или `cd ArchTests && ARCH_UPDATE_BASELINE=1 swift test`) — нынешние
   нарушения уходят в списки исключений, новые будут ловиться.
4. В CI на каждый PR: `cd ArchTests && swift test`.

Проба: копия этой репы, перестроенная как «чужая»: папки `UITests/Pages` и `UITests/Cases`, экраны — классы от
`BasePage`, часть тестов вынесена в `extension`, файла `project.yml` нет. В `ArchConfig` поменялись три строки, код
правил не тронут. Новый тест в `extension` с `sleep` и `app.buttons[…]` упал по четырём правилам с файлом и строкой.

После каждого запуска — сводка в выводе и в `ArchTests/build/arch-summary.md`: по правилу — сколько файлов в
исключениях, какие строки уже можно удалить, какое правило выключено, каким правилам нечего проверять
(значит, в `ArchConfig` не та папка).

Корень репы ищется по `.git` вверх от пакета. Если `.git` нет (архив, особый CI) — задайте `ARCH_ROOT`.

## Что внутри

| Папка | Что там |
|---|---|
| `App/` | Приложение «Каталог»: SwiftUI, список, поиск, карточка, экран ошибки. |
| `Shared/` | `AccessibilityID` — идентификаторы элементов, общие для приложения и тестов; формат подменных ответов. |
| `UITests/Screens` | Экраны (протокол `Screen`). Все элементы — только здесь. |
| `UITests/Tests` | 12 UI-тестов: каждый наследует `BaseTestCase`, разбит на `step`, с `feature` и `displayName`. |
| `UITests/Support` | `BaseTestCase`, подменные ответы сервера, тестовые данные, проверки с ожиданием. |
| `ArchTests/Sources/ArchRules/ArchConfig.swift` | Настройки этой репы — единственный файл, который правится при переносе. |
| `ArchTests/Sources/ArchRules/UITestRules.swift` | Правила. Каждое возвращает список нарушений «файл:строка: [правило] что не так». |
| `ArchTests/violations/` | Плохие примеры, по папке на правило. В проект Xcode не входят. |
| `ArchTests/baseline/` | Списки исключений для старого кода. |
| `project.yml` | Описание проекта для [XcodeGen](https://github.com/yonaskolb/XcodeGen): `Catalog.xcodeproj` собирается из него и в git не лежит. |

Подменный сервер: тест кладёт ответы в окружение запуска (`server.on("items", …)`), приложение в сборке Debug
отдаёт их вместо сети (`App/StubURLProtocol.swift`). Своих портов и HTTP-сервера нет.

## Правила

| Имя | Что требует |
|---|---|
| `tests-use-screens-only` | В тестах нет `app.buttons[…]`, `app.descendants(…)`, `self.app.…`, `XCUIApplication()` — только экраны. `.children` или `.images` у своих объектов — не нарушение. |
| `no-sleeps` | Нигде в UI-тестах нет `sleep`, `usleep`, `Thread.sleep`, `Task.sleep`, `RunLoop.run`. Ждём элемент. |
| `screens-are-named-and-placed` | Экран (тип с протоколом `Screen` или наследник базового класса экрана, в том числе через `extension`) лежит в `Screens/` и называется `…Screen`. |
| `screens-folder-holds-only-screens` | В `Screens/` нет ничего, кроме экранов. |
| `tests-are-named-and-placed` | Класс тестов (наследник `XCTestCase` или `BaseTestCase`) лежит в `Tests/` и называется `…Tests`. Помощник с `func testData()` — не тест. |
| `tests-extend-base-test-case` | Класс тестов наследует `BaseTestCase` напрямую — не `XCTestCase` и не другой тест. |
| `screens-depend-only-on-accessibility-ids` | Экран не ссылается на типы из `Tests/` и `Support/` и не делает `XCTAssert`. |
| `tests-do-not-use-app-code` | Тест не импортирует приложение (`@testable import`) и не берёт `AccessibilityID` — только экраны. |
| `test-classes-have-feature` | Класс тестов переопределяет `feature` — раздел в Allure. |
| `tests-have-display-name` | Каждый тест вызывает `displayName("…")`. |
| `screens-use-accessibility-ids` | В экранах нет `app.buttons["строка"]` и `identifier: "строка"` — только `AccessibilityID`. |
| `tests-are-split-into-steps` | Тело теста — `step("…") { … }`. |
| `no-shared-mutable-state` | В файлах тестов нет хранимых `static var` (в том числе `nonisolated(unsafe)`) и `var` на уровне файла. Граница: `static let` с изменяемым классом (`static let cache = NSCache()`) правило не видит. |
| `skip-has-reason` | `XCTSkip`, `XCTSkipIf`, `XCTSkipUnless` — только с непустой причиной: `XCTSkip("")` тоже нарушение. |

## Как устроено

- Каждое правило — `Rule` в `UITestRules.swift`. Одно и то же правило проверяет настоящие тесты (`UITestsArchTests`,
  настройки из `ArchConfig`), плохие примеры (`RulesCatchViolationsTests`, настройки образца `ArchSettings.example`)
  и заполняет списки исключений. Поэтому самопроверки не ломаются, когда в `ArchConfig` свои папки.
- Методы из `extension SearchTests { … }` считаются тестами класса `SearchTests`. Предки ищутся по цепочке:
  `LoginScreen: BasePage`, `BasePage: Screen` — тоже экран.
- Правило возвращает список нарушений «файл:строка: [правило] что не так» — так его видно и в Xcode, и в CI.
- `RulesCatchViolationsTests`: правило обязано назвать каждый `ArchTests/violations/<правило>/**/Bad*.swift` и не жаловаться
  на остальные файлы в папке. Так видно, что правило ловит, а не просто зелёное.
- Если правилу нечего проверять (переименовали папку или базовый класс), это нарушение, а не зелёный тест.
- Новое правило: `Rule` в `UITestRules`, строка в `all`, папка `ArchTests/violations/<имя>/` с `Bad*.swift`.

## Запуск

```bash
scripts/arch-tests.sh            # архтесты: если выбран Xcode (xcode-select) — swift test, иначе — в контейнере Swift (Docker)
scripts/arch-tests.sh --update-baseline   # записать нынешние нарушения в списки исключений
scripts/ui-tests.sh              # сами UI-тесты: нужны Xcode и XcodeGen (brew install xcodegen)
scripts/ui-tests.sh SearchTests  # один класс
```

Или открыть в Xcode: `xcodegen generate && open Catalog.xcodeproj`, схема `Catalog`, ⌘U.
Архтесты — `open ArchTests/Package.swift`, ⌘U.

Метки Allure пишутся шагами с особыми именами: `allure.label.feature:…`, `allure.name:…`. **Не проверено**, что
их понимает конвертер `.xcresult` в Allure: конвертер здесь не подключён, а XCUITest ещё не запускались (нужен Xcode
или CI). Сами архтесты от этого не зависят.

CI: файл `.github/workflows/tests.yml` лежит в ветке `ci/tests` (для отправки нужно право `workflow` у токена).

## Версии

Swift 6.3, SwiftSyntax 602–604, iOS 17+, XcodeGen 2.46.
