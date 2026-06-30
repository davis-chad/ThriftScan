import SwiftUI

struct HistoryDetailView: View {
    let record: ScanRecord

    var body: some View {
        AnalysisResultView(
            result: record.analysisResult,
            thriftPrice: record.thriftPrice,
            thumbnail: record.thumbnailData.flatMap { UIImage(data: $0) },
            viewModel: ScanViewModel()
        )
        .navigationTitle(record.brand)
        .onAppear {
            // Readonly mode — no saving needed here
        }
    }
}
