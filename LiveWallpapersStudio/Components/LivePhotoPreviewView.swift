import Photos
import PhotosUI
import SwiftUI

struct LivePhotoPreviewView: UIViewRepresentable {
    let livePhoto: PHLivePhoto
    @Binding var playbackTrigger: Int

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> PHLivePhotoView {
        let view = PHLivePhotoView()
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.livePhoto = livePhoto
        context.coordinator.lastTrigger = playbackTrigger
        return view
    }

    func updateUIView(_ uiView: PHLivePhotoView, context: Context) {
        if uiView.livePhoto !== livePhoto {
            uiView.livePhoto = livePhoto
        }
        if context.coordinator.lastTrigger != playbackTrigger {
            context.coordinator.lastTrigger = playbackTrigger
            uiView.stopPlayback()
            uiView.startPlayback(with: .full)
        }
    }

    final class Coordinator {
        var lastTrigger: Int = 0
    }
}
