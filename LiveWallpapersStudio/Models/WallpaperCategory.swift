import SwiftUI

enum WallpaperCategory: String, CaseIterable, Identifiable, Codable, Sendable {
    case anime
    case cars
    case nature
    case space
    case city
    case abstract
    case neon
    case minimalism
    case myWallpapers

    var id: String { rawValue }

    var title: String {
        switch self {
        case .anime: "Аниме"
        case .cars: "Машины"
        case .nature: "Природа"
        case .space: "Космос"
        case .city: "Город"
        case .abstract: "Абстракция"
        case .neon: "Неон"
        case .minimalism: "Минимализм"
        case .myWallpapers: "Мои обои"
        }
    }

    var subtitle: String {
        switch self {
        case .anime: "Атмосферные сцены и закаты"
        case .cars: "Суперкары и ночной свет"
        case .nature: "Горы, океан и северное сияние"
        case .space: "Туманности, планеты и звёзды"
        case .city: "Небоскрёбы и огни мегаполисов"
        case .abstract: "Плавные формы и градиенты"
        case .neon: "Киберпанк и яркие акценты"
        case .minimalism: "Чистые линии и спокойствие"
        case .myWallpapers: "Загруженные вами файлы"
        }
    }

    var systemImage: String {
        switch self {
        case .anime: "sparkles"
        case .cars: "car"
        case .nature: "leaf"
        case .space: "moon.stars"
        case .city: "building.2"
        case .abstract: "waveform.path.ecg"
        case .neon: "bolt"
        case .minimalism: "circle.lefthalf.filled"
        case .myWallpapers: "photo.stack"
        }
    }

    var primaryColor: Color {
        switch self {
        case .anime: Color(hex: 0xFF4F8B)
        case .cars: Color(hex: 0xFF5F38)
        case .nature: Color(hex: 0x10B981)
        case .space: Color(hex: 0x7C3AED)
        case .city: Color(hex: 0x3B82F6)
        case .abstract: Color(hex: 0x8B5CF6)
        case .neon: Color(hex: 0x06B6D4)
        case .minimalism: Color(hex: 0x64748B)
        case .myWallpapers: Color(hex: 0x6366F1)
        }
    }

    var secondaryColor: Color {
        switch self {
        case .anime: Color(hex: 0x7C3AED)
        case .cars: Color(hex: 0x1D4ED8)
        case .nature: Color(hex: 0x0EA5E9)
        case .space: Color(hex: 0x1E1B4B)
        case .city: Color(hex: 0x6366F1)
        case .abstract: Color(hex: 0xEC4899)
        case .neon: Color(hex: 0xA855F7)
        case .minimalism: Color(hex: 0x1E293B)
        case .myWallpapers: Color(hex: 0x2563EB)
        }
    }

    var accentColor: Color {
        switch self {
        case .anime: Color(hex: 0xFDE047)
        case .cars: Color(hex: 0x38BDF8)
        case .nature: Color(hex: 0xA7F3D0)
        case .space: Color(hex: 0x38BDF8)
        case .city: Color(hex: 0xC084FC)
        case .abstract: Color(hex: 0x60A5FA)
        case .neon: Color(hex: 0xF472B6)
        case .minimalism: Color(hex: 0xCBD5E1)
        case .myWallpapers: Color(hex: 0xA78BFA)
        }
    }

    /// Categories selectable when importing user wallpapers (all 9).
    static var importableCases: [WallpaperCategory] {
        allCases
    }

    /// Art seed used for category cover preview.
    var previewSeed: Int {
        switch self {
        case .anime: 11
        case .cars: 22
        case .nature: 33
        case .space: 44
        case .city: 55
        case .abstract: 66
        case .neon: 77
        case .minimalism: 88
        case .myWallpapers: 99
        }
    }
}
