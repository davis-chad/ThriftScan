import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ScanRecord.createdAt, order: .reverse) private var records: [ScanRecord]
    @StateObject private var viewModel = HistoryViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    emptyState
                } else {
                    recordsList
                }
            }
            .navigationTitle("Scan History")
            .searchable(text: $viewModel.searchText, prompt: "Search brand, type...")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("No scans yet")
                .font(.title3)
                .fontWeight(.semibold)
            Text("Your scan history will appear here after you analyze items.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }

    private var recordsList: some View {
        List {
            ForEach(viewModel.filteredRecords(records)) { record in
                NavigationLink(destination: HistoryDetailView(record: record)) {
                    HistoryRowView(record: record)
                }
            }
            .onDelete { offsets in
                viewModel.deleteRecords(records, at: offsets, from: modelContext)
            }
        }
        .listStyle(.plain)
    }
}

struct HistoryRowView: View {
    let record: ScanRecord

    private var recommendationColor: Color {
        switch record.recommendationEnum {
        case .buy: return .green
        case .maybe: return .orange
        case .pass: return .red
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            if let data = record.thumbnailData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipped()
                    .cornerRadius(8)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.tertiarySystemBackground))
                    .frame(width: 56, height: 56)
                    .overlay {
                        Image(systemName: "tshirt")
                            .foregroundStyle(.secondary)
                    }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(record.brand)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text("\(record.gender) \(record.itemType)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(record.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Image(systemName: record.recommendationEnum.systemImage)
                    .foregroundStyle(recommendationColor)
                    .font(.title3)
                Text(currencyString(record.estimatedNetProfit))
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(record.estimatedNetProfit > 0 ? .green : .red)
            }
        }
        .padding(.vertical, 4)
    }

    private func currencyString(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: value)) ?? "$\(value)"
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: ScanRecord.self, inMemory: true)
}
