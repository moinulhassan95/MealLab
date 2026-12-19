import SwiftUI
import MealLabCore
import AVKit
import PhotosUI
import UniformTypeIdentifiers

struct Clip: Transferable {
    let url: URL
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .movie) { file in
            let target = URL.temporaryDirectory.appending(path: UUID().uuidString).appendingPathExtension(file.file.pathExtension)
            try FileManager.default.copyItem(at: file.file, to: target)
            return Clip(url: target)
        }
    }
}

struct Player: UIViewControllerRepresentable {
    let player: AVPlayer
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let screen = AVPlayerViewController()
        screen.player = player
        screen.allowsPictureInPicturePlayback = true
        return screen
    }
    func updateUIViewController(_ view: AVPlayerViewController, context: Context) {}
}

@main struct VideoApp: App {
    @State var selection: PhotosPickerItem?
    @State var player = AVPlayer()
    @State var status = "Choose a cooking video from Photos."
    @State var url: URL?
    @State var loading = false

    var body: some Scene {
        WindowGroup {
            VStack {
                PhotosPicker("Choose cooking clip", selection: $selection, matching: .videos)
                Text(status)
                if loading { ProgressView() }
                Player(player: player)
            }
            .padding()
            .task(id: selection) {
                guard let selection else { return }
                clear()
                loading = true
                status = "Opening clip…"
                do {
                    guard let clip = try await selection.loadTransferable(type: Clip.self) else { throw CocoaError(.fileReadUnknown) }
                    if Task.isCancelled { try? FileManager.default.removeItem(at: clip.url); return }
                    url = clip.url
                    let session = AVAudioSession.sharedInstance()
                    try session.setCategory(.playback, mode: .moviePlayback)
                    try session.setActive(true)
                    player.replaceCurrentItem(with: AVPlayerItem(url: clip.url))
                    status = "Press play to start."
                } catch {
                    if !Task.isCancelled { status = "Cannot open that clip. Choose another." }
                }
                if !Task.isCancelled { loading = false }
            }
            .onReceive(player.publisher(for: \.timeControlStatus)) { state in
                if state == .waitingToPlayAtSpecifiedRate { status = "Buffering…" }
                if state == .playing { status = "Playing" }
                if state == .paused && url != nil { status = "Paused" }
            }
            .onReceive(player.publisher(for: \.currentItem).compactMap { $0 }
                .map { $0.publisher(for: \.status) }.switchToLatest().receive(on: DispatchQueue.main)) {
                if $0 == .failed { status = "Playback failed. Choose another video." }
            }
            .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in player.pause() }
            .onDisappear { clear() }
        }
    }

    func clear() {
        player.pause()
        player.replaceCurrentItem(with: nil)
        if let url { try? FileManager.default.removeItem(at: url) }
        url = nil
    }
}
