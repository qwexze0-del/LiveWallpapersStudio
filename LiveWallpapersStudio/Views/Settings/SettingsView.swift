import SwiftData
import SwiftUI

struct SettingsView: View {
    let onOpenGuide: () -> Void

    @Environment(AppSettings.self) private var settings
    @Query private var allWallpapers: [WallpaperItem]

    @State private var totalStorageBytes: Int64 = 0
    @State private var cacheBytes: Int64 = 0
    @State private var cacheClearedMessage: String?

    var body: some View {
        @Bindable var bindableSettings = settings

        Form {
            Section("Внешний вид") {
                Picker("Тема оформления", selection: $bindableSettings.themeMode) {
                    ForEach(AppThemeMode.allCases) { mode in
                        Label(mode.title, systemImage: mode.systemImage)
                            .tag(mode)
                    }
                }

                Picker("Сортировка по умолчанию", selection: $bindableSettings.defaultSortOrder) {
                    ForEach(WallpaperSortOrder.allCases) { order in
                        Text(order.title).tag(order)
                    }
                }
            }

            Section {
                Toggle("Автопауза в энергосбережении", isOn: $bindableSettings.batterySaverPause)
                Toggle("Анимация превью на карточках", isOn: $bindableSettings.animateCards)
                Toggle("Тактильный отклик", isOn: $bindableSettings.hapticsEnabled)
            } header: {
                Text("Производительность (iPhone 11)")
            } footer: {
                Text("Отключение анимаций на карточках снижает нагрузку на процессор A13 Bionic и экономит заряд аккумулятора.")
            }

            Section("Хранилище") {
                LabeledContent("Всего обоев", value: "\(allWallpapers.count)")
                LabeledContent("Загружено вами", value: "\(allWallpapers.filter { !$0.isBuiltIn }.count)")
                LabeledContent("Избранных", value: "\(allWallpapers.filter(\.isFavorite).count)")
                LabeledContent("Занято на устройстве", value: formatBytes(totalStorageBytes))
                LabeledContent("Кэш миниатюр", value: formatBytes(cacheBytes))

                Button("Очистить кэш превью") {
                    Task {
                        let freed = await MediaStorageService.shared.clearThumbnailCache()
                        cacheClearedMessage = "Очищено \(formatBytes(freed))."
                        await refreshStorageStats()
                    }
                }
                .foregroundStyle(StudioTheme.violet)

                if let cacheClearedMessage {
                    Text(cacheClearedMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Помощь и ограничения iOS") {
                Button {
                    onOpenGuide()
                } label: {
                    Label("Как установить живые обои", systemImage: "questionmark.circle")
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Ограничение платформы")
                        .font(.subheadline.weight(.medium))
                    Text("Сторонние приложения не могут автоматически менять обои на экране блокировки iOS. Сохраните обои в «Фото» и выберите их в системных Настройках.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)
            }

            Section("О приложении") {
                LabeledContent("Название", value: "Live Wallpapers Studio")
                LabeledContent("Версия", value: "1.0.0")
                LabeledContent("Целевая ОС", value: "iOS 26.3.1")
                LabeledContent("Оптимизация", value: "iPhone 11 (1792 × 828)")
            }
        }
        .scrollContentBackground(.hidden)
        .background(StudioBackgroundView())
        .navigationTitle("Настройки")
        .task {
            await refreshStorageStats()
        }
    }

    private func refreshStorageStats() async {
        totalStorageBytes = await MediaStorageService.shared.totalStorageBytes()
        cacheBytes = await MediaStorageService.shared.cacheStorageBytes()
    }

    private func formatBytes(_ value: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: value, countStyle: .file)
    }
}
