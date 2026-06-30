import SwiftUI

struct HistoryDetailScreen: View {
    let record: ScanRecord

    private var analysis: AnalysisResponse? {
        try? record.decodedAnalysis()
    }

    var body: some View {
        Group {
            if let analysis {
                ScrollView {
                    AnalysisSummaryContent(analysis: analysis, thriftPrice: record.thriftPrice)
                }
            } else {
                ContentUnavailableView(
                    "Missing analysis",
                    systemImage: "exclamationmark.triangle",
                    description: Text("This scan no longer has stored analysis data.")
                )
            }
        }
        .navigationTitle("Past Scan")
        .navigationBarTitleDisplayMode(.inline)
    }
}
