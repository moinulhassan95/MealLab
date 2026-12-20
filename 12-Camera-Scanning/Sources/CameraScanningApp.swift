import SwiftUI
import MealLabCore
import PhotosUI
import AVFoundation
import Vision

struct Scan: Identifiable {
    let id = UUID()
    let data: Data
    let source: String
}

@main
struct CameraLab: App {
    var body: some Scene { WindowGroup { Scanner() } }
}

struct Scanner: View {
    @State private var photo: PhotosPickerItem?
    @State private var camera = false
    @State private var scan: Scan?
    @State private var draft = ""
    @State private var status = ""
    @State private var confirmed = ""

    var body: some View {
        NavigationStack {
            Form {
                Button("Photograph recipe") {
                    Task {
                        if await AVCaptureDevice.requestAccess(for: .video) {
                            camera = true
                        } else {
                            status = "Allow camera access in Settings or choose a photo."
                        }
                    }
                }.disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                PhotosPicker("Choose photo", selection: $photo, matching: .images)
                Text(status)
                if let scan {
                    Section("Review • \(scan.source)") {
                        TextEditor(text: $draft).frame(minHeight: 140)
                        Text("Check every line against the original. Missing text tells you nothing about allergens.")
                        Button("Confirm edited text") {
                            confirmed = draft
                            self.scan = nil
                            status = "Confirmed from \(scan.source)"
                        }.disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                if !confirmed.isEmpty {
                    Section("Last confirmed recipe") { Text(confirmed) }
                }
            }
            .navigationTitle("Recipe scanner")
            .fullScreenCover(isPresented: $camera) {
                Camera { data in
                    camera = false
                    if let data { scan = Scan(data: data, source: "Camera") }
                }
            }
            .task(id: photo) {
                guard let photo else { return }
                let data = try? await photo.loadTransferable(type: Data.self)
                guard !Task.isCancelled else { return }
                if let data { scan = Scan(data: data, source: "Photos") }
                else { status = "Could not load the photo." }
                self.photo = nil
            }
            .task(id: scan?.id) {
                draft = ""
                guard let scan else { return }
                status = "Reading text…"
                do {
                    let lines = try await RecognizeTextRequest().perform(on: scan.data)
                        .compactMap { $0.topCandidates(1).first }
                    guard !Task.isCancelled else { return }
                    draft = lines.map(\.string).joined(separator: "\n")
                    if let score = lines.map(\.confidence).min() {
                        status = "Lowest line confidence: \(Int(score * 100))%"
                    } else {
                        status = "No text found. Try better lighting or type the recipe."
                    }
                } catch {
                    if !Task.isCancelled { status = "Could not read this image. Try another." }
                }
            }
        }
    }
}

struct Camera: UIViewControllerRepresentable {
    let finish: (Data?) -> Void

    func makeCoordinator() -> Delegate { Delegate(finish) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ picker: UIImagePickerController, context: Context) {}

    final class Delegate: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let finish: (Data?) -> Void
        init(_ finish: @escaping (Data?) -> Void) { self.finish = finish }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { finish(nil) }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            finish((info[.originalImage] as? UIImage)?.jpegData(compressionQuality: 0.95))
        }
    }
}
