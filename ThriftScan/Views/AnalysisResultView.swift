import SwiftUI
import SwiftData

struct AnalysisResultView: View {
    let result: AnalysisResult
    let thriftPrice: Double
    let thumbnail: UIImage?
    @ObservedObject var viewModel: ScanViewModel

    @Environment(\.modelContext) private var modelContext
    @State private var saved = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                recommendationBanner
                financialSummary
                itemDetails
                searchQueriesSection
                conditionChecklistSection
                reasoningSection
            }
            .padding(.bottom, 32)
        }
        .navigationTitle("Analysis")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(saved ? "Saved ✓" : "Save") {
                    saveRecord()
                }
                .disabled(saved)
            }
        }
        .onAppear { saveRecord() }
    }

    // MARK: - Recommendation Banner

    private var recommendationBanner: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                if let thumb = thumbnail {
                    Image(uiImage: thumb)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 72, height: 72)
                        .clipped()
                        .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(result.brand)
                        .font(.title3)
                        .fontWeight(.bold)
                    Text("\(result.gender) \(result.itemType)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(result.color)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                recommendationBadge
            }
        }
        .padding()
        .background(bannerBackground)
        .cornerRadius(16)
        .padding(.horizontal)
        .padding(.top)
    }

    private var recommendationBadge: some View {
        VStack(spacing: 4) {
            Image(systemName: result.recommendation.systemImage)
                .font(.system(size: 36))
                .foregroundStyle(recommendationColor)
            Text(result.recommendation.displayTitle)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(recommendationColor)
        }
    }

    private var bannerBackground: Color {
        switch result.recommendation {
        case .buy: return Color.green.opacity(0.1)
        case .maybe: return Color.yellow.opacity(0.1)
        case .pass: return Color.red.opacity(0.1)
        }
    }

    private var recommendationColor: Color {
        switch result.recommendation {
        case .buy: return .green
        case .maybe: return .orange
        case .pass: return .red
        }
    }

    // MARK: - Financial Summary

    private var financialSummary: some View {
        VStack(spacing: 0) {
            Text("Financial Summary")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding([.horizontal, .top])

            Divider().padding(.horizontal)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 1) {
                financialCell(label: "Thrift Price", value: thriftPrice, color: .primary)
                financialCell(label: "List At", value: result.suggestedListPrice, color: .blue)
                financialCell(label: "Expected Sale", value: result.expectedSalePrice, color: .primary)
                financialCell(label: "Net Profit", value: result.estimatedNetProfit, color: result.estimatedNetProfit > 0 ? .green : .red, bold: true)
            }
            .padding([.horizontal, .bottom])

            Divider().padding(.horizontal)

            HStack {
                Text("Resale Range")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(currencyString(result.estimatedResaleLow)) – \(currencyString(result.estimatedResaleHigh))")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .padding()
        }
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    private func financialCell(label: String, value: Double, color: Color, bold: Bool = false) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(currencyString(value))
                .font(.title3)
                .fontWeight(bold ? .bold : .semibold)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - Item Details

    private var itemDetails: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Item Details")
                .font(.headline)

            detailRow("Category", result.category)
            detailRow("Material", result.material)
            detailRow("Pattern", result.pattern)

            if !result.styleKeywords.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Style")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(result.styleKeywords, id: \.self) { keyword in
                                Text(keyword)
                                    .font(.caption)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.accentColor.opacity(0.12))
                                    .foregroundStyle(Color.accentColor)
                                    .cornerRadius(20)
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
    }

    // MARK: - Search Queries

    private var searchQueriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Search on eBay/Poshmark")
                .font(.headline)

            ForEach(result.suggestedSearchQueries, id: \.self) { query in
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    Text(query)
                        .font(.subheadline)
                    Spacer()
                    Button {
                        UIPasteboard.general.string = query
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 6)

                if query != result.suggestedSearchQueries.last {
                    Divider()
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    // MARK: - Condition Checklist

    private var conditionChecklistSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Condition Checklist")
                .font(.headline)

            ForEach(result.conditionChecklist, id: \.self) { item in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "square")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                    Text(item)
                        .font(.subheadline)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    // MARK: - Reasoning

    private var reasoningSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Analysis")
                .font(.headline)
            Text(result.reasoning)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    // MARK: - Helpers

    private func currencyString(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "$\(value)"
    }

    private func saveRecord() {
        guard !saved else { return }
        let thumbnailData = thumbnail?.jpegData(compressionQuality: 0.5)
        let record = ScanRecord(thriftPrice: thriftPrice, result: result, thumbnailData: thumbnailData)
        modelContext.insert(record)
        try? modelContext.save()
        saved = true
    }
}
