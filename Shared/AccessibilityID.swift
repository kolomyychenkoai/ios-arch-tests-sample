/// Идентификаторы элементов. Один файл на приложение и UI-тесты: переименовали здесь — поменялось везде.
/// Архтест разрешает обращаться к нему только из экранов (UITests/Screens).
enum AccessibilityID {
    static let searchField = "search_field"
    static let searchButton = "search_button"
    static let clearButton = "clear_button"
    static let loading = "loading"
    static let list = "item_list"
    static let empty = "empty"
    static let error = "error"
    static let errorMessage = "error_message"
    static let retry = "retry"
    static let detailsTitle = "details_title"
    static let detailsPrice = "details_price"
    static let detailsDescription = "details_description"
    static let detailsStock = "details_stock"

    static func item(_ id: Int) -> String { "item_\(id)" }
    static func itemPrice(_ id: Int) -> String { "item_price_\(id)" }
}

/// Ключи окружения запуска, через которые UI-тест передаёт приложению ответы сервера.
enum LaunchKey {
    static let stubs = "UITEST_STUBS"
}
