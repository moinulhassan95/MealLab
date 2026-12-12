public actor MealLabCache {
    private var recipesByID: [String: Recipe] = [:]

    public init() {}

    public func recipe(id: String) -> Recipe? {
        recipesByID[id]
    }

    public func insert(_ recipe: Recipe) {
        recipesByID[recipe.id] = recipe
    }

    public func insert(contentsOf recipes: [Recipe]) {
        for recipe in recipes {
            insert(recipe)
        }
    }

    public func allRecipes() -> [Recipe] {
        recipesByID.values.sorted { $0.name < $1.name }
    }
}
