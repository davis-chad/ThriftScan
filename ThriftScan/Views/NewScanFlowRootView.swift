import SwiftUI

struct NewScanFlowRootView: View {
    @Bindable var viewModel: ScanFlowViewModel
    @State private var path: [ScanRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            PhotoPickerScreen(viewModel: viewModel)
                .navigationDestination(for: ScanRoute.self) { route in
                    switch route {
                    case .price:
                        PriceInputScreen(viewModel: viewModel, path: $path)
                    case let .result(analysis):
                        AnalysisResultScreen(analysis: analysis, viewModel: viewModel, path: $path)
                    }
                }
        }
    }
}
