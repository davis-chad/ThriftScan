import Foundation
import Observation
import SwiftData

@Observable
final class ScanHistoryViewModel {
    func displayTitle(for record: ScanRecord) -> String {
        guard let analysis = try? record.decodedAnalysis() else {
            return "Unreadable scan"
        }
        let brand = analysis.brand ?? "Unknown brand"
        let type = analysis.itemType ?? "Item"
        return "\(brand) · \(type)"
    }

    func delete(_ record: ScanRecord, modelContext: ModelContext) {
        let names = record.photoRelativeNames
        modelContext.delete(record)
        PhotoStorageService.deleteImages(relativeNames: names)
    }
}
