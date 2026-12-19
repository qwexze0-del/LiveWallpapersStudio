import SwiftUI

enum AppThemeMode: String, CaseIterable, Identifiable, Sendable {
    case dark
    case light
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dark: "Тёмная"
        case .light: "Светлая"
        case .system: "Системная"
        }
    }

    var systemImage: String {
        switch self {
        case .dark: "moon.fill"
        case .light: "sun.max.fill"
        case .system: "circle.lefthalf.filled"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .dark: .dark
        case .light: .light
        case .system: nil
        }
    }
}

enum WallpaperSortOrder: String, CaseIterable, Identifiable, Sendable {
    case newest
    case oldest
    case titleAZ
    case favoritesFirst
    case mediaType

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newest: "Сначала новые"
        case .oldest: "Сначала старые"
        case .titleAZ: "По названию (А–Я)"
        case .favoritesFirst: "Сначала избранные"
        case .mediaType: "По типу файла"
        }
    }

    var systemImage: String {
        switch self {
        case .newest: "clock.arrow.circlepath"
        case .oldest: "clock"
        case .titleAZ: "textformat"
        case .favoritesFirst: "heart"
        case .mediaType: "square.stack"
        }
    }
}

@Observable
@MainActor
final class AppSettings {
    private enum Keys {
        static let themeMode = "settings.themeMode"
        static let defaultSortOrder = "settings.defaultSortOrder"
        static let batterySaverPause = "settings.batterySaverPause"
        static let animateCards = "settings.animateCards"
        static let hapticsEnabled = "settings.hapticsEnabled"
        static let hasSeenInstallHint = "settings.hasSeenInstallHint"
    }

    var themeMode: AppThemeMode {
        didSet { UserDefaults.standard.set(themeMode.rawValue, forKey: Keys.themeMode) }
    }

    var defaultSortOrder: WallpaperSortOrder {
        didSet { UserDefaults.standard.set(defaultSortOrder.rawValue, forKey: Keys.defaultSortOrder) }
    }

    var batterySaverPause: Bool {
        didSet { UserDefaults.standard.set(batterySaverPause, forKey: Keys.batterySaverPause) }
    }

    var animateCards: Bool {
        didSet { UserDefaults.standard.set(animateCards, forKey: Keys.animateCards) }
    }

    var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: Keys.hapticsEnabled) }
    }

    var hasSeenInstallHint: Bool {
        didSet { UserDefaults.standard.set(hasSeenInstallHint, forKey: Keys.hasSeenInstallHint) }
    }

    init() {
        let defaults = UserDefaults.standard
        if let rawTheme = defaults.string(forKey: Keys.themeMode),
           let mode = AppThemeMode(rawValue: rawTheme) {
            self.themeMode = mode
        } else {
            self.themeMode = .dark
        }

        if let rawSort = defaults.string(forKey: Keys.defaultSortOrder),
           let order = WallpaperSortOrder(rawValue: rawSort) {
            self.defaultSortOrder = order
        } else {
            self.defaultSortOrder = .newest
        }

        if defaults.object(forKey: Keys.batterySaverPause) != nil {
            self.batterySaverPause = defaults.bool(forKey: Keys.batterySaverPause)
        } else {
            self.batterySaverPause = true
        }

        if defaults.object(forKey: Keys.animateCards) != nil {
            self.animateCards = defaults.bool(forKey: Keys.animateCards)
        } else {
            self.animateCards = true
        }

        if defaults.object(forKey: Keys.hapticsEnabled) != nil {
            self.hapticsEnabled = defaults.bool(forKey: Keys.hapticsEnabled)
        } else {
            self.hapticsEnabled = true
        }

        self.hasSeenInstallHint = defaults.bool(forKey: Keys.hasSeenInstallHint)
    }

    var shouldAllowAnimations: Bool {
        if !animateCards { return false }
        if batterySaverPause && ProcessInfo.processInfo.isLowPowerModeEnabled {
            return false
        }
        return true
    }

    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        guard hapticsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}
