import SwiftUI

struct SettingsScreen: View {
    @Bindable var settings: AppSettings

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Use mock responses", isOn: $settings.useMockAPI)
                    Text("When enabled, the app loads bundled `MockResponse.json` (or a built-in synthetic fallback) so you can demo without a server.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("Development")
                }

                Section {
                    TextField("Backend base URL", text: $settings.backendBaseURLString)
                        #if os(iOS)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.URL)
                            .autocorrectionDisabled()
                        #endif
                        .accessibilityLabel("Backend base URL")

                    if let resolved = settings.resolvedAnalyzeURL?.absoluteString {
                        Text("Full analyze URL: \(resolved)")
                            .font(.footnote.monospaced())
                            .textSelection(.enabled)
                    }

                    Text("Example: `http://192.168.1.10:8080` on device, or `http://localhost:8080` in the simulator. No API keys are stored in the app.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("Backend")
                } footer: {
                    Text("Configure authentication at the transport layer if needed (e.g., VPN or backendAllowlisting). This MVP sends anonymous multipart uploads.")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
