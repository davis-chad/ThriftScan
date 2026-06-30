import Foundation
import Observation
import SwiftData
import SwiftUI
import UIKit

enum ScanStep: Equatable {
    case photos
    case price
    case analyzing
    case result(AnalysisResponse)
}

@MainActor
@Observable
final class ScanFlowViewModel {
    private let analysisService: ItemAnalysisService

    var step: ScanStep = .photos
    var images: [UIImage] = []
    var priceText: String = ""
    var isAnalyzing = false
    var lastErrorMessage: String?
    /// Price sent to the API for the current `result` (used when saving history).
    var submittedThriftPrice: Double?

    init(analysisService: ItemAnalysisService) {
        self.analysisService = analysisService
    }

    static let minPhotos = 2
    static let maxPhotos = 4

    var canProceedFromPhotos: Bool {
        images.count >= Self.minPhotos && images.count <= Self.maxPhotos
    }

    var parsedPrice: Double? {
        let trimmed = priceText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let formatter = NumberFormatter()
        formatter.locale = Locale.current
        formatter.numberStyle = .decimal
        return formatter.number(from: trimmed)?.doubleValue
    }

    var canSubmitPrice: Bool {
        guard let p = parsedPrice, p >= 0 else { return false }
        return canProceedFromPhotos
    }

    func addImage(_ image: UIImage) {
        guard images.count < Self.maxPhotos else { return }
        images.append(image)
    }

    func removeImage(at index: Int) {
        guard images.indices.contains(index) else { return }
        images.remove(at: index)
    }

    func goBack() {
        lastErrorMessage = nil
        switch step {
        case .photos:
            break
        case .price:
            step = .photos
        case .analyzing:
            step = .price
        case .result:
            reset()
        }
    }

    func reset() {
        step = .photos
        images = []
        priceText = ""
        isAnalyzing = false
        lastErrorMessage = nil
        submittedThriftPrice = nil
    }

    func submitAnalysis() async {
        guard let price = parsedPrice else {
            lastErrorMessage = "Enter a valid price."
            return
        }
        guard canProceedFromPhotos else {
            lastErrorMessage = "Add between \(Self.minPhotos) and \(Self.maxPhotos) photos."
            return
        }

        isAnalyzing = true
        lastErrorMessage = nil
        step = .analyzing

        do {
            let response = try await analysisService.analyze(images: images, thriftPrice: price)
            submittedThriftPrice = price
            step = .result(response)
        } catch {
            step = .price
            lastErrorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }

        isAnalyzing = false
    }

    func persistCompletedScan(modelContext: ModelContext) throws {
        guard case let .result(response) = step else { return }
        guard let price = submittedThriftPrice ?? parsedPrice else { return }

        let names = try PhotoStorageService.saveJPEGImages(images)
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .useDefaultKeys
        let data = try encoder.encode(response)
        let thumbnailData = images.first.flatMap { AnalysisAPIClient.jpegPayloads(from: [$0], maxDimension: 320, quality: 0.75).first }

        let record = ScanRecord(
            thriftPrice: price,
            photoRelativeNames: names,
            analysisPayload: data,
            thumbnailData: thumbnailData
        )
        modelContext.insert(record)
        try modelContext.save()
    }
}
