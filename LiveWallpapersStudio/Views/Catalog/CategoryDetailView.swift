import SwiftData
import SwiftUI

struct CategoryDetailView: View {
    let category: WallpaperCategory
    let onSelectWallpaper: (WallpaperItem) -> Void
    let onAddTap: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(AppSettings.self) private var settings

    @Query(sort: \WallpaperItem.createdAt, order: .reverse)
    private var allWallpapers: [WallpaperItem]

    @State private var sortOrder: WallpaperSortOrder = .newest
    @State private var selectedFilter: MediaFilter = .all

    enum MediaFilter: String, CaseIterable, Identifiable {
        case all = "Все"
        case animated = "Живые"
        case photo = "Фото"
        case favorites = "Избранное"

        var id: String { rawValue }
    }

    private var categoryItems: [WallpaperItem] {
        var items = allWallpapers.filter { item in
            if category == .myWallpapers {
                return !item.isBuiltIn || item.category == .myWallpapers
            }
            return item.category == category
        }

        switch selectedFilter {
        case .all:
            break
        case .animated:
            items = items.filter { $0.mediaType.isAnimated }
        case .photo:
            items = items.filter { $0.mediaType == .photo }
        case .favorites:
            items = items.filter(\.isFavorite)
        }

        switch sortOrder {
        case .newest:
            items.sort { $0.createdAt > $1.createdAt }
        case .oldest:
            items.sort { $0.createdAt < $1.createdAt }
        case .titleAZ:
            items.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .favoritesFirst:
            items.sort {
                if $0.isFavorite != $1.isFavorite { return $0.isFavorite }
                return $0.createdAt > $1.createdAt
            }
        case .mediaType:
            items.sort { $0.mediaTypeRaw < $1.mediaTypeRaw }
        }
        return items
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ScrollView(.horizontal, showsIndicators: false) {
                    GlassEffectContainer(spacing: 8) {
                        HStack(spacing: 8) {
                            ForEach(MediaFilter.allCases) { filter in
                                Button {
                                    settings.impact(.light)
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedFilter = filter
                                    }
                                } label: {
                                    Text(filter.rawValue)
                                        .font(.subheadline.weight(.medium))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                }
                                .buttonStyle(.glass)
                                .tint(selectedFilter == filter ? StudioTheme.purple : nil)
                            }
                        }
                    }
                }

                if categoryItems.isEmpty {
                    EmptyStateView(
                        systemImage: category.systemImage,
                        title: "В категории пока пусто",
                        message: "Загрузите свои видео, фото или Live Photos и выберите категорию «\(category.title)».",
                        buttonTitle: "Добавить обои",
                        action: onAddTap
                    )
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(categoryItems) { item in
                            WallpaperCardView(
                                item: item,
                                cardHeight: 256,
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
            .padding(.horizontal, StudioTheme.horizontalPadding)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(StudioBackgroundView())
        .navigationTitle(category.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Сортировка", selection: $sortOrder) {
                        ForEach(WallpaperSortOrder.allCases) { order in
                            Label(order.title, systemImage: order.systemImage)
                                .tag(order)
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
                .accessibilityLabel("Сортировка")
            }
        }
        .onAppear {
            sortOrder = settings.defaultSortOrder
        }
    }
}
