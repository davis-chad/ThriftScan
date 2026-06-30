import Foundation
import UIKit
import PhotosUI
import SwiftUI

@MainActor
final class ScanViewModel: ObservableObject {
    @Published var selectedImages: [UIImage] = []
    @Published var thriftPrice: String = ""
    @Published var isAnalyzing: Bool = false
    @Published var analysisResult: AnalysisResult?
    @Published var errorMessage: String?
    @Published var navigateToResult: Bool = false

    var thriftPriceValue: Double {
        Double(thriftPrice) ?? 0
    }

    var canAnalyze: Bool {
        !selectedImages.isEmpty && thriftPriceValue > 0 && !isAnalyzing
    }

    func addImage(_ image: UIImage) {
        guard selectedImages.count < 4 else { return }
        selectedImages.append(image)
    }

    func removeImage(at index: Int) {
        guard selectedImages.indices.contains(index) else { return }
        selectedImages.remove(at: index)
    }

    func moveToNextStep() {
        // validation before proceeding to price input
        errorMessage = selectedImages.isEmpty ? "Please add at least one photo." : nil
    }

    func analyzeItem(settings: AppSettings) async {
        guard canAnalyze else { return }

        isAnalyzing = true
        errorMessage = nil
        analysisResult = nil

        do {
            if settings.useMockData {
                // Simulate network delay for realistic testing
                try await Task.sleep(nanoseconds: 1_500_000_000)
                analysisResult = MockData.analysisResult
            } else {
                analysisResult = try await APIClient.shared.analyzeItem(
                    images: selectedImages,
                    thriftPrice: thriftPriceValue,
                    baseURL: settings.baseURL
                )
            }
            navigateToResult = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isAnalyzing = false
    }

    func reset() {
        selectedImages = []
        thriftPrice = ""
        analysisResult = nil
        errorMessage = nil
        navigateToResult = false
        isAnalyzing = false
    }
}
