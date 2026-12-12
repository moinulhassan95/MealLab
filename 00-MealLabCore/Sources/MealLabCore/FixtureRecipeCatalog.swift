import Foundation

public struct FixtureRecipeCatalog: RecipeCatalog {
    public let recipes: [Recipe]

    public init(recipes: [Recipe] = [.preview]) {
        self.recipes = recipes
    }

    public func searchRecipes(named query: String) async throws -> [Recipe] {
        guard !query.isEmpty else { return recipes }
        return recipes.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    public func recipe(id: String) async throws -> Recipe? {
        recipes.first { $0.id == id }
    }

    public func randomRecipe() async throws -> Recipe? {
        recipes.first
    }

    public func categories() async throws -> [String] {
        Set(recipes.compactMap(\.category)).sorted()
    }
}
