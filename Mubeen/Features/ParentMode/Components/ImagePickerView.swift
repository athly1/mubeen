import PhotosUI
import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct ImagePickerView: View {
    @Binding var imageData: Data?
    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            Group {
#if canImport(UIKit)
                if let imageData, let image = UIImage(data: imageData) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    placeholder
                }
#elseif canImport(AppKit)
                if let imageData, let image = NSImage(data: imageData) {
                    Image(nsImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    placeholder
                }
#endif
            }
            .frame(width: 112, height: 112)
            .background(AppColors.mist)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
            .overlay {
                RoundedRectangle(cornerRadius: AppRadius.medium)
                    .stroke(AppColors.line, lineWidth: 1)
            }

            PhotosPicker(selection: $selectedItem, matching: .images) {
                Label(imageData == nil ? String(localized: "Choose image") : String(localized: "Change image"), systemImage: "photo.badge.plus")
                    .font(AppTypography.callout)
                    .foregroundStyle(AppColors.blueText)
            }
            .onChange(of: selectedItem) {
                Task {
                    imageData = try? await selectedItem?.loadTransferable(type: Data.self)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.sm)
        .background(AppColors.white)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.large))
    }

    private var placeholder: some View {
        Image(systemName: "photo")
            .font(.system(size: 36))
            .foregroundStyle(AppColors.secondaryText)
    }
}
