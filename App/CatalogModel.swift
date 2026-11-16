import Foundation
import Observation

@MainActor
@Observable
final class CatalogModel {
    enum ListState: Equatable {
        case loading
        case content([Item])
        case empty
        case error(String)
    }

    var query = ""
    private(set) var state: ListState = .loading
    private let api: CatalogAPI

    init(api: CatalogAPI) {
        self.api = api
    }

    func load() async {
        state = .loading
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        do {
            let items = try await api.items(query: trimmed.isEmpty ? nil : trimmed)
            state = items.isEmpty ? .empty : .content(items)
        } catch let error as APIError {
            state = .error(error.userMessage)
        } catch {
            state = .error("Something went wrong")
        }
    }

    func clear() async {
        query = ""
        await load()
    }
}

@MainActor
@Observable
final class DetailsModel {
    enum State: Equatable {
        case loading
        case content(ItemDetails)
        case error(String)
    }

    private(set) var state: State = .loading
    private let api: CatalogAPI
    let id: Int

    init(api: CatalogAPI, id: Int) {
        self.api = api
        self.id = id
    }

    func load() async {
        state = .loading
        do {
            state = .content(try await api.item(id: id))
        } catch let error as APIError {
            state = .error(error.userMessage)
        } catch {
            state = .error("Something went wrong")
        }
    }
}
