import XCTest

final class SearchTests: BaseTestCase {
    override class var feature: String { "Поиск" }

    private func serveSearch() {
        server.on("items", Responses.items(Fixtures.items(5)))
        server.on("items?q=phone", Responses.items([Fixtures.item(7, title: "Phone 7")]))
        server.on("items?q=nothing", Responses.items([]))
    }

    func testSearchShowsMatches() {
        displayName("Поиск показывает только найденное")
        let catalog = CatalogScreen(app: app)
        step("Открываем каталог") {
            serveSearch()
            launch()
            Expect.shown(catalog.item(1))
        }
        step("Ищем «phone» — в списке один товар") {
            catalog.search("phone")
            Expect.shown(catalog.item(7))
            Expect.gone(catalog.item(1))
        }
    }

    func testSearchWithoutMatchesShowsEmpty() {
        displayName("Поиск без совпадений — экран «ничего не найдено»")
        let catalog = CatalogScreen(app: app)
        step("Открываем каталог") {
            serveSearch()
            launch()
            Expect.shown(catalog.item(1))
        }
        step("Ищем то, чего нет") {
            catalog.search("nothing")
            Expect.shown(catalog.empty)
        }
    }

    func testClearRestoresFullList() {
        displayName("«Очистить» возвращает весь список")
        let catalog = CatalogScreen(app: app)
        step("Открываем каталог и ищем «phone»") {
            serveSearch()
            launch()
            Expect.shown(catalog.item(1))
            catalog.search("phone")
            Expect.shown(catalog.item(7))
        }
        step("Жмём «Очистить» — снова пять товаров") {
            catalog.clearButton.tap()
            Expect.shown(catalog.item(1))
            Expect.shown(catalog.item(5))
        }
    }
}
