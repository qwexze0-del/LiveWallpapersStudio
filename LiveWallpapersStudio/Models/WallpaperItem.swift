import Foundation
import SwiftData
import SwiftUI

@Model
final class WallpaperItem {
    @Attribute(.unique) var id: UUID
    var title: String
    var details: String
    var categoryRaw: String
    var mediaTypeRaw: String
    var isFavorite: Bool
    var isBuiltIn: Bool
    var createdAt: Date
    var updatedAt: Date
    var durationSeconds: Double
    var width: Int
    var height: Int
    var fileSizeBytes: Int64

    /// Main media filename inside Documents/Wallpapers (photo or video).
    var fileName: String?
    /// Paired video filename for imported Live Photos.
    var pairedVideoFileName: String?
    /// Downsampled cached thumbnail filename inside Caches/Thumbnails.
    var thumbnailFileName: String?

    /// Visual configuration for built-in animated wallpapers.
    var artworkSeed: Int
    var primaryHex: UInt32
    var secondaryHex: UInt32
    var accentHex: UInt32

    init(
        id: UUID = UUID(),
        title: String,
        details: String = "",
        category: WallpaperCategory,
        mediaType: WallpaperMediaType,
        isFavorite: Bool = false,
        isBuiltIn: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        durationSeconds: Double = 0,
        width: Int = 828,
        height: Int = 1792,
        fileSizeBytes: Int64 = 0,
        fileName: String? = nil,
        pairedVideoFileName: String? = nil,
        thumbnailFileName: String? = nil,
        artworkSeed: Int = 1,
        primaryHex: UInt32 = 0x7C3AED,
        secondaryHex: UInt32 = 0x1D4ED8,
        accentHex: UInt32 = 0x38BDF8
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.categoryRaw = category.rawValue
        self.mediaTypeRaw = mediaType.rawValue
        self.isFavorite = isFavorite
        self.isBuiltIn = isBuiltIn
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.durationSeconds = durationSeconds
        self.width = width
        self.height = height
        self.fileSizeBytes = fileSizeBytes
        self.fileName = fileName
        self.pairedVideoFileName = pairedVideoFileName
        self.thumbnailFileName = thumbnailFileName
        self.artworkSeed = artworkSeed
        self.primaryHex = primaryHex
        self.secondaryHex = secondaryHex
        self.accentHex = accentHex
    }

    var category: WallpaperCategory {
        get { WallpaperCategory(rawValue: categoryRaw) ?? .myWallpapers }
        set { categoryRaw = newValue.rawValue }
    }

    var mediaType: WallpaperMediaType {
        get { WallpaperMediaType(rawValue: mediaTypeRaw) ?? .photo }
        set { mediaTypeRaw = newValue.rawValue }
    }

    var primaryColor: Color { Color(hex: primaryHex) }
    var secondaryColor: Color { Color(hex: secondaryHex) }
    var accentColor: Color { Color(hex: accentHex) }

    var resolutionLabel: String {
        guard width > 0 && height > 0 else { return "828 × 1792" }
        return "\(width) × \(height)"
    }

    var formattedDuration: String? {
        guard durationSeconds > 0 else { return nil }
        let total = Int(durationSeconds.rounded())
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedFileSize: String {
        if fileSizeBytes <= 0 {
            return isBuiltIn ? "Встроенные" : "—"
        }
        return ByteCountFormatter.string(fromByteCount: fileSizeBytes, countStyle: .file)
    }
}
