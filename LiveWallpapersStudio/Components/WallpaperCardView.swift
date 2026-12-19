import SwiftUI

struct WallpaperCardView: View {
    let item: WallpaperItem
    var cardHeight: CGFloat = 248
    var animatePreview: Bool = false
    var onFavoriteTap: () -> Void
    var onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Card tap target (media + metadata)
            Button(action: onTap) {
                ZStack(alignment: .bottom) {
                    WallpaperMediaPreviewView(item: item, animateBuiltIn: animatePreview)
                        .frame(maxWidth: .infinity)
                        .frame(height: cardHeight)
                        .clipped()

                    LinearGradient(
                        colors: [.clear, .black.opacity(0.18), .black.opacity(0.82)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 112)

                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            HStack(spacing: 4) {
                                Image(systemName: item.mediaType.systemImage)
                                    .font(.system(size: 10, weight: .semibold))
                                Text(item.mediaType.badgeText)
                                    .font(.system(size: 10, weight: .bold))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.black.opacity(0.42), in: Capsule())

                            Spacer()
                        }
                        .padding(10)

                        Spacer()

                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)

                                HStack(spacing: 5) {
                                    Text(item.category.title)
                                        .font(.caption2)
                                        .foregroundStyle(.white.opacity(0.78))
                                    if let duration = item.formattedDuration {
                                        Text("• \(duration)")
                                            .font(.caption2)
                                            .foregroundStyle(.white.opacity(0.72))
                                    }
                                }
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .padding(.bottom, 12)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: cardHeight)
            }
            .buttonStyle(.plain)

            // Sibling favorite button (no nested Button gesture conflict)
            Button(action: onFavoriteTap) {
                Image(systemName: item.isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(item.isFavorite ? Color(hex: 0xFF4F8B) : .white)
                    .frame(width: 32, height: 32)
                    .background(.black.opacity(0.38), in: Circle())
            }
            .buttonStyle(.plain)
            .padding(10)
            .accessibilityLabel(item.isFavorite ? "Убрать из избранного" : "В избранное")
        }
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight)
        .clipShape(RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(StudioTheme.subtleBorder(for: colorScheme), lineWidth: 1)
        )
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.35 : 0.12), radius: 10, y: 6)
    }
}
