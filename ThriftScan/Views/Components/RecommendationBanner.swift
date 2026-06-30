import SwiftUI

struct RecommendationBanner: View {
    let tier: Recommendation

    private var title: String {
        switch tier {
        case .buy: "Buy"
        case .maybe: "Maybe"
        case .pass: "Pass"
        }
    }

    private var subtitle: String {
        switch tier {
        case .buy: "Strong resale outlook vs. thrift price"
        case .maybe: "Proceed with caution — verify comps"
        case .pass: "Thin or negative margin expected"
        }
    }

    private var colors: (background: Color, foreground: Color) {
        switch tier {
        case .buy:
            (Color.green.opacity(0.18), Color.green)
        case .maybe:
            (Color.orange.opacity(0.2), Color.orange)
        case .pass:
            (Color.red.opacity(0.15), Color.red)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.largeTitle.bold())
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(colors.background)
        .foregroundStyle(colors.foreground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(subtitle)")
    }
}
