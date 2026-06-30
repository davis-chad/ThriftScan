import SwiftData
import SwiftUI
import UIKit

struct HistoryScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ScanRecord.createdAt, order: .reverse) private var scans: [ScanRecord]
    let historyViewModel: ScanHistoryViewModel

    var body: some View {
        NavigationStack {
            Group {
                if scans.isEmpty {
                    ContentUnavailableView(
                        "No scans yet",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Complete a scan to build your resale notebook.")
                    )
                } else {
                    List {
                        ForEach(scans, id: \.id) { record in
                            NavigationLink(value: record.id) {
                                HistoryRow(record: record)
                            }
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("History")
            .navigationDestination(for: UUID.self) { id in
                if let record = scans.first(where: { $0.id == id }) {
                    HistoryDetailScreen(record: record)
                }
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            guard scans.indices.contains(index) else { continue }
            let record = scans[index]
            historyViewModel.delete(record, modelContext: modelContext)
        }
        try? modelContext.save()
    }
}

private struct HistoryRow: View {
    let record: ScanRecord

    private var thumbnail: some View {
        Group {
            if let data = record.thumbnailData, let ui = UIImage(data: data) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "tshirt")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 52, height: 52)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .background(RoundedRectangle(cornerRadius: 8).fill(.quaternary))
    }

    private var tier: Recommendation? {
        guard let a = try? record.decodedAnalysis() else { return nil }
        return a.recommendationValue
    }

    private var headline: String {
        guard let a = try? record.decodedAnalysis() else { return "Scan" }
        let brand = a.brand?.isEmpty == false ? a.brand! : "Unknown brand"
        let type = a.itemType?.isEmpty == false ? a.itemType! : "Item"
        return "\(brand) · \(type)"
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            thumbnail
            VStack(alignment: .leading, spacing: 6) {
                Text(headline)
                    .font(.headline)
                HStack {
                    Text(record.createdAt, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(record.thriftPrice, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                        .font(.caption.monospacedDigit())
                    if let tier {
                        Text(tierLabel(tier))
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(tierColor(tier).opacity(0.15))
                            .foregroundStyle(tierColor(tier))
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func tierLabel(_ tier: Recommendation) -> String {
        switch tier {
        case .buy: "Buy"
        case .maybe: "Maybe"
        case .pass: "Pass"
        }
    }

    private func tierColor(_ tier: Recommendation) -> Color {
        switch tier {
        case .buy: .green
        case .maybe: .orange
        case .pass: .red
        }
    }
}
