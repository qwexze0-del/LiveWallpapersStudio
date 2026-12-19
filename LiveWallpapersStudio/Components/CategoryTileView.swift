import SwiftUI

struct CategoryTileView: View {
    let category: WallpaperCategory
    let count: Int
    var onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                StaticWallpaperArtworkView(
                    seed: category.previewSeed,
                    primaryColor: category.primaryColor,
                    secondaryColor: category.secondaryColor,
                    accentColor: category.accentColor,
                    category: category
                )
                .frame(maxWidth: .infinity)
                .frame(height: 152)
                .clipped()

                LinearGradient(
                    colors: [.clear, .black.opacity(0.25), .black.opacity(0.80)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: category.systemImage)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        Spacer()
                        Text("\(count)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(.black.opacity(0.42), in: Capsule())
                    }

                    Spacer()

                    VStack(alignment: .leading, spacing: 2) {
                        Text(category.title)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(pluralizedWallpaperCount(count))
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.76))
                    }
                }
                .padding(12)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 152)
            .clipShape(RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous)
                    .strokeBorder(StudioTheme.subtleBorder(for: colorScheme), lineWidth: 1)
            )
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.30 : 0.10), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func pluralizedWallpaperCount(_ value: Int) -> String {
        let mod10 = value % 10
        let mod100 = value % 100
        if mod10 == 1 && mod100 != 11 {
            return "\(value) обои"
        } else if (2...4).contains(mod10) && !(12...14).contains(mod100) {
            return "\(value) обоев"
        } else {
            return "\(value) обоев"
        }
    }
}
