import PhotosUI
import SwiftUI
import UIKit

struct PhotoPickerScreen: View {
    @Bindable var viewModel: ScanFlowViewModel
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var showCamera = false

    private var cameraAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Add \(ScanFlowViewModel.minPhotos)–\(ScanFlowViewModel.maxPhotos) photos of the item (labels, branding, flaws).")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                photoGrid

                PhotosPicker(
                    selection: $selectedItems,
                    maxSelectionCount: ScanFlowViewModel.maxPhotos,
                    matching: .images,
                    photoLibrary: .shared()
                ) {
                    Label("Choose from Library", systemImage: "photo.on.rectangle.angled")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityHint("Replaces photos currently loaded from the library, up to four images.")

                if cameraAvailable {
                    Button {
                        showCamera = true
                    } label: {
                        Label("Take Photo", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityHint("Adds one photo from the camera if fewer than four are selected.")
                }

                if !viewModel.canProceedFromPhotos {
                    Text("Select between \(ScanFlowViewModel.minPhotos) and \(ScanFlowViewModel.maxPhotos) photos to continue.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                NavigationLink(value: ScanRoute.price) {
                    Text("Next: Enter Price")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canProceedFromPhotos)
            }
            .padding()
        }
        .navigationTitle("Photos")
        .onChange(of: selectedItems) { _, items in
            guard !items.isEmpty else { return }
            Task { await replaceLibraryImages(from: items) }
        }
        .sheet(isPresented: $showCamera) {
            CameraImagePicker(isPresented: $showCamera) { image in
                viewModel.addImage(image)
            }
        }
    }

    @MainActor private var photoGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
            ForEach(Array(viewModel.images.enumerated()), id: \.offset) { index, image in
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 110, height: 110)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Button {
                        viewModel.removeImage(at: index)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, .black.opacity(0.55))
                            .padding(6)
                    }
                    .accessibilityLabel("Remove photo \(index + 1)")
                }
            }
        }
    }

    @MainActor
    private func replaceLibraryImages(from items: [PhotosPickerItem]) async {
        var loaded: [UIImage] = []
        for item in items.prefix(ScanFlowViewModel.maxPhotos) {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data)
            {
                loaded.append(image)
            }
        }
        viewModel.images = loaded
    }
}
