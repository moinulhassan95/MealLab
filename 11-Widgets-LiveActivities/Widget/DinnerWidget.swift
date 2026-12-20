import SwiftUI
import WidgetKit
import ActivityKit

struct Meal: TimelineEntry { let date = Date.now }

struct MenuProvider: TimelineProvider {
    func placeholder(in context: Context) -> Meal { Meal() }
    func getSnapshot(in context: Context, completion: @escaping (Meal) -> Void) { completion(Meal()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Meal>) -> Void) {
        completion(Timeline(entries: [Meal()], policy: .never))
    }
}

struct MealCard: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "Tonight", provider: MenuProvider()) { _ in
            VStack(alignment: .leading) {
                Label("Tonight", systemImage: "fork.knife")
                Text(Dinner.title).font(.headline)
                Text("View recipe")
            }
            .widgetURL(Dinner.url)
            .containerBackground(.orange.gradient, for: .widget)
        }.configurationDisplayName("Tonight’s meal")
    }
}

struct Countdown: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CookTimer.self) { context in
            HStack {
                Text(Dinner.title)
                TimerLabel(end: context.state.end)
            }.padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Text(Dinner.title) }
                DynamicIslandExpandedRegion(.trailing) { TimerLabel(end: context.state.end) }
            } compactLeading: {
                Image(systemName: "timer")
            } compactTrailing: {
                TimerLabel(end: context.state.end).frame(width: 54)
            } minimal: {
                Image(systemName: "timer")
            }
        }
    }
}

@main
struct KitchenWidgets: WidgetBundle {
    var body: some Widget { MealCard(); Countdown() }
}
