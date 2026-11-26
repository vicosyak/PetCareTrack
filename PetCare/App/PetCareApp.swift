import SwiftUI

@main
struct PetCareApp: App {

    // Роутер — стан навігації, що живе стільки, скільки застосунок.
    @StateObject private var router = AppRouter()
    // Composition root: залежності створюються один раз тут і передаються вниз явно.
    private let container = AppContainer.live()

    var body: some Scene {
        WindowGroup {
            RootView(factory: container)
                .environmentObject(router)
        }
    }
}
