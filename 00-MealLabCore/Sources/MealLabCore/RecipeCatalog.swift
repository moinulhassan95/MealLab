import Foundation

public enum RecipeCatalogError: Error, Equatable, Sendable {
    case invalidURL
    case invalidResponse
    case transport(URLError.Code)
    case httpStatus(Int)
    case decoding
}

public protocol RecipeCatalog: Sendable {
    func searchRecipes(named query: String) async throws -> [Recipe]
    func recipe(id: String) async throws -> Recipe?
    func randomRecipe() async throws -> Recipe?
    func categories() async throws -> [String]
}
