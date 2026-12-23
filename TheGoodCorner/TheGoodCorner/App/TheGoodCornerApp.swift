import SwiftUI

@main
struct TheGoodCornerApp: App {
    var body: some Scene {
        WindowGroup {
            ListingsView(repository: LiveListingsRepository())
        }
    }
}
