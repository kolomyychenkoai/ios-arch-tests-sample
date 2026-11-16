import XCTest

final class CatalogListTests: BaseTestCase {
    override class var feature: String { "Каталог" }

    func testListShowsItems() {
        displayName("Список показывает товары с сервера")
        let catalog = CatalogScreen(app: app)
        step("Сервер отдаёт три товара, открываем приложение") {
            server.on("items", Responses.items(Fixtures.items(3)))
            launch()
        }
        step("Все три товара на экране") {
            Expect.shown(catalog.item(1))
            Expect.shown(catalog.item(2))
            Expect.shown(catalog.item(3))
        }
    }

    func testPriceIsFormatted() {
        displayName("Цена показана в долларах с двумя знаками")
        let catalog = CatalogScreen(app: app)
        step("Сервер отдаёт один товар, открываем приложение") {
            server.on("items", Responses.items([Fixtures.item(1, price: 9.5)]))
            launch()
        }
        step("В строке цена $9.50") {
            Expect.textContains(catalog.item(1), "$9.50")
        }
    }

    func testEmptyResponseShowsEmptyState() {
        displayName("Пустой ответ — экран «ничего не найдено»")
        let catalog = CatalogScreen(app: app)
        step("Сервер отдаёт пустой список, открываем приложение") {
            server.on("items", Responses.items([]))
            launch()
        }
        step("Виден экран пустого списка") {
            Expect.shown(catalog.empty)
        }
    }
}
