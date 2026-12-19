import SwiftUI
import MealLabCore
import ActivityKit
import AppIntents

struct OpenDinner: AppIntent {
    static let title: LocalizedStringResource = "Open tonight’s recipe"
    static let openAppWhenRun = true
    @MainActor func perform() async throws -> some IntentResult {
        UserDefaults.standard.set(true, forKey: "showRecipe")
        return .result()
    }
}

struct DinnerShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: OpenDinner(), phrases: ["Open dinner in \(.applicationName)"],
                    shortTitle: "Tonight’s recipe", systemImageName: "fork.knife")
    }
}

@main
struct DinnerLab: App {
    var body: some Scene { WindowGroup { DinnerView() } }
}

struct DinnerView: View {
    @AppStorage("showRecipe") private var showRecipe = false
    @State private var deadline: Date?
    @State private var message = ""
    @Environment(\.scenePhase) private var phase

    var body: some View {
        NavigationStack {
            Form {
                Button(Dinner.title) { showRecipe = true }
                if let deadline {
                    TimerLabel(end: deadline)
                    Button("Add one minute") {
                        Task {
                            let end = max(.now, deadline).addingTimeInterval(60)
                            await TimerActions.update(CookTimer.content(until: end))
                            self.deadline = Activity<CookTimer>.activities.first?.content.state.end
                        }
                    }
                    Button("End activity") {
                        Task {
                            await TimerActions.end()
                            self.deadline = nil
                        }
                    }
                } else {
                    Button("Start five minutes") {
                        do {
                            let timer = try Activity.request(attributes: CookTimer(),
                                content: CookTimer.content(until: Date.now.addingTimeInterval(300)))
                            deadline = timer.content.state.end
                            message = ""
                        } catch { message = error.localizedDescription }
                    }
                }
                Text(message)
            }
            .navigationTitle("Tonight’s meal")
            .navigationDestination(isPresented: $showRecipe) {
                List {
                    Text(Dinner.ingredients)
                    Text(Dinner.steps)
                }.navigationTitle(Dinner.title)
            }
            .onOpenURL { if $0 == Dinner.url { showRecipe = true } }
            .onChange(of: phase, initial: true) {
                if phase == .active { deadline = Activity<CookTimer>.activities.first?.content.state.end }
            }
        }
    }
}

enum TimerActions {
    static func update(_ content: ActivityContent<CookTimer.ContentState>) async {
        await Activity<CookTimer>.activities.first?.update(content)
    }

    static func end() async {
        await Activity<CookTimer>.activities.first?.end(nil, dismissalPolicy: .immediate)
    }
}
