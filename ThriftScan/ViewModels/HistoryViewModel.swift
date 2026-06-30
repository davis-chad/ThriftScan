import Foundation
import SwiftData

@MainActor
final class HistoryViewModel: ObservableObject {
    @Published var searchText: String = ""

    func filteredRecords(_ records: [ScanRecord]) -> [ScanRecord] {
        guard !searchText.isEmpty else { return records }
        let query = searchText.lowercased()
        return records.filter {
            $0.brand.lowercased().contains(query) ||
            $0.itemType.lowercased().contains(query) ||
            $0.category.lowercased().contains(query) ||
            $0.recommendation.lowercased().contains(query)
        }
    }

    func deleteRecords(_ records: [ScanRecord], at offsets: IndexSet, from context: ModelContext) {
        let filtered = filteredRecords(records)
        for index in offsets {
            context.delete(filtered[index])
        }
    }
}
