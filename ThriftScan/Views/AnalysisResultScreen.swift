import SwiftData
import SwiftUI

struct AnalysisResultScreen: View {
    let analysis: AnalysisResponse
    @Bindable var viewModel: ScanFlowViewModel
    @Binding var path: [ScanRoute]
    @Environment(\.modelContext) private var modelContext

    @State private var didPersist = false

    var body: some View {
        ScrollView {
            AnalysisSummaryContent(analysis: analysis, thriftPrice: viewModel.submittedThriftPrice)

            Button {
                path.removeAll()
                viewModel.reset()
            } label: {
                Text("Scan Another Item")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding()
        }
        .navigationTitle("Analysis")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            guard !didPersist else { return }
            didPersist = true
            try? viewModel.persistCompletedScan(modelContext: modelContext)
        }
    }
}
