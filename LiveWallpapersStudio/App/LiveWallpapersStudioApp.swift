import SwiftData
import SwiftUI

@main
struct LiveWallpapersStudioApp: App {
    @State private var settings = AppSettings()

    private let sharedModelContainer: ModelContainer = {
        let schema = Schema([
            WallpaperItem.self
        ])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Не удалось инициализировать SwiftData ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(settings)
                .preferredColorScheme(settings.themeMode.colorScheme)
                .task {
                    SampleDataSeeder.seedIfNeeded(context: sharedModelContainer.mainContext)
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
