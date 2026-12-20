import Photos
import UIKit

/// 把导出的图片保存到系统相册（只申请「添加」权限）。
enum PhotoSaver {
    static func save(_ images: [UIImage], completion: @escaping (Bool) -> Void) {
        guard !images.isEmpty else {
            completion(false)
            return
        }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            PHPhotoLibrary.shared().performChanges({
                for image in images {
                    PHAssetChangeRequest.creationRequestForAsset(from: image)
                }
            }, completionHandler: { success, _ in
                DispatchQueue.main.async { completion(success) }
            })
        }
    }
}
