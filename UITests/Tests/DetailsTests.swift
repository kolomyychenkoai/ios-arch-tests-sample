import XCTest

final class DetailsTests: BaseTestCase {
    override class var feature: String { "Карточка товара" }

    override func setUp() async throws {
        try await super.setUp()
        server.on("items", Responses.items(Fixtures.items(3)))
        for id in 1...3 {
            server.on("items/\(id)", Responses.details(Fixtures.details(id, inStock: id != 3)))
        }
    }

    func testDetailsShowItem() {
        displayName("Карточка показывает название, цену и описание")
        let catalog = CatalogScreen(app: app)
        var details: DetailsScreen!
        step("Открываем товар 2") {
            launch()
            details = catalog.open(2)
        }
        step("Название, цена и описание товара 2") {
            Expect.text(details.title, "Item 2")
            Expect.text(details.price, "$21.00")
            Expect.text(details.description, "Description of Item 2")
        }
    }

    func testOutOfStockIsShown() {
        displayName("Нет в наличии — так и написано")
        let catalog = CatalogScreen(app: app)
        var details: DetailsScreen!
        step("Открываем товар 3, его нет в наличии") {
            launch()
            details = catalog.open(3)
        }
        step("Написано «Out of stock»") {
            Expect.text(details.stock, "Out of stock")
        }
    }

    func testBackReturnsToList() {
        displayName("«Назад» возвращает к списку")
        let catalog = CatalogScreen(app: app)
        step("Открываем товар 1") {
            launch()
            Expect.shown(catalog.open(1).title)
        }
        step("Жмём «Назад» — снова список") {
            _ = DetailsScreen(app: app).goBack()
            Expect.shown(catalog.item(1))
        }
    }
}
