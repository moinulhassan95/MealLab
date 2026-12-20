import SwiftUI
import MealLabCore
import FoundationModels

@Generable
struct Picks {
    var recipeIDs: [String]
}

struct Dish: Identifiable, Sendable {
    let id: String
    let minutes: Int
    let ingredients: [String]

    static let catalog = [
        Dish(id: "Tomato toast", minutes: 10, ingredients: ["tomato", "bread"]),
        Dish(id: "Egg rice", minutes: 20, ingredients: ["egg", "rice", "soy sauce"]),
        Dish(id: "Tomato rice", minutes: 25, ingredients: ["tomato", "rice"])
    ]

    // This tiny vocabulary only covers the lesson catalog.
    static let aliases = ["soya": "soy", "eggs": "egg", "tomatoes": "tomato"]
    static func normalized(_ text: String) -> String {
        let word = text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        return aliases[word] ?? word
    }

    func matches(_ query: Query) -> Bool {
        let known = ["tomato", "bread", "rice", "egg", "soy sauce"]
        let names = ingredients.map(Self.normalized)
        guard !names.isEmpty, names.allSatisfy(known.contains), minutes <= query.minutes else { return false }
        let list = names.joined(separator: ", ")
        let excluded = query.exclude.split(separator: ",").map { Self.normalized(String($0)) }
        let wanted = Self.normalized(query.ingredient)
        return !excluded.contains(where: { list.contains($0) }) && (wanted.isEmpty || list.contains(wanted))
    }
}

struct Query: Equatable {
    var ingredient = "rice"
    var exclude = ""
    var minutes = 30
    var useModel = true

    func suggestions() async -> ([Dish], String) {
        let candidates = Dish.catalog.filter { $0.matches(self) }
        let fallback = (candidates, "Local search")
        guard useModel, candidates.count > 1, SystemLanguageModel.default.isAvailable else { return fallback }
        let session = LanguageModelSession(instructions: "Menu v1. Rank the supplied IDs for a quick dinner. Return only listed IDs.")
        let menu = candidates.map { "\($0.id) • \($0.minutes) minutes" }.joined(separator: "\n")
        guard let answer = try? await session.respond(to: menu, generating: Picks.self) else { return fallback }
        var seen = Set<String>()
        let dishes = answer.content.recipeIDs.compactMap { id in
            Dish.catalog.first { $0.id == id && $0.matches(self) && seen.insert(id).inserted }
        }
        return dishes.isEmpty ? fallback : (dishes, "Ranked on device")
    }
}

@main
struct IntelligenceLab: App {
    var body: some Scene { WindowGroup { MenuView() } }
}

struct MenuView: View {
    @State private var query = Query()
    @State private var result: ([Dish], String) = ([], "")

    var body: some View {
        NavigationStack {
            Form {
                TextField("One ingredient", text: $query.ingredient)
                TextField("Exclude names, separated by commas", text: $query.exclude)
                Stepper("Up to \(query.minutes) minutes", value: $query.minutes, in: 5...60, step: 5)
                Toggle("Rank on device when available", isOn: $query.useModel)
                Section("Sample menu • \(result.1)") {
                    if result.0.isEmpty { Text("No matches") }
                    ForEach(result.0) { dish in
                        Text("\(dish.id) • \(dish.minutes) min").bold()
                        Text(dish.ingredients.joined(separator: ", "))
                    }
                }
                Text("Only listed names are checked. Bread and sauces can contain other ingredients. Always verify labels for allergies.")
            }
            .navigationTitle("What can I cook?")
            .task(id: query) { [query] in
                result = ([], "Searching…")
                let next = await query.suggestions()
                if !Task.isCancelled { result = next }
            }
        }
    }
}
