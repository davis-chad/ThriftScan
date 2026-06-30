import SwiftUI

@MainActor
struct MainTabView: View {
    let settings: AppSettings

    @State private var scanViewModel: ScanFlowViewModel
    @State private var historyViewModel = ScanHistoryViewModel()

    init(settings: AppSettings) {
        self.settings = settings
        let service = ItemAnalysisService(settings: settings)
        _scanViewModel = State(initialValue: ScanFlowViewModel(analysisService: service))
    }

    var body: some View {
        TabView {
            NewScanFlowRootView(viewModel: scanViewModel)
                .tabItem {
                    Label("Scan", systemImage: "camera.viewfinder")
                }

            HistoryScreen(historyViewModel: historyViewModel)
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }

            SettingsScreen(settings: settings)
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
    }
}
