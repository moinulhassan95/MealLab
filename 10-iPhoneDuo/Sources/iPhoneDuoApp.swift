import SwiftUI
import MealLabCore

@main
struct DuoLab: App {
    var body: some Scene { WindowGroup { CookingView() } }
}

struct CookingView: View {
    @Environment(\.horizontalSizeClass) private var width
    @State private var tabletop = false
    @State private var step = 0
    @State private var deadline: Date?
    private let steps = ["Prepare ingredients", "Cook thoroughly", "Serve warm"]

    var body: some View {
        GeometryReader { space in
            if #available(iOS 27.1, *),
               let gap = (space.reservedRegions(kind: .division) + space.reservedRegions(kind: .occlusion)).first {
                ArrangementView {
                    recipe
                } secondary: {
                    controls
                }
                .arrangementViewStyle(.split.axes(gap.frame.width > gap.frame.height ? .vertical : .horizontal))
            } else if tabletop {
                VStack { recipe; Divider(); controls }
            } else if width == .regular {
                HStack { recipe; Divider(); controls }
            } else {
                ScrollView { details; actions }
            }
        }
    }

    private var recipe: some View { ScrollView { details }.frame(maxWidth: .infinity) }
    private var controls: some View { ScrollView { actions }.frame(maxWidth: .infinity) }

    private var details: some View {
        VStack(alignment: .leading) {
            Text(Recipe.preview.name).font(.title.bold())
            if tabletop {
                Image(systemName: "frying.pan.fill").font(.largeTitle)
                Text(steps[step]).font(.title2)
            } else {
                ForEach(Recipe.preview.ingredients, id: \.name) { Text($0.name) }
            }
        }.padding()
    }

    private var actions: some View {
        VStack {
            Toggle("Tabletop mode", isOn: $tabletop)
            Text(steps[step]).font(.headline)
            Stepper("Step \(step + 1) of \(steps.count)", value: $step, in: 0...(steps.count - 1))
            if let deadline {
                Text(timerInterval: deadline.addingTimeInterval(-60)...deadline, countsDown: true)
                    .font(.largeTitle.monospacedDigit())
                Button("Clear timer") { self.deadline = nil }
            } else {
                Button("Start one minute") { deadline = Date.now.addingTimeInterval(60) }
            }
        }.padding()
    }
}
