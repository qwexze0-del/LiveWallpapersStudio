import SwiftData
import SwiftUI

struct MyWallpapersView: View {
    let onAddTap: () -> Void
    let onSelectWallpaper: (WallpaperItem) -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(AppSettings.self) private var settings

    @Query(sort: \WallpaperItem.createdAt, order: .reverse)
    private var allWallpapers: [WallpaperItem]

    @State private var selectedFilter: CollectionFilter = .all
    @State private var sortOrder: WallpaperSortOrder = .newest
    @State private var itemPendingDelete: WallpaperItem?

    enum CollectionFilter: String, CaseIterable, Identifiable {
        case all = "Все"
        case livePhoto = "Live Photo"
        case video = "Видео"
        case photo = "Фото"
        case favorites = "Избранное"

        var id: String { rawValue }
    }

    private var userItems: [WallpaperItem] {
        var items = allWallpapers.filter { item in
            if selectedFilter == .favorites {
                return item.isFavorite
            }
            return !item.isBuiltIn
        }

        switch selectedFilter {
        case .all, .favorites:
            break
        case .livePhoto:
            items = items.filter { $0.mediaType == .livePhoto }
        case .video:
            items = items.filter { $0.mediaType == .video }
        case .photo:
            items = items.filter { $0.mediaType == .photo }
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
                            ForEach(CollectionFilter.allCases) { filter in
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

                if userItems.isEmpty {
                    EmptyStateView(
                        systemImage: selectedFilter == .favorites ? "heart.slash" : "photo.stack",
                        title: selectedFilter == .favorites ? "Нет избранных обоев" : "Коллекция пока пуста",
                        message: selectedFilter == .favorites
                            ? "Отмечайте понравившиеся обои сердечком, чтобы быстро находить их здесь."
                            : "Загрузите видео, фото или Live Photos из галереи iPhone.",
                        buttonTitle: selectedFilter == .favorites ? nil : "+ Добавить обои",
                        action: selectedFilter == .favorites ? nil : onAddTap
                    )
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(userItems) { item in
                            WallpaperCardView(
                                item: item,
                                cardHeight: 256,
                                animatePreview: false,
                                onFavoriteTap: { toggleFavorite(item) },
                                onTap: { onSelectWallpaper(item) }
                            )
                            .contextMenu {
                                Button {
                                    toggleFavorite(item)
                                } label: {
                                    Label(
                                        item.isFavorite ? "Убрать из избранного" : "В избранное",
                                        systemImage: item.isFavorite ? "heart.slash" : "heart"
                                    )
                                }

                                if !item.isBuiltIn {
                                    Button(role: .destructive) {
                                        itemPendingDelete = item
                                    } label: {
                                        Label("Удалить", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, StudioTheme.horizontalPadding)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(StudioBackgroundView())
        .navigationTitle("Мои обои")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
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

                Button {
                    settings.impact(.light)
                    onAddTap()
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Добавить обои")
            }
        }
        .onAppear {
            sortOrder = settings.defaultSortOrder
        }
        .confirmationDialog(
            "Удалить обои?",
            isPresented: Binding(
                get: { itemPendingDelete != nil },
                set: { if !$0 { itemPendingDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Удалить", role: .destructive) {
                if let itemPendingDelete {
                    deleteItem(itemPendingDelete)
                }
                itemPendingDelete = nil
            }
            Button("Отмена", role: .cancel) {
                itemPendingDelete = nil
            }
        } message: {
            Text("Файл будет удалён из приложения. Ваша оригинальная медиатека «Фото» не затронута.")
        }
    }

    private func toggleFavorite(_ item: WallpaperItem) {
        settings.impact(.light)
        withAnimation(.spring(duration: 0.25)) {
            item.isFavorite.toggle()
            item.updatedAt = .now
        }
        try? modelContext.save()
    }

    private func deleteItem(_ item: WallpaperItem) {
        settings.impact(.medium)
        let file = item.fileName
        let paired = item.pairedVideoFileName
        let thumb = item.thumbnailFileName
        modelContext.delete(item)
        try? modelContext.save()
        Task {
            await MediaStorageService.shared.deleteFiles(
                fileName: file,
                pairedVideoFileName: paired,
                thumbnailFileName: thumb
            )
        }
    }
}
