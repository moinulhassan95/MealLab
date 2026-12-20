import AlarmKit
import WidgetKit
import SwiftUI
import ActivityKit
@main struct TimerWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AlarmAttributes<Step>.self) { context in
            HStack { Text("Rice timer"); Countdown(state: context.state) }.padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) { Countdown(state: context.state) }
            } compactLeading: { Image(systemName: "timer") }
              compactTrailing: { Countdown(state: context.state).frame(width: 55) }
              minimal: { Image(systemName: "timer") }
        }
    }
}
struct Countdown: View {
    let state: AlarmPresentationState
    var body: some View {
        if case .countdown(let timer) = state.mode {
            Text(timerInterval: timer.startDate...timer.fireDate, countsDown: true)
        } else { Text("Check rice") }
    }
}
