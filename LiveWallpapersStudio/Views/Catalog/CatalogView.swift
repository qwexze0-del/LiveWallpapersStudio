import SwiftData
import SwiftUI

struct CatalogView: View {
    let onSelectWallpaper: (WallpaperItem) -> Void
    let onAddTap: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(AppSettings.self) private var settings

    @Query(sort: \WallpaperItem.createdAt, order: .reverse)
    private var allWallpapers: [WallpaperItem]

    @State private var searchText = ""

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var filteredWallpapers: [WallpaperItem] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        return allWallpapers.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed) ||
            $0.details.localizedCaseInsensitiveContains(trimmed) ||
            $0.category.title.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    searchResultsSection
                } else {
                    Text("9 категорий живых и стильных обоев, оптимизированных под экран iPhone 11.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(WallpaperCategory.allCases) { category in
                            NavigationLink {
                                CategoryDetailView(
                                    category: category,
                                    onSelectWallpaper: onSelectWallpaper,
                                    onAddTap: onAddTap
                                )
                            } label: {
                                CategoryTileLabel(
                                    category: category,
                                    count: count(for: category)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, StudioTheme.horizontalPadding)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(StudioBackgroundView())
        .navigationTitle("Каталог")
        .searchable(text: $searchText, prompt: "Поиск по названию или категории")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    settings.impact(.light)
                    onAddTap()
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Добавить обои")
            }
        }
    }

    private var searchResultsSection: some View {
        Group {
            if filteredWallpapers.isEmpty {
                EmptyStateView(
                    systemImage: "magnifyingglass",
                    title: "Ничего не найдено",
                    message: "Попробуйте другой запрос или выберите категорию в каталоге."
                )
            } else {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(filteredWallpapers) { item in
                        WallpaperCardView(
                            item: item,
                            cardHeight: 248,
                            animatePreview: false,
                            onFavoriteTap: {
                                settings.impact(.light)
                                item.isFavorite.toggle()
                                item.updatedAt = .now
                                try? modelContext.save()
                            },
                            onTap: { onSelectWallpaper(item) }
                        )
                    }
                }
            }
        }
    }

    private func count(for category: WallpaperCategory) -> Int {
        if category == .myWallpapers {
            return allWallpapers.filter { !$0.isBuiltIn || $0.category == .myWallpapers }.count
        }
        return allWallpapers.filter { $0.category == category }.count
    }
}

/// Pure label version for NavigationLink compatibility without nested Button conflict.
private struct CategoryTileLabel: View {
    let category: WallpaperCategory
    let count: Int

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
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
                    Text(category.subtitle)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.76))
                        .lineLimit(1)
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
}
