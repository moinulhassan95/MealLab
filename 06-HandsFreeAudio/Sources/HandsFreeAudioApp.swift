import SwiftUI
import MealLabCore
import AVFoundation
import Speech

@MainActor final class Coach: NSObject, ObservableObject {
    let steps = ["Measure the rice.", "Rinse the rice.", "Drain the rice."]
    @Published var index = 0
    @Published var status = "Ready"
    @Published var deadline: Date?
    @Published var listening = false
    let voice = AVSpeechSynthesizer()
    let engine = AVAudioEngine()
    var recognition: SFSpeechRecognitionTask?
    var generation = UUID()

    func stop() {
        generation = UUID()
        recognition?.cancel()
        recognition = nil
        if listening { engine.stop(); engine.inputNode.removeTap(onBus: 0) }
        listening = false
        voice.stopSpeaking(at: .immediate)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        status = "Ready"
    }

    func command(_ action: String) {
        stop()
        switch action {
        case "next": index = min(index + 1, steps.count - 1)
        case "repeat": break
        case "pause": status = "Paused. Tap Repeat to resume."; return
        case "start timer": deadline = .now.addingTimeInterval(60); return
        default: status = "Try one command or use the buttons."; return
        }
        voice.speak(AVSpeechUtterance(string: steps[index]))
    }

    func listen() async {
        stop()
        let id = generation
        status = "Checking permissions…"
        let permission = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
        }
        guard id == generation else { return }
        guard permission == .authorized, await AVAudioApplication.requestRecordPermission(),
              let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US")), recognizer.isAvailable else {
            status = "Speech unavailable. Check permissions or use touch."; return
        }
        guard id == generation else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, options: .defaultToSpeaker)
            try session.setActive(true)
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.channelCount > 0, format.sampleRate > 0 else { throw CocoaError(.featureUnsupported) }
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = false
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in request.append(buffer) }
            listening = true
            try engine.start()
            status = "Listening for one command…"
            recognition = recognizer.recognitionTask(with: request) { [weak self] result, error in
                let text = result?.bestTranscription.formattedString.lowercased()
                guard result?.isFinal == true || error != nil else { return }
                Task { @MainActor in
                    guard let self, self.generation == id else { return }
                    self.command(text ?? "")
                }
            }
        } catch { stop(); status = "Microphone unavailable." }
    }
}

@main struct AudioApp: App {
    @StateObject var coach = Coach()
    @Environment(\.scenePhase) var phase
    var body: some Scene {
        WindowGroup {
            Form {
                Text(coach.steps[coach.index]).font(.title)
                Text(coach.status)
                if let date = coach.deadline {
                    Text(timerInterval: Date.distantPast...date, countsDown: true)
                    Button("Clear timer") { coach.deadline = nil }
                }
                Button(coach.listening ? "Stop listening" : "Listen") {
                    if coach.listening { coach.stop() } else { Task { await coach.listen() } }
                }
                ForEach(["next","repeat","pause","start timer"], id: \.self) { action in
                    Button(action.capitalized) { coach.command(action) }
                }
            }
            .onChange(of: phase) { if phase == .background { coach.stop() } }
            .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in coach.stop() }
        }
    }
}
