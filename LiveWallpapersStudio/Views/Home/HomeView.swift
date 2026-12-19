import SwiftData
import SwiftUI

struct HomeView: View {
    let onAddTap: () -> Void
    let onGuideTap: () -> Void
    let onSelectWallpaper: (WallpaperItem) -> Void
    let onOpenMyWallpapers: () -> Void
    let onOpenCatalog: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(AppSettings.self) private var settings

    @Query(sort: \WallpaperItem.createdAt, order: .reverse)
    private var allWallpapers: [WallpaperItem]

    private var userCollection: [WallpaperItem] {
        allWallpapers.filter { !$0.isBuiltIn }
    }

    private var favorites: [WallpaperItem] {
        allWallpapers.filter(\.isFavorite)
    }

    private var recentWallpapers: [WallpaperItem] {
        Array(allWallpapers.prefix(6))
    }

    private var allowCardAnimation: Bool {
        scenePhase == .active && settings.shouldAllowAnimations
    }

    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                heroAddSection

                myCollectionSection

                favoritesSection

                recentlyAddedSection
            }
            .padding(.horizontal, StudioTheme.horizontalPadding)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(StudioBackgroundView())
        .navigationTitle("Live Wallpapers")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    settings.impact(.light)
                    onGuideTap()
                } label: {
                    Image(systemName: "questionmark.circle")
                }
                .accessibilityLabel("Инструкция по установке")

                Button {
                    settings.impact(.light)
                    toggleThemeQuick()
                } label: {
                    Image(systemName: colorScheme == .dark ? "sun.max" : "moon")
                }
                .accessibilityLabel("Переключить тему")
            }
        }
    }

    // MARK: - Hero Add Button

    private var heroAddSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("STUDIO • iPhone 11")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white.opacity(0.82))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.white.opacity(0.16), in: Capsule())

                Text("Ваша коллекция\nживых обоев")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                    .lineSpacing(2)

                Text("Импортируйте видео, фото и Live Photos из галереи в пару нажатий.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.82))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                settings.impact(.medium)
                onAddTap()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                    Text("Добавить обои")
                        .font(.headline)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.semibold))
                        .opacity(0.85)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 15)
                .background(.white.opacity(0.20), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(.white.opacity(0.28), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(StudioTheme.heroGradient, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: StudioTheme.purple.opacity(colorScheme == .dark ? 0.36 : 0.22), radius: 18, y: 10)
    }

    // MARK: - My Collection

    private var myCollectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: "Моя коллекция",
                count: userCollection.count,
                actionTitle: "Все",
                action: onOpenMyWallpapers
            )

            if userCollection.isEmpty {
                Button {
                    settings.impact(.light)
                    onAddTap()
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(StudioTheme.violet)
                            .frame(width: 52, height: 52)
                            .background(StudioTheme.purple.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Загрузите свои первые обои")
                                .font(.subheadline.weight(.semibold))
                            Text("Поддержка видео, фото и Live Photos")
                                .font(.caption)
                                .foregroundStyle(StudioTheme.secondaryText(for: colorScheme))
                        }
                        Spacer()
                        Image(systemName: "plus")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(StudioTheme.violet)
                    }
                    .padding(14)
                    .background(
                        StudioTheme.cardSurface(for: colorScheme),
                        in: RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous)
                            .strokeBorder(StudioTheme.subtleBorder(for: colorScheme), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(userCollection.prefix(10)) { item in
                            WallpaperCardView(
                                item: item,
                                cardHeight: 220,
                                animatePreview: false,
                                onFavoriteTap: { toggleFavorite(item) },
                                onTap: { onSelectWallpaper(item) }
                            )
                            .frame(width: 150)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    // MARK: - Favorites

    private var favoritesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: "Избранное",
                count: favorites.count,
                actionTitle: "Каталог",
                action: onOpenCatalog
            )

            if favorites.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "heart")
                        .font(.title3)
                        .foregroundStyle(StudioTheme.violet)
                    Text("Нажмите на сердечко на карточке, чтобы сохранить понравившиеся обои здесь.")
                        .font(.caption)
                        .foregroundStyle(StudioTheme.secondaryText(for: colorScheme))
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    StudioTheme.cardSurface(for: colorScheme),
                    in: RoundedRectangle(cornerRadius: StudioTheme.smallCornerRadius, style: .continuous)
                )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(favorites.prefix(10)) { item in
                            WallpaperCardView(
                                item: item,
                                cardHeight: 220,
                                animatePreview: allowCardAnimation,
                                onFavoriteTap: { toggleFavorite(item) },
                                onTap: { onSelectWallpaper(item) }
                            )
                            .frame(width: 150)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    // MARK: - Recently Added

    private var recentlyAddedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: "Недавно добавленные",
                count: allWallpapers.count,
                actionTitle: nil,
                action: nil
            )

            LazyVGrid(columns: gridColumns, spacing: 12) {
                ForEach(recentWallpapers) { item in
                    WallpaperCardView(
                        item: item,
                        cardHeight: 248,
                        animatePreview: false,
                        onFavoriteTap: { toggleFavorite(item) },
                        onTap: { onSelectWallpaper(item) }
                    )
                }
            }
        }
    }

    // MARK: - Helpers

    private func sectionHeader(
        title: String,
        count: Int,
        actionTitle: String?,
        action: (() -> Void)?
    ) -> some View {
        HStack(alignment: .firstTextBaseline) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.title3.weight(.bold))
                Text("\(count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(StudioTheme.violet)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(StudioTheme.purple.opacity(0.14), in: Capsule())
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(StudioTheme.violet)
            }
        }
    }

    private func toggleFavorite(_ item: WallpaperItem) {
        settings.impact(.light)
        withAnimation(.spring(duration: 0.28)) {
            item.isFavorite.toggle()
            item.updatedAt = .now
        }
        try? modelContext.save()
    }

    private func toggleThemeQuick() {
        settings.themeMode = colorScheme == .dark ? .light : .dark
    }
}
