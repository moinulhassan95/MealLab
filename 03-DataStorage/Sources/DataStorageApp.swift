import SwiftUI
import MealLabCore
import SwiftData

@Model final class Card {
    @Attribute(.unique) var id: String
    var recipe: Recipe
    var favorite = true
    init(_ recipe: Recipe) { self.recipe = recipe; id = recipe.id }
}

enum V1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1,0,0)
    static var models: [any PersistentModel.Type] { [Meal.self, Card.self] }
    @Model final class Meal {
        var day: String
        var card: Card?
        init(day: String, card: Card) { self.day = day; self.card = card }
    }
}

enum V2: VersionedSchema {
    static let versionIdentifier = Schema.Version(2,0,0)
    static var models: [any PersistentModel.Type] { [Meal.self, Card.self, Item.self] }
    @Model final class Meal {
        var day: String
        var card: Card?
        var servings = 1
        var slot = "Dinner"
        init(day: String, card: Card) { self.day = day; self.card = card }
    }
    @Model final class Item {
        var name: String
        var bought = false
        init(_ name: String) { self.name = name }
    }
}


@main struct Kitchen: App {
    let store = try? ModelContainer(for: Schema(versionedSchema: V2.self))
    var body: some Scene {
        WindowGroup {
            if let store { Pantry().modelContainer(store) }
            else { Text("Could not open your kitchen data.") }
        }
    }
}

struct Pantry: View {
    @Environment(\.modelContext) var context
    @Query var cards: [Card]
    @Query var meals: [V2.Meal]
    @Query var items: [V2.Item]
    @State var day = "Monday"
    @State var failed = false
    @AppStorage("favorites") var favorites = false

    var body: some View {
        NavigationStack {
            List {
                Section("Offline recipes") {
                    Button("Save sample casserole") { save(.preview) }
                    Button("Save random recipe") {
                        Task {
                            if let recipe = try? await TheMealDBClient().randomRecipe() { save(recipe) }
                            else { failed = true }
                        }
                    }
                    if failed { Text("Could not fetch a recipe.") }
                    Toggle("Favorites only", isOn: $favorites)
                    ForEach(cards.filter { !favorites || $0.favorite }) { card in
                        NavigationLink(card.recipe.name) {
                            List {
                                Toggle("Favorite", isOn: Bindable(card).favorite)
                                Picker("Day", selection: $day) {
                                    ForEach(["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"], id: \.self) { Text($0) }
                                }
                                Button("Plan meal") { context.insert(V2.Meal(day: day, card: card)) }
                                ForEach(card.recipe.ingredients.indices, id: \.self) { i in
                                    let ingredient = card.recipe.ingredients[i]
                                    let label = ingredient.measure + " " + ingredient.name
                                    Button("Buy " + label) { context.insert(V2.Item(label)) }
                                }
                                Text(card.recipe.instructions ?? "No steps available")
                            }.navigationTitle(card.recipe.name)
                        }
                    }
                }
                Section("Meal plan") {
                    ForEach(meals) { meal in
                        VStack {
                            Text(meal.day + " · " + (meal.card?.recipe.name ?? "Missing recipe"))
                            TextField("Slot", text: Bindable(meal).slot)
                            Stepper("Servings: \(meal.servings)", value: Bindable(meal).servings, in: 1...20)
                        }
                    }.onDelete { offsets in for i in offsets { context.delete(meals[i]) } }
                }
                Section("Shopping list") {
                    ForEach(items) { item in Toggle(item.name, isOn: Bindable(item).bought) }
                        .onDelete { offsets in for i in offsets { context.delete(items[i]) } }
                }
            }.navigationTitle("My kitchen")
        }
    }

    func save(_ recipe: Recipe) {
        failed = false
        if let card = cards.first(where: { $0.id == recipe.id }) { card.recipe = recipe }
        else { context.insert(Card(recipe)) }
    }
}
