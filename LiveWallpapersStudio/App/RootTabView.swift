import SwiftData
import SwiftUI

enum StudioTab: Hashable {
    case home
    case catalog
    case myWallpapers
    case settings
}

struct RootTabView: View {
    @State private var selectedTab: StudioTab = .home
    @State private var showImportSheet = false
    @State private var showInstallGuide = false
    @State private var selectedWallpaper: WallpaperItem?

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Главная", systemImage: "house", value: StudioTab.home) {
                NavigationStack {
                    HomeView(
                        onAddTap: { showImportSheet = true },
                        onGuideTap: { showInstallGuide = true },
                        onSelectWallpaper: { selectedWallpaper = $0 },
                        onOpenMyWallpapers: { selectedTab = .myWallpapers },
                        onOpenCatalog: { selectedTab = .catalog }
                    )
                }
            }

            Tab("Каталог", systemImage: "square.grid.2x2", value: StudioTab.catalog) {
                NavigationStack {
                    CatalogView(
                        onSelectWallpaper: { selectedWallpaper = $0 },
                        onAddTap: { showImportSheet = true }
                    )
                }
            }

            Tab("Мои обои", systemImage: "photo.stack", value: StudioTab.myWallpapers) {
                NavigationStack {
                    MyWallpapersView(
                        onAddTap: { showImportSheet = true },
                        onSelectWallpaper: { selectedWallpaper = $0 }
                    )
                }
            }

            Tab("Настройки", systemImage: "gearshape", value: StudioTab.settings) {
                NavigationStack {
                    SettingsView(onOpenGuide: { showInstallGuide = true })
                }
            }
        }
        .tint(StudioTheme.violet)
        .tabBarMinimizeBehavior(.onScrollDown)
        .sheet(isPresented: $showImportSheet) {
            ImportWallpaperSheet()
        }
        .sheet(isPresented: $showInstallGuide) {
            InstallGuideSheet()
        }
        .fullScreenCover(item: $selectedWallpaper) { wallpaper in
            WallpaperDetailView(item: wallpaper)
        }
    }
}
