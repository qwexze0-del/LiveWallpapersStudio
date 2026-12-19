import AVFoundation
import Foundation
import ImageIO
import UIKit

enum MediaStorageError: LocalizedError {
    case invalidImageData
    case saveFailed(String)
    case missingFile

    var errorDescription: String? {
        switch self {
        case .invalidImageData:
            "Не удалось прочитать изображение."
        case .saveFailed(let reason):
            "Ошибка сохранения файла: \(reason)"
        case .missingFile:
            "Файл обоев не найден в локальном хранилище."
        }
    }
}

struct SavedMediaMetadata: Sendable {
    let fileName: String
    let thumbnailFileName: String?
    let width: Int
    let height: Int
    let durationSeconds: Double
    let fileSizeBytes: Int64
}

actor MediaStorageService {
    static let shared = MediaStorageService()

    private let fileManager = FileManager.default
    private let maxThumbnailPixelSize: CGFloat = 540

    private var wallpapersDirectory: URL {
        let base = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("Wallpapers", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private var thumbnailsDirectory: URL {
        let base = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("Thumbnails", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    nonisolated func mediaURL(for fileName: String?) -> URL? {
        guard let fileName, !fileName.isEmpty else { return nil }
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Wallpapers", isDirectory: true)
            .appendingPathComponent(fileName)
    }

    nonisolated func thumbnailURL(for fileName: String?) -> URL? {
        guard let fileName, !fileName.isEmpty else { return nil }
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Thumbnails", isDirectory: true)
            .appendingPathComponent(fileName)
    }

    func saveImageData(_ data: Data, preferredExtension: String = "jpg") throws -> SavedMediaMetadata {
        let id = UUID().uuidString
        let fileName = "\(id).\(preferredExtension)"
        let destination = wallpapersDirectory.appendingPathComponent(fileName)

        do {
            try data.write(to: destination, options: .atomic)
        } catch {
            throw MediaStorageError.saveFailed(error.localizedDescription)
        }

        let dimensions = imagePixelSize(from: data)
        let thumbName = generateImageThumbnail(from: destination, id: id)
        let sizeBytes = fileSize(at: destination)

        return SavedMediaMetadata(
            fileName: fileName,
            thumbnailFileName: thumbName,
            width: dimensions.width,
            height: dimensions.height,
            durationSeconds: 0,
            fileSizeBytes: sizeBytes
        )
    }

    func saveVideoFile(from sourceURL: URL, preferredExtension: String? = nil) async throws -> SavedMediaMetadata {
        let id = UUID().uuidString
        let ext = preferredExtension ?? (sourceURL.pathExtension.isEmpty ? "mov" : sourceURL.pathExtension.lowercased())
        let fileName = "\(id).\(ext)"
        let destination = wallpapersDirectory.appendingPathComponent(fileName)

        do {
            if fileManager.fileExists(atPath: destination.path) {
                try fileManager.removeItem(at: destination)
            }
            try fileManager.copyItem(at: sourceURL, to: destination)
        } catch {
            throw MediaStorageError.saveFailed(error.localizedDescription)
        }

        let metadata = await extractVideoMetadata(from: destination)
        let thumbName = await generateVideoThumbnail(from: destination, id: id)
        let sizeBytes = fileSize(at: destination)

        return SavedMediaMetadata(
            fileName: fileName,
            thumbnailFileName: thumbName,
            width: metadata.width,
            height: metadata.height,
            durationSeconds: metadata.duration,
            fileSizeBytes: sizeBytes
        )
    }

    func saveLivePhotoPairedVideo(from sourceURL: URL) throws -> String {
        let id = UUID().uuidString
        let ext = sourceURL.pathExtension.isEmpty ? "mov" : sourceURL.pathExtension.lowercased()
        let fileName = "\(id)_paired.\(ext)"
        let destination = wallpapersDirectory.appendingPathComponent(fileName)
        do {
            try fileManager.copyItem(at: sourceURL, to: destination)
            return fileName
        } catch {
            throw MediaStorageError.saveFailed(error.localizedDescription)
        }
    }

    func deleteFiles(fileName: String?, pairedVideoFileName: String?, thumbnailFileName: String?) {
        if let fileName {
            try? fileManager.removeItem(at: wallpapersDirectory.appendingPathComponent(fileName))
        }
        if let pairedVideoFileName {
            try? fileManager.removeItem(at: wallpapersDirectory.appendingPathComponent(pairedVideoFileName))
        }
        if let thumbnailFileName {
            try? fileManager.removeItem(at: thumbnailsDirectory.appendingPathComponent(thumbnailFileName))
        }
    }

    func clearThumbnailCache() -> Int64 {
        let bytes = directorySize(thumbnailsDirectory)
        try? fileManager.removeItem(at: thumbnailsDirectory)
        try? fileManager.createDirectory(at: thumbnailsDirectory, withIntermediateDirectories: true)
        return bytes
    }

    func totalStorageBytes() -> Int64 {
        directorySize(wallpapersDirectory) + directorySize(thumbnailsDirectory)
    }

    func cacheStorageBytes() -> Int64 {
        directorySize(thumbnailsDirectory)
    }

    func loadThumbnailImage(fileName: String?) -> UIImage? {
        guard let url = Self.thumbnailURL(for: fileName),
              fileManager.fileExists(atPath: url.path) else {
            return nil
        }
        return UIImage(contentsOfFile: url.path)
    }

    // MARK: - Helpers

    private func fileSize(at url: URL) -> Int64 {
        (try? fileManager.attributesOfItem(atPath: url.path)[.size] as? Int64) ?? 0
    }

    private func directorySize(_ url: URL) -> Int64 {
        guard let enumerator = fileManager.enumerator(
            at: url,
            includingPropertiesForKeys: [.fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else { return 0 }

        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            if let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey]),
               let size = values.fileSize {
                total += Int64(size)
            }
        }
        return total
    }

    private func imagePixelSize(from data: Data) -> (width: Int, height: Int) {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else {
            return (0, 0)
        }
        let width = props[kCGImagePropertyPixelWidth] as? Int ?? 0
        let height = props[kCGImagePropertyPixelHeight] as? Int ?? 0
        return (width, height)
    }

    private func generateImageThumbnail(from url: URL, id: String) -> String? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxThumbnailPixelSize
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        let uiImage = UIImage(cgImage: cgImage)
        guard let jpeg = uiImage.jpegData(compressionQuality: 0.78) else { return nil }
        let thumbName = "\(id)_thumb.jpg"
        let dest = thumbnailsDirectory.appendingPathComponent(thumbName)
        do {
            try jpeg.write(to: dest, options: .atomic)
            return thumbName
        } catch {
            return nil
        }
    }

    private func extractVideoMetadata(from url: URL) async -> (width: Int, height: Int, duration: Double) {
        let asset = AVURLAsset(url: url)
        let duration = (try? await asset.load(.duration))?.seconds ?? 0
        guard let track = try? await asset.loadTracks(withMediaType: .video).first else {
            return (0, 0, duration.isFinite ? duration : 0)
        }
        let naturalSize = (try? await track.load(.naturalSize)) ?? .zero
        let transform = (try? await track.load(.preferredTransform)) ?? .identity
        let transformed = naturalSize.applying(transform)
        return (
            width: Int(abs(transformed.width).rounded()),
            height: Int(abs(transformed.height).rounded()),
            duration: duration.isFinite ? duration : 0
        )
    }

    private func generateVideoThumbnail(from url: URL, id: String) async -> String? {
        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: maxThumbnailPixelSize, height: maxThumbnailPixelSize * 2)

        let time = CMTime(seconds: 0.1, preferredTimescale: 600)
        guard let cgImage = try? await generator.image(at: time).image else {
            return nil
        }
        let uiImage = UIImage(cgImage: cgImage)
        guard let jpeg = uiImage.jpegData(compressionQuality: 0.78) else { return nil }
        let thumbName = "\(id)_thumb.jpg"
        let dest = thumbnailsDirectory.appendingPathComponent(thumbName)
        do {
            try jpeg.write(to: dest, options: .atomic)
            return thumbName
        } catch {
            return nil
        }
    }
}
