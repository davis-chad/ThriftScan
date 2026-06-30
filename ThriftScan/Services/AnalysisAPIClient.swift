import Foundation
import UIKit

enum AnalysisAPIError: LocalizedError, Equatable {
    case invalidURL
    case invalidResponse(statusCode: Int, body: String?)
    case decodingFailed
    case noImages

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid backend URL. Update it in Settings."
        case let .invalidResponse(code, body):
            let suffix = body.map { "\n\($0)" } ?? ""
            return "Server returned \(code).\(suffix)"
        case .decodingFailed:
            return "Could not read the server response."
        case .noImages:
            return "Add at least two photos before analyzing."
        }
    }
}

/// Multipart client for `POST /analyze-item`. No API keys are embedded; configure base URL in Settings.
struct AnalysisAPIClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// JPEG-compresses each image for upload (async-friendly preparation before `analyzeItem`).
    static func jpegPayloads(from images: [UIImage], maxDimension: CGFloat = 1600, quality: CGFloat = 0.82) -> [Data] {
        images.compactMap { scaledJPEG(from: $0, maxDimension: maxDimension, quality: quality) }
    }

    private static func scaledJPEG(from image: UIImage, maxDimension: CGFloat, quality: CGFloat) -> Data? {
        let size = image.size
        let maxSide = max(size.width, size.height)
        let scaled: UIImage
        if maxSide <= maxDimension {
            scaled = image
        } else {
            let scale = maxDimension / maxSide
            let newSize = CGSize(width: size.width * scale, height: size.height * scale)
            let renderer = UIGraphicsImageRenderer(size: newSize)
            scaled = renderer.image { _ in
                image.draw(in: CGRect(origin: .zero, size: newSize))
            }
        }
        return scaled.jpegData(compressionQuality: quality)
    }

    func analyzeItem(
        imageJPEGData: [Data],
        thriftPrice: Double,
        endpoint: URL
    ) async throws -> AnalysisResponse {
        guard !imageJPEGData.isEmpty else { throw AnalysisAPIError.noImages }

        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )

        var body = Data()
        let nl = "\r\n"

        for (index, data) in imageJPEGData.enumerated() {
            body.append("--\(boundary)\(nl)")
            body.append("Content-Disposition: form-data; name=\"images\"; filename=\"photo\(index).jpg\"\(nl)")
            body.append("Content-Type: image/jpeg\(nl)\(nl)")
            body.append(data)
            body.append(nl)
        }

        body.append("--\(boundary)\(nl)")
        body.append("Content-Disposition: form-data; name=\"thrift_price\"\(nl)\(nl)")
        body.append("\(thriftPrice)".data(using: .utf8)!)
        body.append(nl)

        body.append("--\(boundary)--\(nl)")
        request.httpBody = body

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw AnalysisAPIError.invalidResponse(statusCode: -1, body: nil)
        }
        guard (200 ... 299).contains(http.statusCode) else {
            let text = String(data: data, encoding: .utf8)
            throw AnalysisAPIError.invalidResponse(statusCode: http.statusCode, body: text)
        }

        do {
            return try JSONDecoder().decode(AnalysisResponse.self, from: data)
        } catch {
            throw AnalysisAPIError.decodingFailed
        }
    }
}

private extension Data {
    mutating func append(_ string: String) {
        if let d = string.data(using: .utf8) {
            append(d)
        }
    }
}
