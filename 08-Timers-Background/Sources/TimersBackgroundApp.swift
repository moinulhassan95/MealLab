import SwiftUI
import MealLabCore
import AlarmKit
import BackgroundTasks

private let refreshID = "com.moinulhassan.meallab.timersbackground.refresh"
private let alarmID = UUID(uuidString: "48C70E92-9D0A-4B93-AE28-A6E9252D0F4F")!

final class Downloads: NSObject, URLSessionDownloadDelegate, @unchecked Sendable {
    static let shared = Downloads()
    static let file = URL.documentsDirectory.appending(path: "casserole.jpg")
    @MainActor var completion: (() -> Void)?
    @MainActor lazy var session = URLSession(configuration: .background(withIdentifier: "MealLab.recipe.image"), delegate: self, delegateQueue: .main)

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        do {
            let data = try Data(contentsOf: location)
            guard (downloadTask.response as? HTTPURLResponse)?.statusCode == 200,
                  UIImage(data: data) != nil else { throw URLError(.badServerResponse) }
            try data.write(to: Self.file, options: .atomic)
            UserDefaults.standard.set("Saved offline", forKey: "download")
        } catch { UserDefaults.standard.set("Save failed. Retry.", forKey: "download") }
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if error != nil { UserDefaults.standard.set("Stopped. Retry download.", forKey: "download") }
    }
    func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
        Task { @MainActor in completion?(); completion = nil }
    }
}

class Delegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String,
                     completionHandler: @escaping () -> Void) {
        Downloads.shared.completion = completionHandler
        _ = Downloads.shared.session
    }
}

@main struct TimerLab: App {
    @UIApplicationDelegateAdaptor(Delegate.self) var delegate
    @State var minutes = 5
    @State var status = ""
    @State var active = false
    @State var busy = false
    @AppStorage("download") var download = ""
    @AppStorage("idea") var idea = "No background suggestion yet"
    @State var refresh = ""
    var body: some Scene {
        WindowGroup {
            Form {
                Section("Rice timer") {
                    Stepper("\(minutes) minutes", value: $minutes, in: 1...90)
                    Button(active ? "Replace timer" : "Start timer") {
                        busy = true
                        Task {
                            defer { busy = false }
                            do {
                                let manager = AlarmManager.shared
                                guard try await manager.requestAuthorization() == .authorized else {
                                    status = "Allow alarms in Settings."; return
                                }
                                if active { try manager.cancel(id: alarmID); active = false }
                                let presentation = AlarmPresentation(alert: .init(title: "Check rice"), countdown: .init(title: "Rice"))
                                let attributes = AlarmAttributes(presentation: presentation, metadata: Step(), tintColor: .orange)
                                _ = try await manager.schedule(id: alarmID, configuration: .timer(duration: Double(minutes * 60), attributes: attributes))
                                status = "Scheduled for \(minutes) minutes"
                                active = true
                            } catch { status = "Could not schedule alarm." }
                        }
                    }.disabled(busy)
                    if active {
                        Button("Cancel timer") {
                            do { try AlarmManager.shared.cancel(id: alarmID); active = false; status = "" }
                            catch { status = "Could not cancel timer." }
                        }.disabled(busy)
                    }
                    Text(status)
                }
                Section("Offline casserole photo") {
                    Button("Download photo") {
                        Task {
                            let session = Downloads.shared.session
                            guard await session.allTasks.isEmpty, let url = Recipe.preview.imageURL else { return }
                            download = "Downloading…"
                            session.downloadTask(with: url).resume()
                        }
                    }
                    Button("Cancel download") { Task { for task in await Downloads.shared.session.allTasks { task.cancel() } } }
                    Text(download)
                    if let image = UIImage(contentsOfFile: Downloads.file.path) {
                        Image(uiImage: image).resizable().scaledToFit()
                    }
                }
                Section("Meal idea") {
                    Text(idea)
                    Button("Request background refresh") {
                        do { try BGTaskScheduler.shared.submit(BGAppRefreshTaskRequest(identifier: refreshID)); refresh = "Requested" }
                        catch { refresh = "Background refresh unavailable" }
                    }
                    Text(refresh)
                }
            }
            .task {
                _ = Downloads.shared.session
                let manager = AlarmManager.shared
                active = (try? manager.alarms.contains { $0.id == alarmID }) ?? false
                for await alarms in manager.alarmUpdates {
                    active = alarms.contains { $0.id == alarmID }
                    if !active { status = "" }
                }
            }
        }
        .backgroundTask(.appRefresh(refreshID)) {
            if let recipe = try? await TheMealDBClient().randomRecipe(), !Task.isCancelled {
                UserDefaults.standard.set(recipe.name, forKey: "idea")
            }
        }
    }
}
