import MealLabCore

struct PlannedMeal: Identifiable, Sendable {
    let weekday: String
    let recipe: Recipe
    var id: String { weekday }
}

enum WeekPlanner {
    static let days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]

    static func load(from catalog: any RecipeCatalog) async throws -> [PlannedMeal] {
        let recipes = try await withThrowingTaskGroup(of: (String, Recipe?).self) { group in
            for day in days {
                group.addTask { (day, try await catalog.randomRecipe()) }
            }

            var recipesByDay: [String: Recipe] = [:]
            for try await (day, recipe) in group {
                recipesByDay[day] = recipe
            }
            return recipesByDay
        }

        // The earliest weekday keeps a duplicate, regardless of which reply arrived first.
        var seenIDs = Set<String>()
        return days.compactMap { day in
            guard let recipe = recipes[day], seenIDs.insert(recipe.id).inserted else { return nil }
            return PlannedMeal(weekday: day, recipe: recipe)
        }
    }
}
