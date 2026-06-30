import Foundation

enum MockData {
    static let analysisResult = AnalysisResult(
        brand: "Levi's",
        category: "Bottoms",
        itemType: "Jeans",
        gender: "Men's",
        color: "Medium Blue Wash",
        material: "100% Cotton Denim",
        pattern: "Solid",
        styleKeywords: ["vintage", "straight leg", "classic", "workwear"],
        suggestedSearchQueries: [
            "Levi's 501 jeans men's 32x30",
            "vintage Levi's straight leg denim",
            "Levi's made in USA jeans"
        ],
        conditionChecklist: [
            "Check back pocket stitching",
            "Inspect zipper and button function",
            "Look for fading on thighs",
            "Check inseam for wear",
            "Verify waist and inseam measurements"
        ],
        estimatedResaleLow: 35.0,
        estimatedResaleHigh: 75.0,
        suggestedListPrice: 58.0,
        expectedSalePrice: 48.0,
        estimatedNetProfit: 34.5,
        recommendation: .buy,
        reasoning: "Levi's denim consistently performs well on resale platforms. Vintage made-in-USA pairs command a premium. At a $13.50 thrift price, there is strong upside with low risk. Straight leg silhouettes are trending and appeal to a wide buyer demographic."
    )
}
