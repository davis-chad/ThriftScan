import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var tempURL: String = ""
    @FocusState private var isURLFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("http://localhost:8000", text: $settings.baseURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($isURLFocused)
                } header: {
                    Text("Backend URL")
                } footer: {
                    Text("The base URL for your /analyze-item API endpoint. No trailing slash.")
                }

                Section {
                    Toggle("Use Mock Data", isOn: $settings.useMockData)
                } header: {
                    Text("Testing")
                } footer: {
                    Text("When enabled, the app returns a sample analysis without hitting the backend. Useful for UI testing.")
                }

                Section("About") {
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    LabeledContent("Build", value: Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppSettings.shared)
}
