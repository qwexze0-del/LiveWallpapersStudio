import Foundation
import Photos
import UIKit

enum PhotoLibraryError: LocalizedError {
    case permissionDenied
    case missingSourceFile
    case exportFailed(String)

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            "Нет доступа к медиатеке «Фото». Разрешите добавление фото в Настройках iPhone."
        case .missingSourceFile:
            "Исходный файл обоев не найден."
        case .exportFailed(let message):
            "Не удалось сохранить в медиатеку: \(message)"
        }
    }
}

enum PhotoLibraryService {
    static func ensureAddPermission() async -> Bool {
        let current = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        switch current {
        case .authorized, .limited:
            return true
        case .notDetermined:
            let updated = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
            return updated == .authorized || updated == .limited
        default:
            return false
        }
    }

    static func saveImage(_ image: UIImage) async throws {
        guard await ensureAddPermission() else {
            throw PhotoLibraryError.permissionDenied
        }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }
        } catch {
            throw PhotoLibraryError.exportFailed(error.localizedDescription)
        }
    }

    static func saveImageFile(at url: URL) async throws {
        guard await ensureAddPermission() else {
            throw PhotoLibraryError.permissionDenied
        }
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw PhotoLibraryError.missingSourceFile
        }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAssetFromImage(atFileURL: url)
            }
        } catch {
            throw PhotoLibraryError.exportFailed(error.localizedDescription)
        }
    }

    static func saveVideoFile(at url: URL) async throws {
        guard await ensureAddPermission() else {
            throw PhotoLibraryError.permissionDenied
        }
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw PhotoLibraryError.missingSourceFile
        }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
            }
        } catch {
            throw PhotoLibraryError.exportFailed(error.localizedDescription)
        }
    }

    static func saveLivePhoto(photoURL: URL, pairedVideoURL: URL) async throws {
        guard await ensureAddPermission() else {
            throw PhotoLibraryError.permissionDenied
        }
        guard FileManager.default.fileExists(atPath: photoURL.path),
              FileManager.default.fileExists(atPath: pairedVideoURL.path) else {
            throw PhotoLibraryError.missingSourceFile
        }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .photo, fileURL: photoURL, options: nil)
                request.addResource(with: .pairedVideo, fileURL: pairedVideoURL, options: nil)
            }
        } catch {
            throw PhotoLibraryError.exportFailed(error.localizedDescription)
        }
    }
}
