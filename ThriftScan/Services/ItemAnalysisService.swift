import Foundation
import UIKit

/// Chooses mock vs live API based on `AppSettings` — keeps API keys off-device (configure URL only).
struct ItemAnalysisService {
    var settings: AppSettings
    var apiClient: AnalysisAPIClient

    init(settings: AppSettings, apiClient: AnalysisAPIClient = AnalysisAPIClient()) {
        self.settings = settings
        self.apiClient = apiClient
    }

    func analyze(images: [UIImage], thriftPrice: Double) async throws -> AnalysisResponse {
        if settings.useMockAPI {
            do {
                return try MockAnalysisProvider.loadBundledResponse()
            } catch {
                return MockAnalysisProvider.syntheticResponse(thriftPrice: thriftPrice)
            }
        }

        let endpoint = try settings.analyzeItemEndpoint()
        let jpegs = AnalysisAPIClient.jpegPayloads(from: images)
        guard jpegs.count == images.count else {
            throw AnalysisAPIError.noImages
        }
        return try await apiClient.analyzeItem(
            imageJPEGData: jpegs,
            thriftPrice: thriftPrice,
            endpoint: endpoint
        )
    }
}
