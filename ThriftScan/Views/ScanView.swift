import SwiftUI
import PhotosUI

struct ScanView: View {
    @EnvironmentObject private var settings: AppSettings
    @StateObject private var viewModel = ScanViewModel()
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var photosPickerItems: [PhotosPickerItem] = []
    @State private var navigateToPriceInput = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    photoGridSection
                    photoActionsSection

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundStyle(.red)
                            .font(.footnote)
                            .padding(.horizontal)
                    }

                    continueButton
                }
                .padding(.vertical)
            }
            .navigationTitle("New Scan")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(isPresented: $navigateToPriceInput) {
                PriceInputView(viewModel: viewModel)
            }
            .photosPicker(
                isPresented: $showingImagePicker,
                selection: $photosPickerItems,
                maxSelectionCount: 4 - viewModel.selectedImages.count,
                matching: .images
            )
            .onChange(of: photosPickerItems) { _, newItems in
                Task { await loadPhotos(from: newItems) }
            }
            .fullScreenCover(isPresented: $showingCamera) {
                CameraView { image in
                    viewModel.addImage(image)
                    showingCamera = false
                }
            }
            .onAppear { viewModel.reset() }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "tshirt.fill")
                .font(.system(size: 44))
                .foregroundStyle(.accent)
            Text("Add 2–4 photos of the item")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private var photoGridSection: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(Array(viewModel.selectedImages.enumerated()), id: \.offset) { index, image in
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 160)
                        .clipped()
                        .cornerRadius(12)

                    Button {
                        viewModel.removeImage(at: index)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.white, .black.opacity(0.6))
                            .padding(6)
                    }
                }
            }

            if viewModel.selectedImages.count < 4 {
                Button {
                    showingImagePicker = true
                } label: {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.secondarySystemBackground))
                        .frame(height: 160)
                        .overlay {
                            VStack(spacing: 8) {
                                Image(systemName: "plus.circle")
                                    .font(.title)
                                Text("Add Photo")
                                    .font(.caption)
                            }
                            .foregroundStyle(.secondary)
                        }
                }
            }
        }
        .padding(.horizontal)
    }

    private var photoActionsSection: some View {
        HStack(spacing: 12) {
            Button {
                showingCamera = true
            } label: {
                Label("Camera", systemImage: "camera")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(10)
            }

            Button {
                showingImagePicker = true
            } label: {
                Label("Library", systemImage: "photo.on.rectangle")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(10)
            }
        }
        .padding(.horizontal)
    }

    private var continueButton: some View {
        Button {
            if viewModel.selectedImages.isEmpty {
                viewModel.errorMessage = "Please add at least one photo."
            } else {
                viewModel.errorMessage = nil
                navigateToPriceInput = true
            }
        } label: {
            Text("Continue")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.selectedImages.isEmpty ? Color.gray : Color.accentColor)
                .foregroundStyle(.white)
                .cornerRadius(14)
                .padding(.horizontal)
        }
    }

    private func loadPhotos(from items: [PhotosPickerItem]) async {
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                viewModel.addImage(image)
            }
        }
        photosPickerItems = []
    }
}

#Preview {
    ScanView()
        .environmentObject(AppSettings.shared)
}
