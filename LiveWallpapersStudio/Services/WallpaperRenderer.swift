import SwiftUI
import UIKit

@MainActor
enum WallpaperRenderer {
    /// Native iPhone 11 portrait resolution (828 × 1792 px at @2x = 414 × 896 pt).
    static let iPhone11PointSize = CGSize(width: 414, height: 896)

    static func renderImage(for item: WallpaperItem) -> UIImage? {
        let view = StaticWallpaperArtworkView(
            seed: item.artworkSeed,
            primaryColor: item.primaryColor,
            secondaryColor: item.secondaryColor,
            accentColor: item.accentColor,
            category: item.category
        )
        .frame(width: iPhone11PointSize.width, height: iPhone11PointSize.height)

        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0 // Produces exact 828 × 1792 pixels for iPhone 11
        return renderer.uiImage
    }

    static func writeTemporaryPNG(for item: WallpaperItem) -> URL? {
        guard let image = renderImage(for: item),
              let data = image.pngData() else {
            return nil
        }
        let safeName = item.title
            .replacingOccurrences(of: " ", with: "_")
            .filter { $0.isLetter || $0.isNumber || $0 == "_" }
        let fileName = safeName.isEmpty ? "wallpaper_\(item.id.uuidString.prefix(8))" : safeName
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(fileName).png")
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
