import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

enum StudioTheme {
    // Brand accents: vibrant violet & electric blue
    static let purple = Color(hex: 0x7C3AED)
    static let violet = Color(hex: 0xA855F7)
    static let blue = Color(hex: 0x3B82F6)
    static let electricBlue = Color(hex: 0x2563EB)
    static let cyan = Color(hex: 0x38BDF8)

    static let accentGradient = LinearGradient(
        colors: [purple, blue],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let heroGradient = LinearGradient(
        colors: [Color(hex: 0x9333EA), Color(hex: 0x4F46E5), Color(hex: 0x2563EB)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardCornerRadius: CGFloat = 22
    static let smallCornerRadius: CGFloat = 14
    static let horizontalPadding: CGFloat = 16

    /// Adaptive background: pure deep black in dark mode, clean soft gray in light mode.
    static func screenBackground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color.black : Color(hex: 0xF4F5F8)
    }

    static func cardSurface(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color(hex: 0x111118) : Color.white
    }

    static func subtleBorder(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color.white.opacity(0.09) : Color.black.opacity(0.06)
    }

    static func secondaryText(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color.white.opacity(0.68) : Color.black.opacity(0.60)
    }
}

struct StudioBackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            StudioTheme.screenBackground(for: colorScheme)

            if colorScheme == .dark {
                RadialGradient(
                    colors: [StudioTheme.purple.opacity(0.26), .clear],
                    center: .topLeading,
                    startRadius: 20,
                    endRadius: 340
                )
                RadialGradient(
                    colors: [StudioTheme.blue.opacity(0.20), .clear],
                    center: .topTrailing,
                    startRadius: 20,
                    endRadius: 360
                )
                RadialGradient(
                    colors: [StudioTheme.violet.opacity(0.10), .clear],
                    center: .bottom,
                    startRadius: 40,
                    endRadius: 380
                )
            } else {
                RadialGradient(
                    colors: [StudioTheme.purple.opacity(0.10), .clear],
                    center: .topLeading,
                    startRadius: 20,
                    endRadius: 360
                )
                RadialGradient(
                    colors: [StudioTheme.blue.opacity(0.10), .clear],
                    center: .topTrailing,
                    startRadius: 20,
                    endRadius: 360
                )
            }
        }
        .ignoresSafeArea()
    }
}
