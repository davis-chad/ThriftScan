import SwiftUI
import SwiftData

@main
struct ThriftScanApp: App {
    @State private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            MainTabView(settings: settings)
        }
        .modelContainer(PersistenceController.sharedModelContainer)
    }
}
