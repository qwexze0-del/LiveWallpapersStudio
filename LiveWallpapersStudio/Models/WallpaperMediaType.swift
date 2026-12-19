import Foundation

enum WallpaperMediaType: String, CaseIterable, Identifiable, Codable, Sendable {
    case livePhoto
    case video
    case photo
    case animatedPreset

    var id: String { rawValue }

    var title: String {
        switch self {
        case .livePhoto: "Live Photo"
        case .video: "Видео"
        case .photo: "Фото"
        case .animatedPreset: "Анимация"
        }
    }

    var badgeText: String {
        switch self {
        case .livePhoto: "LIVE"
        case .video: "ВИДЕО"
        case .photo: "ФОТО"
        case .animatedPreset: "MOTION"
        }
    }

    var systemImage: String {
        switch self {
        case .livePhoto: "livephoto"
        case .video: "video"
        case .photo: "photo"
        case .animatedPreset: "sparkles.tv"
        }
    }

    var isAnimated: Bool {
        switch self {
        case .livePhoto, .video, .animatedPreset: true
        case .photo: false
        }
    }

    var exportHint: String {
        switch self {
        case .livePhoto:
            "Экспортируется как полноценное Live Photo (фото + видео). Можно установить в Настройках iPhone → Обои."
        case .video:
            "Экспортируется в медиатеку как видеофайл. iOS не позволяет ставить обычное видео напрямую как обои — при необходимости преобразуйте его в Live Photo."
        case .photo:
            "Сохраняется в медиатеку в высоком качестве. Готово к установке на экран блокировки."
        case .animatedPreset:
            "Встроенная анимированная сцена рендерится в разрешение iPhone 11 (828 × 1792) и сохраняется в медиатеку."
        }
    }
}
