import SwiftUI
import ActivityKit

enum Dinner {
    static let title = "Tomato toast"
    static let ingredients = "Bread, tomatoes and olive oil"
    static let steps = "Toast the bread, top with sliced tomatoes and drizzle with oil."
    static let url = URL(string: "meallabdinner://tomato-toast")!
}

struct CookTimer: ActivityAttributes {
    struct ContentState: Codable, Hashable { let end: Date }
    static func content(until end: Date) -> ActivityContent<ContentState> {
        ActivityContent(state: ContentState(end: end), staleDate: end)
    }
}

struct TimerLabel: View {
    let end: Date
    var body: some View {
        Text(timerInterval: min(Date.now, end)...end, countsDown: true).monospacedDigit()
    }
}
