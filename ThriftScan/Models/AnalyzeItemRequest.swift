import Foundation

/// Codable request contract documentation for `POST /analyze-item`.
/// The app currently sends multipart form data (`images` + `thrift_price`) for uploads.
struct AnalyzeItemRequest: Codable, Sendable {
    var thriftPrice: Double
    var imagesBase64: [String]

    enum CodingKeys: String, CodingKey {
        case thriftPrice = "thrift_price"
        case imagesBase64 = "images"
    }
}
