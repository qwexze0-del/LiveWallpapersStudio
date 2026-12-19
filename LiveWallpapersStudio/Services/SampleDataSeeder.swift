import Foundation
import SwiftData

@MainActor
enum SampleDataSeeder {
    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<WallpaperItem>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        let now = Date()
        let samples: [(String, String, WallpaperCategory, WallpaperMediaType, Int, UInt32, UInt32, UInt32, Bool)] = [
            // Космос
            ("Туманность Ориона", "Глубокий космос с фиолетово-синим свечением и мягким движением звёзд.", .space, .animatedPreset, 101, 0x7C3AED, 0x0F172A, 0x38BDF8, true),
            ("Синее затмение", "Плавно пульсирующее кольцо затмения над тёмным горизонтом.", .space, .animatedPreset, 102, 0x2563EB, 0x020617, 0xA855F7, false),
            // Неон
            ("Кибер-волна", "Неоновые импульсы в стиле футуристического Токио.", .neon, .animatedPreset, 201, 0x06B6D4, 0x3B0764, 0xF472B6, true),
            ("Ультрафиолет", "Живой градиент с электрическим синим и розовым акцентом.", .neon, .animatedPreset, 202, 0xA855F7, 0x1E1B4B, 0x22D3EE, false),
            // Абстракция
            ("Жидкое стекло", "Перетекающие световые сферы на глубоком чёрном фоне.", .abstract, .animatedPreset, 301, 0x8B5CF6, 0x1D4ED8, 0xEC4899, true),
            ("Хроматический поток", "Мягкие абстрактные волны для спокойного экрана блокировки.", .abstract, .animatedPreset, 302, 0x6366F1, 0x0F172A, 0x60A5FA, false),
            // Аниме
            ("Сумерки Токио", "Тёплый закат над облаками и силуэтом неба.", .anime, .animatedPreset, 401, 0xFF4F8B, 0x4C1D95, 0xFDE047, false),
            ("Звёздный дождь", "Атмосферная ночная сцена с мягкими световыми шлейфами.", .anime, .animatedPreset, 402, 0x9333EA, 0x0F172A, 0x38BDF8, true),
            // Машины
            ("Ночной спорткар", "Отражения фар и неоновой трассы на мокром асфальте.", .cars, .animatedPreset, 501, 0xFF5F38, 0x1E3A8A, 0x38BDF8, false),
            ("Скорость света", "Динамичные линии размытия в тёмно-синей палитре.", .cars, .animatedPreset, 502, 0x2563EB, 0x09090B, 0xF97316, false),
            // Природа
            ("Северное сияние", "Плавные изумрудно-синие ленты полярного неба.", .nature, .animatedPreset, 601, 0x10B981, 0x0F172A, 0x38BDF8, true),
            ("Глубина океана", "Спокойные бирюзовые переливы и лучи света под водой.", .nature, .animatedPreset, 602, 0x0EA5E9, 0x064E3B, 0xA7F3D0, false),
            // Город
            ("Неоновый мегаполис", "Огни ночных небоскрёбов и синяя дымка над проспектом.", .city, .animatedPreset, 701, 0x3B82F6, 0x09090B, 0xC084FC, false),
            ("Полуночный мост", "Силуэт города с отражением огней в спокойной реке.", .city, .animatedPreset, 702, 0x6366F1, 0x111827, 0x60A5FA, false),
            // Минимализм
            ("Обсидиановая сфера", "Минималистичная композиция для чистого и строгого стиля.", .minimalism, .animatedPreset, 801, 0x475569, 0x020617, 0x94A3B8, false),
            ("Тихая линия", "Деликатный светлый блик на глубоком графитовом фоне.", .minimalism, .animatedPreset, 802, 0x334155, 0x000000, 0xCBD5E1, false)
        ]

        for (index, item) in samples.enumerated() {
            let timestamp = now.addingTimeInterval(-Double(index) * 3600 * 5)
            let wallpaper = WallpaperItem(
                title: item.0,
                details: item.1,
                category: item.2,
                mediaType: item.3,
                isFavorite: item.8,
                isBuiltIn: true,
                createdAt: timestamp,
                updatedAt: timestamp,
                durationSeconds: 0,
                width: 828,
                height: 1792,
                fileSizeBytes: 0,
                artworkSeed: item.4,
                primaryHex: item.5,
                secondaryHex: item.6,
                accentHex: item.7
            )
            context.insert(wallpaper)
        }

        try? context.save()
    }
}
