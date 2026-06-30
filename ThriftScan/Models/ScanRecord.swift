import Foundation
import SwiftData

@Model
final class ScanRecord {
    var id: UUID
    var createdAt: Date
    var thriftPrice: Double
    var photoRelativeNames: [String]
    var analysisPayload: Data
    var thumbnailData: Data?

    init(
        thriftPrice: Double,
        photoRelativeNames: [String],
        analysisPayload: Data,
        thumbnailData: Data? = nil
    ) {
        self.id = UUID()
        self.createdAt = Date()
        self.thriftPrice = thriftPrice
        self.photoRelativeNames = photoRelativeNames
        self.analysisPayload = analysisPayload
        self.thumbnailData = thumbnailData
    }

    func decodedAnalysis() throws -> AnalysisResponse {
        try JSONDecoder().decode(AnalysisResponse.self, from: analysisPayload)
    }
}
