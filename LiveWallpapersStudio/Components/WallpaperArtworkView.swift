import SwiftUI

struct AnimatedWallpaperArtworkView: View {
    let seed: Int
    let primaryColor: Color
    let secondaryColor: Color
    let accentColor: Color
    let category: WallpaperCategory
    var isAnimating: Bool = true

    var body: some View {
        if isAnimating {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: false)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                ArtworkCanvasView(
                    seed: seed,
                    phase: time,
                    primaryColor: primaryColor,
                    secondaryColor: secondaryColor,
                    accentColor: accentColor,
                    category: category
                )
            }
        } else {
            StaticWallpaperArtworkView(
                seed: seed,
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
                accentColor: accentColor,
                category: category
            )
        }
    }
}

struct StaticWallpaperArtworkView: View {
    let seed: Int
    let primaryColor: Color
    let secondaryColor: Color
    let accentColor: Color
    let category: WallpaperCategory

    var body: some View {
        ArtworkCanvasView(
            seed: seed,
            phase: Double(seed) * 0.7,
            primaryColor: primaryColor,
            secondaryColor: secondaryColor,
            accentColor: accentColor,
            category: category
        )
    }
}

private struct ArtworkCanvasView: View {
    let seed: Int
    let phase: Double
    let primaryColor: Color
    let secondaryColor: Color
    let accentColor: Color
    let category: WallpaperCategory

    var body: some View {
        Canvas(opaque: true, colorMode: .linear, rendersAsynchronously: true) { context, size in
            let w = size.width
            let h = size.height
            let rect = CGRect(origin: .zero, size: size)

            // Base deep gradient
            let baseGradient = Gradient(colors: [
                secondaryColor,
                Color.black.opacity(0.92),
                primaryColor.opacity(0.45)
            ])
            context.fill(
                Path(rect),
                with: .linearGradient(
                    baseGradient,
                    startPoint: CGPoint(x: 0, y: 0),
                    endPoint: CGPoint(x: w, y: h)
                )
            )

            // Smooth animated orbs
            let speed = 0.55
            for i in 0..<4 {
                let id = Double(seed * 13 + i * 29)
                let cx = w * (0.25 + 0.5 * (0.5 + 0.45 * sin(phase * speed + id)))
                let cy = h * (0.18 + 0.64 * (0.5 + 0.45 * cos(phase * (speed * 0.85) + id * 1.17)))
                let radius = max(w, h) * (0.28 + 0.14 * Double((i + seed) % 3) * 0.5)

                let color: Color = switch i % 3 {
                case 0: primaryColor
                case 1: accentColor
                default: secondaryColor
                }

                let orbGradient = Gradient(colors: [
                    color.opacity(i == 1 ? 0.58 : 0.45),
                    color.opacity(0.12),
                    .clear
                ])

                let orbRect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
                context.fill(
                    Path(ellipseIn: orbRect),
                    with: .radialGradient(
                        orbGradient,
                        center: CGPoint(x: cx, y: cy),
                        startRadius: 4,
                        endRadius: radius
                    )
                )
            }

            // Category-specific crisp artistic accents
            switch category {
            case .space, .anime:
                drawStars(context: &context, size: size, count: 28)
            case .neon, .cars:
                drawLightStreaks(context: &context, size: size)
            case .city:
                drawSkyline(context: &context, size: size)
            case .minimalism:
                drawMinimalRing(context: &context, size: size)
            case .nature:
                drawAuroraRibbons(context: &context, size: size)
            case .abstract, .myWallpapers:
                drawSoftWaves(context: &context, size: size)
            }
        }
    }

    private func drawStars(context: inout GraphicsContext, size: CGSize, count: Int) {
        for i in 0..<count {
            let hash = sin(Double(seed * 97 + i * 31)) * 43758.5453
            let fx = hash - floor(hash)
            let hash2 = sin(Double(seed * 53 + i * 71)) * 12345.6789
            let fy = hash2 - floor(hash2)
            let twinkle = 0.35 + 0.65 * (0.5 + 0.5 * sin(phase * 1.8 + Double(i)))
            let r = 0.9 + CGFloat(i % 3) * 0.7
            let p = CGRect(x: size.width * fx, y: size.height * fy * 0.78, width: r * 2, height: r * 2)
            context.fill(Path(ellipseIn: p), with: .color(.white.opacity(twinkle * 0.85)))
        }
    }

    private func drawLightStreaks(context: inout GraphicsContext, size: CGSize) {
        for i in 0..<4 {
            let offset = (phase * 0.25 + Double(i) * 0.28).truncatingRemainder(dividingBy: 1.0)
            let y = size.height * (0.18 + CGFloat(i) * 0.19)
            var path = Path()
            path.move(to: CGPoint(x: -size.width * 0.2 + size.width * 1.4 * offset, y: y))
            path.addLine(to: CGPoint(x: size.width * 0.15 + size.width * 1.4 * offset, y: y - size.height * 0.08))
            context.stroke(
                path,
                with: .linearGradient(
                    Gradient(colors: [.clear, accentColor.opacity(0.65), .clear]),
                    startPoint: CGPoint(x: 0, y: y),
                    endPoint: CGPoint(x: size.width, y: y)
                ),
                style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
            )
        }
    }

    private func drawSkyline(context: inout GraphicsContext, size: CGSize) {
        let count = 9
        let barW = size.width / CGFloat(count)
        for i in 0..<count {
            let norm = 0.14 + 0.22 * abs(sin(Double(seed + i * 7)))
            let bh = size.height * norm
            let bx = CGFloat(i) * barW + 2
            let rect = CGRect(x: bx, y: size.height - bh, width: barW - 4, height: bh)
            context.fill(Path(roundedRect: rect, cornerRadius: 3), with: .color(.black.opacity(0.55)))
            let glow = CGRect(x: bx + 2, y: size.height - bh + 6, width: barW - 8, height: 2)
            context.fill(Path(glow), with: .color(accentColor.opacity(0.45)))
        }
    }

    private func drawMinimalRing(context: inout GraphicsContext, size: CGSize) {
        let dim = min(size.width, size.height) * 0.56
        let dy = sin(phase * 0.6) * 6
        let rect = CGRect(
            x: (size.width - dim) / 2,
            y: (size.height - dim) / 2 + dy,
            width: dim,
            height: dim
        )
        context.stroke(
            Path(ellipseIn: rect),
            with: .linearGradient(
                Gradient(colors: [accentColor.opacity(0.7), primaryColor.opacity(0.15)]),
                startPoint: CGPoint(x: rect.minX, y: rect.minY),
                endPoint: CGPoint(x: rect.maxX, y: rect.maxY)
            ),
            lineWidth: 2.0
        )
    }

    private func drawAuroraRibbons(context: inout GraphicsContext, size: CGSize) {
        for i in 0..<2 {
            var path = Path()
            let baseY = size.height * (0.30 + CGFloat(i) * 0.16)
            path.move(to: CGPoint(x: 0, y: baseY))
            let steps = 16
            for s in 0...steps {
                let t = Double(s) / Double(steps)
                let x = size.width * t
                let y = baseY + sin(t * .pi * 2 + phase * 0.7 + Double(i)) * size.height * 0.08
                path.addLine(to: CGPoint(x: x, y: y))
            }
            context.stroke(
                path,
                with: .linearGradient(
                    Gradient(colors: [.clear, accentColor.opacity(0.48), primaryColor.opacity(0.45), .clear]),
                    startPoint: CGPoint(x: 0, y: baseY),
                    endPoint: CGPoint(x: size.width, y: baseY)
                ),
                style: StrokeStyle(lineWidth: 18, lineCap: .round)
            )
        }
    }

    private func drawSoftWaves(context: inout GraphicsContext, size: CGSize) {
        for i in 0..<3 {
            var path = Path()
            let baseY = size.height * (0.48 + CGFloat(i) * 0.13)
            path.move(to: CGPoint(x: 0, y: baseY))
            let steps = 14
            for s in 0...steps {
                let t = Double(s) / Double(steps)
                let x = size.width * t
                let y = baseY + cos(t * .pi * 2 + phase * 0.55 + Double(i) * 1.4) * size.height * 0.06
                path.addLine(to: CGPoint(x: x, y: y))
            }
            context.stroke(
                path,
                with: .color(accentColor.opacity(0.22 + Double(i) * 0.06)),
                style: StrokeStyle(lineWidth: 1.8, lineCap: .round)
            )
        }
    }
}

/// Renders either the user's cached local thumbnail/image or the built-in procedural artwork.
struct WallpaperMediaPreviewView: View {
    let item: WallpaperItem
    var animateBuiltIn: Bool = false

    @State private var loadedImage: UIImage?

    var body: some View {
        Group {
            if item.isBuiltIn {
                AnimatedWallpaperArtworkView(
                    seed: item.artworkSeed,
                    primaryColor: item.primaryColor,
                    secondaryColor: item.secondaryColor,
                    accentColor: item.accentColor,
                    category: item.category,
                    isAnimating: animateBuiltIn
                )
            } else if let loadedImage {
                Image(uiImage: loadedImage)
                    .resizable()
                    .scaledToFill()
            } else {
                StaticWallpaperArtworkView(
                    seed: item.artworkSeed,
                    primaryColor: item.primaryColor,
                    secondaryColor: item.secondaryColor,
                    accentColor: item.accentColor,
                    category: item.category
                )
            }
        }
        .task(id: item.thumbnailFileName ?? item.fileName) {
            guard !item.isBuiltIn else { return }
            let thumb = item.thumbnailFileName
            let main = item.fileName
            let isImageMain = item.mediaType == .photo || item.mediaType == .livePhoto
            let image = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                if let thumbURL = MediaStorageService.shared.thumbnailURL(for: thumb),
                   let img = UIImage(contentsOfFile: thumbURL.path) {
                    return img
                }
                if isImageMain,
                   let mainURL = MediaStorageService.shared.mediaURL(for: main),
                   let img = UIImage(contentsOfFile: mainURL.path) {
                    return img
                }
                return nil
            }.value
            if !Task.isCancelled {
                loadedImage = image
            }
        }
    }
}
