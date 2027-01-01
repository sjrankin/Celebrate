#if os(iOS)
import Photos

extension URL {
    /// Adds the movie at this address to the photo library, moving the file there. Asks
    /// only for leave to add; the app never sees what is already in the library.
    func saveToPhotoLibrary() async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw VideoError.photosNotAllowed
        }
        try await PHPhotoLibrary.shared().performChanges {
            let options = PHAssetResourceCreationOptions()
            options.shouldMoveFile = true
            PHAssetCreationRequest.forAsset()
                .addResource(with: .video, fileURL: self, options: options)
        }
    }
}
#endif
