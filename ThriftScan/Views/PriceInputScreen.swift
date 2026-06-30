import SwiftUI

struct PriceInputScreen: View {
    @Bindable var viewModel: ScanFlowViewModel
    @Binding var path: [ScanRoute]

    var body: some View {
        Form {
            Section {
                TextField("Thrift store price", text: $viewModel.priceText)
                    .keyboardType(.decimalPad)
                    #if os(iOS)
                        .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityLabel("Thrift store price")

                if let parsed = viewModel.parsedPrice {
                    Text("Parsed as \(parsed, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("What does the tag say?")
            } footer: {
                Text("Enter the full ticket price before discounts.")
            }

            Section {
                Button {
                    Task { await submit() }
                } label: {
                    if viewModel.isAnalyzing {
                        HStack {
                            ProgressView()
                            Text("Analyzing…")
                        }
                    } else {
                        Text("Analyze Item")
                    }
                }
                .frame(maxWidth: .infinity)
                .disabled(!viewModel.canSubmitPrice || viewModel.isAnalyzing)
            }
        }
        .navigationTitle("Price")
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { viewModel.lastErrorMessage != nil },
                set: { if !$0 { viewModel.lastErrorMessage = nil } }
            ),
            actions: { Button("OK", role: .cancel) { viewModel.lastErrorMessage = nil } },
            message: { Text(viewModel.lastErrorMessage ?? "") }
        )
    }

    @MainActor
    private func submit() async {
        await viewModel.submitAnalysis()
        if case let .result(response) = viewModel.step {
            path.append(.result(response))
        }
    }
}
