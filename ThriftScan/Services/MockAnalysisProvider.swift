import Foundation

enum MockAnalysisProvider {
    /// Loads `MockResponse.json` from the app bundle for offline testing.
    static func loadBundledResponse() throws -> AnalysisResponse {
        guard let url = Bundle.main.url(forResource: "MockResponse", withExtension: "json") else {
            throw MockAnalysisError.missingResource
        }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys
        return try decoder.decode(AnalysisResponse.self, from: data)
    }

    /// Deterministic mock based on price (no bundle required) — useful in previews/tests.
    static func syntheticResponse(thriftPrice: Double) -> AnalysisResponse {
        AnalysisResponse(
            brand: "Example Brand",
            category: "Outerwear",
            itemType: "Wool coat",
            gender: "Women",
            color: "Camel",
            material: "Wool blend",
            pattern: "Solid",
            styleKeywords: ["minimal", "classic", "tailored"],
            suggestedSearchQueries: [
                "example brand camel wool coat women",
                "vintage wool coat tailored",
            ],
            conditionChecklist: [
                "Check lining for tears",
                "Inspect seams at shoulders",
                "Verify buttons and belt hardware",
            ],
            estimatedResaleLow: 45,
            estimatedResaleHigh: 95,
            suggestedListPrice: 79,
            expectedSalePrice: 62,
            estimatedNetProfit: max(0, 62 - thriftPrice - 8),
            recommendation: thriftPrice < 35 ? "Buy" : (thriftPrice < 55 ? "Maybe" : "Pass"),
            reasoning:
                "Mock analysis: margins depend on fees and velocity; verify comps before buying."
        )
    }
}

enum MockAnalysisError: Error {
    case missingResource
}
