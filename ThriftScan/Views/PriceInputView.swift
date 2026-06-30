import SwiftUI

struct PriceInputView: View {
    @EnvironmentObject private var settings: AppSettings
    @ObservedObject var viewModel: ScanViewModel
    @FocusState private var isPriceFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                photoStrip
                priceInputSection
                analyzeButton
            }
            .padding()
        }
        .navigationTitle("Set Price")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $viewModel.navigateToResult) {
            if let result = viewModel.analysisResult {
                AnalysisResultView(
                    result: result,
                    thriftPrice: viewModel.thriftPriceValue,
                    thumbnail: viewModel.selectedImages.first,
                    viewModel: viewModel
                )
            }
        }
        .onAppear { isPriceFocused = true }
    }

    private var photoStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(viewModel.selectedImages.enumerated()), id: \.offset) { _, image in
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipped()
                        .cornerRadius(10)
                }
            }
        }
    }

    private var priceInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What did you pay?")
                .font(.title2)
                .fontWeight(.semibold)

            HStack {
                Text("$")
                    .font(.title)
                    .foregroundStyle(.secondary)

                TextField("0.00", text: $viewModel.thriftPrice)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .focused($isPriceFocused)
            }

            Text("Enter the price tag from the thrift store")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var analyzeButton: some View {
        VStack(spacing: 12) {
            if viewModel.isAnalyzing {
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.3)
                    Text("Analyzing item...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else {
                Button {
                    isPriceFocused = false
                    Task {
                        await viewModel.analyzeItem(settings: settings)
                    }
                } label: {
                    Label("Analyze Item", systemImage: "sparkles")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.canAnalyze ? Color.accentColor : Color.gray)
                        .foregroundStyle(.white)
                        .cornerRadius(14)
                }
                .disabled(!viewModel.canAnalyze)
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundStyle(.red)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
