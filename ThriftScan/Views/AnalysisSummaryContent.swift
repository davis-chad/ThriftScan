import SwiftUI

/// Shared read-only presentation for an `AnalysisResponse` (new scan result + history detail).
struct AnalysisSummaryContent: View {
    let analysis: AnalysisResponse
    var thriftPrice: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            RecommendationBanner(tier: analysis.recommendationValue)

            if let thriftPrice {
                LabeledContent("Thrift price") {
                    Text(thriftPrice, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                }
                .padding(.horizontal)
            }

            GroupBox("Item signals") {
                Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                    gridRow("Brand", analysis.brand)
                    gridRow("Category", analysis.category)
                    gridRow("Type", analysis.itemType)
                    gridRow("Gender", analysis.gender)
                    gridRow("Color", analysis.color)
                    gridRow("Material", analysis.material)
                    gridRow("Pattern", analysis.pattern)
                }
            }
            .padding(.horizontal)

            if !analysis.styleKeywords.isEmpty {
                GroupBox("Style keywords") {
                    Text(analysis.styleKeywords.joined(separator: " · "))
                        .font(.subheadline)
                }
                .padding(.horizontal)
            }

            if !analysis.suggestedSearchQueries.isEmpty {
                GroupBox("Suggested searches") {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(analysis.suggestedSearchQueries, id: \.self) { q in
                            Text("• \(q)")
                                .font(.subheadline)
                        }
                    }
                }
                .padding(.horizontal)
            }

            GroupBox("Pricing outlook") {
                Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                    moneyRow("Est. resale (low)", analysis.estimatedResaleLow)
                    moneyRow("Est. resale (high)", analysis.estimatedResaleHigh)
                    moneyRow("Suggested list", analysis.suggestedListPrice)
                    moneyRow("Expected sale", analysis.expectedSalePrice)
                    moneyRow("Est. net profit", analysis.estimatedNetProfit)
                }
            }
            .padding(.horizontal)

            if let reasoning = analysis.reasoning, !reasoning.isEmpty {
                GroupBox("Reasoning") {
                    Text(reasoning)
                        .font(.body)
                }
                .padding(.horizontal)
            }

            if !analysis.conditionChecklist.isEmpty {
                GroupBox("Condition checklist") {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(analysis.conditionChecklist, id: \.self) { item in
                            Label(item, systemImage: "checkmark.circle")
                                .font(.subheadline)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
    }

    private func gridRow(_ title: String, _ value: String?) -> some View {
        GridRow {
            Text(title)
                .foregroundStyle(.secondary)
            Text(value?.isEmpty == false ? value! : "—")
                .gridColumnAlignment(.trailing)
        }
    }

    private func moneyRow(_ title: String, _ value: Double?) -> some View {
        GridRow {
            Text(title).foregroundStyle(.secondary)
            if let value {
                Text(value, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                    .gridColumnAlignment(.trailing)
            } else {
                Text("—").gridColumnAlignment(.trailing)
            }
        }
    }
}
