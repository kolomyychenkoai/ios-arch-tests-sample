import SwiftUI

@main
struct CatalogApp: App {
    private let api: CatalogAPI = {
        var api = CatalogAPI()
        #if DEBUG
        if let session = StubURLProtocol.install(from: ProcessInfo.processInfo.environment) {
            api.session = session
        }
        #endif
        return api
    }()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                CatalogView(model: CatalogModel(api: api), api: api)
            }
        }
    }
}
