import Foundation

enum Recommendation: String, Codable, CaseIterable, Sendable, Hashable {
    case buy = "Buy"
    case maybe = "Maybe"
    case pass = "Pass"

    init(normalized rawValue: String) {
        switch rawValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "buy":
            self = .buy
        case "maybe":
            self = .maybe
        case "pass":
            self = .pass
        default:
            self = .maybe
        }
    }
}

/// Structured JSON returned by `POST /analyze-item`.
struct AnalysisResponse: Codable, Equatable, Hashable, Sendable {
    var brand: String?
    var category: String?
    var itemType: String?
    var gender: String?
    var color: String?
    var material: String?
    var pattern: String?
    var styleKeywords: [String]
    var suggestedSearchQueries: [String]
    var conditionChecklist: [String]
    var estimatedResaleLow: Double?
    var estimatedResaleHigh: Double?
    var suggestedListPrice: Double?
    var expectedSalePrice: Double?
    var estimatedNetProfit: Double?
    var recommendation: String
    var reasoning: String?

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

    var recommendationValue: Recommendation {
        Recommendation(normalized: recommendation)
    }
}
