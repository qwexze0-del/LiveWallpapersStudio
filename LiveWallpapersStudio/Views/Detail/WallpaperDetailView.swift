import Photos
import SwiftData
import SwiftUI

struct WallpaperDetailView: View {
    let item: WallpaperItem

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(AppSettings.self) private var settings

    @State private var isAnimating = true
    @State private var showLockScreenClock = false
    @State private var showInstallGuide = false
    @State private var showDeleteConfirm = false
    @State private var isExporting = false
    @State private var showAfterExportSheet = false
    @State private var statusBanner: String?
    @State private var errorMessage: String?
    @State private var livePhoto: PHLivePhoto?
    @State private var livePhotoTrigger = 0
    @State private var shareURL: URL?

    var body: some View {
        ZStack {
            fullScreenMedia

            if showLockScreenClock {
                lockScreenPreviewOverlay
            }

            // Bottom contrast scrim for controls
            VStack {
                LinearGradient(
                    colors: [.black.opacity(0.55), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 130)

                Spacer()

                LinearGradient(
                    colors: [.clear, .black.opacity(0.45), .black.opacity(0.88)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 290)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            // Foreground HUD (Liquid Glass controls on navigation layer only)
            VStack(spacing: 0) {
                topBar
                Spacer()
                bottomControls
            }
            .padding(.horizontal, StudioTheme.horizontalPadding)
            .padding(.top, 8)
            .padding(.bottom, 14)
        }
        .background(Color.black.ignoresSafeArea())
        .statusBarHidden(showLockScreenClock)
        .sheet(isPresented: $showInstallGuide) {
            InstallGuideSheet()
        }
        .confirmationDialog("Удалить обои?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Удалить", role: .destructive) {
                deleteWallpaper()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Файл будет удалён из локального хранилища приложения.")
        }
        .confirmationDialog(
            "Обои сохранены в «Фото»",
            isPresented: $showAfterExportSheet,
            titleVisibility: .visible
        ) {
            Button("Открыть Настройки") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Как установить") {
                showInstallGuide = true
            }
            Button("Готово", role: .cancel) {}
        } message: {
            Text("Из-за ограничений iOS сторонние приложения не могут менять экран блокировки напрямую. Откройте Настройки → Обои → Добавить новые обои и выберите сохранённый файл.")
        }
        .task {
            await prepareMediaForDetail()
        }
    }

    // MARK: - Full Screen Preview

    @ViewBuilder
    private var fullScreenMedia: some View {
        Group {
            if item.mediaType == .video,
               let url = MediaStorageService.shared.mediaURL(for: item.fileName) {
                LoopingVideoPlayerView(
                    url: url,
                    isPlaying: isAnimating && scenePhase == .active
                )
            } else if item.mediaType == .livePhoto, let livePhoto {
                LivePhotoPreviewView(
                    livePhoto: livePhoto,
                    playbackTrigger: $livePhotoTrigger
                )
            } else {
                WallpaperMediaPreviewView(
                    item: item,
                    animateBuiltIn: isAnimating && scenePhase == .active && settings.shouldAllowAnimations
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }

    private var lockScreenPreviewOverlay: some View {
        VStack(spacing: 4) {
            Text(currentDateString())
                .font(.headline.weight(.medium))
                .foregroundStyle(.white.opacity(0.9))
            Text(currentTimeString())
                .font(.system(size: 80, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
            Spacer()
        }
        .padding(.top, 64)
        .allowsHitTesting(false)
    }

    // MARK: - Top Bar

    private var topBar: some View {
        GlassEffectContainer(spacing: 10) {
            HStack {
                Button {
                    settings.impact(.light)
                    dismiss()
                } label: {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.glass)
                .accessibilityLabel("Закрыть")

                Spacer()

                HStack(spacing: 8) {
                    Button {
                        settings.impact(.light)
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showLockScreenClock.toggle()
                        }
                    } label: {
                        Image(systemName: showLockScreenClock ? "clock.fill" : "clock")
                            .font(.system(size: 15, weight: .semibold))
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.glass)
                    .tint(showLockScreenClock ? StudioTheme.purple : nil)
                    .accessibilityLabel("Пример экрана блокировки")

                    Button {
                        settings.impact(.light)
                        showInstallGuide = true
                    } label: {
                        Image(systemName: "questionmark")
                            .font(.system(size: 15, weight: .semibold))
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.glass)
                    .accessibilityLabel("Как установить")

                    if !item.isBuiltIn {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(width: 40, height: 40)
                        }
                        .buttonStyle(.glass)
                        .accessibilityLabel("Удалить")
                    }
                }
            }
        }
    }

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let statusBanner {
                Label(statusBanner, systemImage: "checkmark.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.green.opacity(0.75), in: Capsule())
            }

            if let errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.red.opacity(0.80), in: Capsule())
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Label(item.mediaType.title, systemImage: item.mediaType.systemImage)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(StudioTheme.purple.opacity(0.78), in: Capsule())

                    Text(item.category.title)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.18), in: Capsule())

                    Text(item.resolutionLabel)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.75))
                }

                Text(item.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)

                if !item.details.isEmpty {
                    Text(item.details)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.80))
                        .lineLimit(2)
                }
            }

            GlassEffectContainer(spacing: 10) {
                HStack(spacing: 10) {
                    if item.mediaType.isAnimated {
                        Button {
                            settings.impact(.light)
                            if item.mediaType == .livePhoto {
                                livePhotoTrigger += 1
                            } else {
                                isAnimating.toggle()
                            }
                        } label: {
                            Label(
                                item.mediaType == .livePhoto ? "Live" : (isAnimating ? "Пауза" : "Играть"),
                                systemImage: item.mediaType == .livePhoto
                                    ? "livephoto.play"
                                    : (isAnimating ? "pause.fill" : "play.fill")
                            )
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                        }
                        .buttonStyle(.glass)
                    }

                    Button {
                        settings.impact(.light)
                        withAnimation(.spring(duration: 0.25)) {
                            item.isFavorite.toggle()
                            item.updatedAt = .now
                        }
                        try? modelContext.save()
                    } label: {
                        Image(systemName: item.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(item.isFavorite ? Color(hex: 0xFF4F8B) : .white)
                            .frame(width: 48, height: 46)
                    }
                    .buttonStyle(.glass)
                    .accessibilityLabel("В избранное")

                    if let shareURL {
                        ShareLink(item: shareURL) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 18, weight: .semibold))
                                .frame(width: 48, height: 46)
                        }
                        .buttonStyle(.glass)
                        .accessibilityLabel("Поделиться")
                    }
                }
            }

            Button {
                Task { await exportToPhotos() }
            } label: {
                HStack(spacing: 8) {
                    if isExporting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "square.and.arrow.down")
                            .font(.headline)
                    }
                    Text(isExporting ? "Подготовка..." : "Установить обои")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .buttonStyle(.glassProminent)
            .tint(StudioTheme.purple)
            .disabled(isExporting)
        }
    }

    // MARK: - Actions

    private func prepareMediaForDetail() async {
        if item.isBuiltIn {
            shareURL = WallpaperRenderer.writeTemporaryPNG(for: item)
            return
        }

        shareURL = MediaStorageService.shared.mediaURL(for: item.fileName)

        if item.mediaType == .livePhoto,
           let photoURL = MediaStorageService.shared.mediaURL(for: item.fileName),
           let videoURL = MediaStorageService.shared.mediaURL(for: item.pairedVideoFileName) {
            PHLivePhoto.request(
                withResourceFileURLs: [photoURL, videoURL],
                placeholderImage: nil,
                targetSize: .zero,
                contentMode: .aspectFill
            ) { result, _ in
                Task { @MainActor in
                    self.livePhoto = result
                }
            }
        }
    }

    private func exportToPhotos() async {
        isExporting = true
        statusBanner = nil
        errorMessage = nil
        defer { isExporting = false }

        do {
            if item.isBuiltIn {
                guard let rendered = WallpaperRenderer.renderImage(for: item) else {
                    throw PhotoLibraryError.exportFailed("Не удалось подготовить изображение 828 × 1792.")
                }
                try await PhotoLibraryService.saveImage(rendered)
                settings.impact(.medium)
                statusBanner = "Сохранено в «Фото» (828 × 1792)."
                showAfterExportSheet = true
            } else {
                switch item.mediaType {
                case .livePhoto:
                    guard let photoURL = MediaStorageService.shared.mediaURL(for: item.fileName),
                          let videoURL = MediaStorageService.shared.mediaURL(for: item.pairedVideoFileName) else {
                        throw PhotoLibraryError.missingSourceFile
                    }
                    try await PhotoLibraryService.saveLivePhoto(photoURL: photoURL, pairedVideoURL: videoURL)
                    statusBanner = "Live Photo сохранено в «Фото»!"

                case .video:
                    guard let videoURL = MediaStorageService.shared.mediaURL(for: item.fileName) else {
                        throw PhotoLibraryError.missingSourceFile
                    }
                    try await PhotoLibraryService.saveVideoFile(at: videoURL)
                    statusBanner = "Видео сохранено в «Фото»!"

                case .photo:
                    guard let photoURL = MediaStorageService.shared.mediaURL(for: item.fileName) else {
                        throw PhotoLibraryError.missingSourceFile
                    }
                    try await PhotoLibraryService.saveImageFile(at: photoURL)
                    statusBanner = "Фото сохранено в медиатеку!"

                case .animatedPreset:
                    break
                }
                settings.impact(.medium)
                showAfterExportSheet = true
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func deleteWallpaper() {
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
        dismiss()
    }

    private func currentTimeString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: .now)
    }

    private func currentDateString() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "EEEE, d MMMM"
        return formatter.string(from: .now).capitalized
    }
}
