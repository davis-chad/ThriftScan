import Foundation
import UIKit

enum APIError: LocalizedError {
    case invalidURL
    case encodingFailed
    case networkError(Error)
    case invalidResponse
    case serverError(Int, String)
    case decodingFailed(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid backend URL. Check Settings."
        case .encodingFailed: return "Failed to encode request."
        case .networkError(let e): return "Network error: \(e.localizedDescription)"
        case .invalidResponse: return "Invalid server response."
        case .serverError(let code, let msg): return "Server error \(code): \(msg)"
        case .decodingFailed(let e): return "Failed to decode response: \(e.localizedDescription)"
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60
        config.timeoutIntervalForResource = 120
        self.session = URLSession(configuration: config)
    }

    func analyzeItem(images: [UIImage], thriftPrice: Double, baseURL: String) async throws -> AnalysisResult {
        guard let url = URL(string: "\(baseURL)/analyze-item") else {
            throw APIError.invalidURL
        }

        let base64Images = images.compactMap { image -> String? in
            guard let data = image.jpegData(compressionQuality: 0.75) else { return nil }
            return data.base64EncodedString()
        }

        let requestBody = AnalyzeItemRequest(thriftPrice: thriftPrice, images: base64Images)

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            throw APIError.encodingFailed
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw APIError.serverError(httpResponse.statusCode, message)
        }

        do {
            return try JSONDecoder().decode(AnalysisResult.self, from: data)
        } catch {
            throw APIError.decodingFailed(error)
        }
    }
}
