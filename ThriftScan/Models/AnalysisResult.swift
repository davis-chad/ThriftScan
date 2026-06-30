import Foundation

// MARK: - API Request

struct AnalyzeItemRequest: Encodable {
    let thriftPrice: Double
    let images: [String] // base64-encoded JPEG strings

    enum CodingKeys: String, CodingKey {
        case thriftPrice = "thrift_price"
        case images
    }
}

// MARK: - API Response

struct AnalysisResult: Codable, Hashable {
    let brand: String
    let category: String
    let itemType: String
    let gender: String
    let color: String
    let material: String
    let pattern: String
    let styleKeywords: [String]
    let suggestedSearchQueries: [String]
    let conditionChecklist: [String]
    let estimatedResaleLow: Double
    let estimatedResaleHigh: Double
    let suggestedListPrice: Double
    let expectedSalePrice: Double
    let estimatedNetProfit: Double
    let recommendation: Recommendation
    let reasoning: String

    enum CodingKeys: String, CodingKey {
        case brand
        case category
        case itemType = "item_type"
        case gender
        case color
        case material
        case pattern
        case styleKeywords = "style_keywords"
        case suggestedSearchQueries = "suggested_search_queries"
        case conditionChecklist = "condition_checklist"
        case estimatedResaleLow = "estimated_resale_low"
        case estimatedResaleHigh = "estimated_resale_high"
        case suggestedListPrice = "suggested_list_price"
        case expectedSalePrice = "expected_sale_price"
        case estimatedNetProfit = "estimated_net_profit"
        case recommendation
        case reasoning
    }
}

// MARK: - Recommendation

enum Recommendation: String, Codable, Hashable, CaseIterable {
    case buy = "Buy"
    case maybe = "Maybe"
    case pass = "Pass"

    var systemImage: String {
        switch self {
        case .buy: return "checkmark.circle.fill"
        case .maybe: return "questionmark.circle.fill"
        case .pass: return "xmark.circle.fill"
        }
    }

    var displayTitle: String {
        switch self {
        case .buy: return "Buy It"
        case .maybe: return "Maybe"
        case .pass: return "Pass"
        }
    }
}
