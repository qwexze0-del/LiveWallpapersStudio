import SwiftUI

struct InstallGuideSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Реальные возможности iOS", systemImage: "info.circle.fill")
                            .font(.headline)
                            .foregroundStyle(StudioTheme.violet)

                        Text("Apple не разрешает сторонним приложениям автоматически менять обои на экране блокировки. Live Wallpapers Studio сохраняет ваши обои и совместимые Live Photos в медиатеку «Фото», после чего вы легко устанавливаете их через системные настройки iPhone.")
                            .font(.subheadline)
                            .foregroundStyle(StudioTheme.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        StudioTheme.cardSurface(for: colorScheme),
                        in: RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous)
                    )

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Пошаговая инструкция")
                            .font(.title3.weight(.bold))

                        guideStep(
                            number: "1",
                            title: "Сохраните обои в «Фото»",
                            detail: "На экране просмотра нажмите кнопку «Сохранить». Для Live Photo сохранятся оба компонента (фото + движение)."
                        )
                        guideStep(
                            number: "2",
                            title: "Откройте Настройки iPhone",
                            detail: "Перейдите в раздел «Обои» и нажмите «Добавить новые обои»."
                        )
                        guideStep(
                            number: "3",
                            title: "Выберите файл из медиатеки",
                            detail: "Откройте вкладку «Фото» или «Live Photo», найдите сохранённый файл и настройте масштаб."
                        )
                        guideStep(
                            number: "4",
                            title: "Включите эффект Live Photo",
                            detail: "Если версия iOS и выбранный файл поддерживают анимацию, нажмите иконку Live Photo в углу и выберите «Сделать парой обоев»."
                        )
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        StudioTheme.cardSurface(for: colorScheme),
                        in: RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous)
                    )

                    VStack(alignment: .leading, spacing: 6) {
                        Label("Совет для iPhone 11", systemImage: "iphone")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(StudioTheme.blue)

                        Text("Оптимальное разрешение для экрана Liquid Retina HD — 828 × 1792 px (соотношение 19.5:9). Встроенные обои рендерятся точно под этот формат.")
                            .font(.caption)
                            .foregroundStyle(StudioTheme.secondaryText(for: colorScheme))
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        StudioTheme.blue.opacity(0.10),
                        in: RoundedRectangle(cornerRadius: StudioTheme.smallCornerRadius, style: .continuous)
                    )
                }
                .padding(StudioTheme.horizontalPadding)
                .padding(.bottom, 24)
            }
            .background(StudioBackgroundView())
            .navigationTitle("Установка обоев")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func guideStep(number: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(StudioTheme.accentGradient, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(StudioTheme.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
