public struct CachedRecipeCatalog: RecipeCatalog {
    private let upstream: any RecipeCatalog
    private let cache: MealLabCache

    public init(upstream: any RecipeCatalog, cache: MealLabCache = MealLabCache()) {
        self.upstream = upstream
        self.cache = cache
    }

    public func searchRecipes(named query: String) async throws -> [Recipe] {
        let recipes = try await upstream.searchRecipes(named: query)
        await cache.insert(contentsOf: recipes)
        return recipes
    }

    public func recipe(id: String) async throws -> Recipe? {
        if let cached = await cache.recipe(id: id) { return cached }
        guard let recipe = try await upstream.recipe(id: id) else { return nil }
        await cache.insert(recipe)
        return recipe
    }

    public func randomRecipe() async throws -> Recipe? {
        guard let recipe = try await upstream.randomRecipe() else { return nil }
        await cache.insert(recipe)
        return recipe
    }

    public func categories() async throws -> [String] {
        try await upstream.categories()
    }
}
