import Photos
import PhotosUI
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct MovieTransferable: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let tempDir = FileManager.default.temporaryDirectory
            let ext = received.file.pathExtension.isEmpty ? "mov" : received.file.pathExtension
            let dest = tempDir.appendingPathComponent("\(UUID().uuidString).\(ext)")
            if FileManager.default.fileExists(atPath: dest.path) {
                try FileManager.default.removeItem(at: dest)
            }
            try FileManager.default.copyItem(at: received.file, to: dest)
            return Self(url: dest)
        }
    }
}

struct ImportWallpaperSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(AppSettings.self) private var settings

    @State private var pickerItem: PhotosPickerItem?
    @State private var title = ""
    @State private var details = ""
    @State private var category: WallpaperCategory = .myWallpapers
    @State private var isFavorite = false

    @State private var loadedMediaType: WallpaperMediaType?
    @State private var previewImageData: Data?
    @State private var previewImage: UIImage?
    @State private var previewVideoURL: URL?
    @State private var previewLivePhoto: PHLivePhoto?
    @State private var livePhotoTrigger = 0

    @State private var isLoading = false
    @State private var isSaving = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    previewCard

                    let hasLoadedMedia = loadedMediaType != nil
                    PhotosPicker(
                        selection: $pickerItem,
                        matching: .any(of: [.images, .videos, .livePhotos]),
                        photoLibrary: .shared()
                    ) {
                        HStack(spacing: 10) {
                            Image(systemName: hasLoadedMedia ? "arrow.triangle.2.circlepath" : "photo.on.rectangle.angled")
                                .font(.headline)
                            Text(hasLoadedMedia ? "Заменить файл" : "Выбрать из галереи iPhone")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(StudioTheme.purple)

                    if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(Color.red.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    metadataForm
                }
                .padding(StudioTheme.horizontalPadding)
                .padding(.bottom, 32)
            }
            .background(StudioBackgroundView())
            .navigationTitle("Новые обои")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") {
                        cleanupTempFiles()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task { await saveWallpaper() }
                    } label: {
                        if isSaving {
                            ProgressView()
                        } else {
                            Text("Сохранить")
                                .fontWeight(.semibold)
                        }
                    }
                    .disabled(loadedMediaType == nil || isLoading || isSaving)
                }
            }
            .onChange(of: pickerItem) { _, newValue in
                guard let newValue else { return }
                Task { await loadPickedItem(newValue) }
            }
        }
        .presentationDetents([.large])
    }

    // MARK: - Preview

    private var previewCard: some View {
        ZStack {
            if isLoading {
                VStack(spacing: 10) {
                    ProgressView()
                        .tint(.white)
                    Text("Загрузка файла...")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.opacity(0.75))
            } else if let previewLivePhoto {
                ZStack(alignment: .bottomTrailing) {
                    LivePhotoPreviewView(
                        livePhoto: previewLivePhoto,
                        playbackTrigger: $livePhotoTrigger
                    )
                    Button {
                        livePhotoTrigger += 1
                    } label: {
                        Label("Анимация", systemImage: "play.fill")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.glass)
                    .padding(12)
                }
            } else if let previewVideoURL {
                LoopingVideoPlayerView(url: previewVideoURL, isPlaying: true)
            } else if let previewImage {
                Image(uiImage: previewImage)
                    .resizable()
                    .scaledToFill()
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "plus.rectangle.on.folder")
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(StudioTheme.accentGradient)
                    Text("Выберите фото, видео или Live Photo")
                        .font(.subheadline.weight(.medium))
                    Text("Предпросмотр появится здесь перед сохранением")
                        .font(.caption)
                        .foregroundStyle(StudioTheme.secondaryText(for: colorScheme))
                }
                .padding(20)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(StudioTheme.cardSurface(for: colorScheme))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 300)
        .clipShape(RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: StudioTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(StudioTheme.subtleBorder(for: colorScheme), lineWidth: 1)
        )
        .overlay(alignment: .topLeading) {
            if let loadedMediaType {
                Label(loadedMediaType.title, systemImage: loadedMediaType.systemImage)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.black.opacity(0.55), in: Capsule())
                    .padding(12)
            }
        }
    }

    // MARK: - Form

    private var metadataForm: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Название")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                TextField("Например: Ночной неон", text: $title)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(
                        StudioTheme.cardSurface(for: colorScheme),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Описание")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                TextField("Короткая заметка о стиле или настроении", text: $details, axis: .vertical)
                    .lineLimit(2...4)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(
                        StudioTheme.cardSurface(for: colorScheme),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )
            }

            HStack {
                Label("Категория", systemImage: "folder")
                    .font(.subheadline.weight(.medium))
                Spacer()
                Picker("Категория", selection: $category) {
                    ForEach(WallpaperCategory.importableCases) { cat in
                        Text(cat.title).tag(cat)
                    }
                }
                .pickerStyle(.menu)
                .tint(StudioTheme.violet)
            }
            .padding(12)
            .background(
                StudioTheme.cardSurface(for: colorScheme),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )

            Toggle(isOn: $isFavorite) {
                Label("Сразу добавить в избранное", systemImage: isFavorite ? "heart.fill" : "heart")
                    .font(.subheadline.weight(.medium))
            }
            .tint(StudioTheme.purple)
            .padding(12)
            .background(
                StudioTheme.cardSurface(for: colorScheme),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )

            if let loadedMediaType {
                Text(loadedMediaType.exportHint)
                    .font(.caption)
                    .foregroundStyle(StudioTheme.secondaryText(for: colorScheme))
                    .padding(.horizontal, 4)
            }
        }
    }

    // MARK: - Loading & Saving

    private func loadPickedItem(_ item: PhotosPickerItem) async {
        isLoading = true
        errorMessage = nil
        cleanupTempFiles()
        previewImage = nil
        previewImageData = nil
        previewVideoURL = nil
        previewLivePhoto = nil
        loadedMediaType = nil

        defer { isLoading = false }

        do {
            // 1. Live Photo first
            if let livePhoto = try? await item.loadTransferable(type: PHLivePhoto.self) {
                previewLivePhoto = livePhoto
                loadedMediaType = .livePhoto
                if let data = try? await item.loadTransferable(type: Data.self) {
                    previewImageData = data
                    previewImage = UIImage(data: data)
                }
                if title.isEmpty { title = "Live Photo \(shortDateTag())" }
                return
            }

            // 2. Video
            if let movie = try? await item.loadTransferable(type: MovieTransferable.self) {
                previewVideoURL = movie.url
                loadedMediaType = .video
                if title.isEmpty { title = "Видео \(shortDateTag())" }
                return
            }

            // 3. Static photo
            if let data = try await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                previewImageData = data
                previewImage = image
                loadedMediaType = .photo
                if title.isEmpty { title = "Фото \(shortDateTag())" }
                return
            }

            errorMessage = "Не удалось распознать выбранный файл. Попробуйте другое фото, видео или Live Photo."
        } catch {
            errorMessage = "Ошибка загрузки: \(error.localizedDescription)"
        }
    }

    private func saveWallpaper() async {
        guard let loadedMediaType else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Обои \(shortDateTag())"
            : title.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            switch loadedMediaType {
            case .video:
                guard let url = previewVideoURL else { throw MediaStorageError.missingFile }
                let meta = try await MediaStorageService.shared.saveVideoFile(from: url)
                let newItem = WallpaperItem(
                    title: finalTitle,
                    details: details.trimmingCharacters(in: .whitespacesAndNewlines),
                    category: category,
                    mediaType: .video,
                    isFavorite: isFavorite,
                    isBuiltIn: false,
                    durationSeconds: meta.durationSeconds,
                    width: meta.width,
                    height: meta.height,
                    fileSizeBytes: meta.fileSizeBytes,
                    fileName: meta.fileName,
                    thumbnailFileName: meta.thumbnailFileName
                )
                modelContext.insert(newItem)

            case .photo:
                guard let data = previewImageData else { throw MediaStorageError.invalidImageData }
                let meta = try await MediaStorageService.shared.saveImageData(data, preferredExtension: "jpg")
                let newItem = WallpaperItem(
                    title: finalTitle,
                    details: details.trimmingCharacters(in: .whitespacesAndNewlines),
                    category: category,
                    mediaType: .photo,
                    isFavorite: isFavorite,
                    isBuiltIn: false,
                    width: meta.width,
                    height: meta.height,
                    fileSizeBytes: meta.fileSizeBytes,
                    fileName: meta.fileName,
                    thumbnailFileName: meta.thumbnailFileName
                )
                modelContext.insert(newItem)

            case .livePhoto:
                guard let livePhoto = previewLivePhoto else { throw MediaStorageError.missingFile }
                let extracted = try await extractLivePhotoResources(livePhoto)
                let imageData = try Data(contentsOf: extracted.photoURL)
                let meta = try await MediaStorageService.shared.saveImageData(imageData, preferredExtension: "jpg")
                let pairedName = try await MediaStorageService.shared.saveLivePhotoPairedVideo(from: extracted.videoURL)

                try? FileManager.default.removeItem(at: extracted.photoURL)
                try? FileManager.default.removeItem(at: extracted.videoURL)

                let newItem = WallpaperItem(
                    title: finalTitle,
                    details: details.trimmingCharacters(in: .whitespacesAndNewlines),
                    category: category,
                    mediaType: .livePhoto,
                    isFavorite: isFavorite,
                    isBuiltIn: false,
                    width: meta.width,
                    height: meta.height,
                    fileSizeBytes: meta.fileSizeBytes,
                    fileName: meta.fileName,
                    pairedVideoFileName: pairedName,
                    thumbnailFileName: meta.thumbnailFileName
                )
                modelContext.insert(newItem)

            case .animatedPreset:
                break
            }

            try modelContext.save()
            settings.impact(.medium)
            cleanupTempFiles()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func extractLivePhotoResources(_ livePhoto: PHLivePhoto) async throws -> (photoURL: URL, videoURL: URL) {
        let resources = PHAssetResource.assetResources(for: livePhoto)
        guard let photoResource = resources.first(where: { $0.type == .photo }),
              let videoResource = resources.first(where: { $0.type == .pairedVideo }) else {
            throw MediaStorageError.saveFailed("Не удалось извлечь пару фото и видео из Live Photo.")
        }

        let tempDir = FileManager.default.temporaryDirectory
        let photoURL = tempDir.appendingPathComponent("\(UUID().uuidString).jpg")
        let videoURL = tempDir.appendingPathComponent("\(UUID().uuidString).mov")

        let manager = PHAssetResourceManager.default()
        let options = PHAssetResourceRequestOptions()
        options.isNetworkAccessAllowed = true

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.writeData(for: photoResource, toFile: photoURL, options: options) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.writeData(for: videoResource, toFile: videoURL, options: options) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }

        return (photoURL, videoURL)
    }

    private func cleanupTempFiles() {
        if let url = previewVideoURL {
            try? FileManager.default.removeItem(at: url)
        }
    }

    private func shortDateTag() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM"
        return formatter.string(from: .now)
    }
}
